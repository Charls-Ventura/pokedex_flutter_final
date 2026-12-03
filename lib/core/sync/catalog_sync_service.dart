import 'package:pokedex_flutter/core/database/app_database.dart';
import 'package:pokedex_flutter/core/sync/sync_coordinator.dart';
import 'package:pokedex_flutter/core/sync/sync_metadata.dart';
import 'package:pokedex_flutter/core/sync/sync_metadata_local_data_source.dart';
import 'package:pokedex_flutter/features/pokemon/data/local/pokemon_local_data_source.dart';
import 'package:pokedex_flutter/features/pokemon/data/remote/pokemon_remote_data_source.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon.dart';

class CatalogSyncService {
  static const String resourceKey = 'catalog';
  static const int pageSize = 20;

  final AppDatabase db;
  final PokemonRemoteDataSource remote;
  final PokemonLocalDataSource local;
  final SyncMetadataLocalDataSource metadata;
  final SyncCoordinator? coordinator;

  Future<int>? _currentSync;

  CatalogSyncService({
    required this.db,
    required this.remote,
    required this.local,
    required this.metadata,
    this.coordinator,
  });

  /// Sincroniza la siguiente página disponible.
  Future<int> syncNextPage() {
    // Evita iniciar dos descargas simultáneas.
    if (_currentSync != null) {
      return _currentSync!;
    }

    return _currentSync = _runSync();
  }

  Future<int> _runSync() async {
    try {
      return await _performSync();
    } finally {
      _currentSync = null;
    }
  }

  Future<int> _performSync() async {
    // Consultar el progreso guardado.
    final previous = await metadata.watchMetadata(resourceKey).first;

    if (previous?.status == SyncStatus.exhausted) {
      return 0;
    }

    final marker = previous?.paginationMarker;
    final offset = marker == null ? 0 : int.tryParse(marker);

    if (offset == null || offset < 0) {
      throw const FormatException('El marcador de paginación no es válido');
    }

    // Registrar el inicio de la sincronización.
    await metadata.saveMetadata(
      SyncMetadata(
        resourceKey: resourceKey,
        status: SyncStatus.syncing,
        paginationMarker: offset.toString(),
        lastSuccessAt: previous?.lastSuccessAt,
      ),
    );

    try {
      // Los reintentos se aplican únicamente a la descarga remota.
      Future<List<Pokemon>> fetchPage() {
        return remote.fetchPage(limit: pageSize, offset: offset);
      }

      final activeCoordinator = coordinator;

      final pokemons = activeCoordinator == null
          ? await fetchPage()
          : await activeCoordinator.run(fetchPage);

      // Guardar datos y progreso en una transacción.
      await db.transaction(() async {
        await local.upsertPokemons(pokemons);

        await metadata.saveMetadata(
          SyncMetadata(
            resourceKey: resourceKey,
            status: pokemons.length < pageSize
                ? SyncStatus.exhausted
                : SyncStatus.completed,
            paginationMarker: (offset + pokemons.length).toString(),
            lastSuccessAt: DateTime.now().toUtc(),
          ),
        );
      });

      return pokemons.length;
    } catch (_) {
      // Conservar el progreso anterior y los datos locales.
      await metadata.saveMetadata(
        SyncMetadata(
          resourceKey: resourceKey,
          status: SyncStatus.failed,
          paginationMarker: offset.toString(),
          lastSuccessAt: previous?.lastSuccessAt,
        ),
      );

      rethrow;
    }
  }
}
