import 'package:pokedex_flutter/core/database/app_database.dart';
import 'package:pokedex_flutter/core/sync/sync_coordinator.dart';
import 'package:pokedex_flutter/core/sync/sync_metadata.dart';
import 'package:pokedex_flutter/core/sync/sync_metadata_local_data_source.dart';
import 'package:pokedex_flutter/features/pokemon/data/local/pokemon_local_data_source.dart';
import 'package:pokedex_flutter/features/pokemon/data/remote/pokemon_remote_data_source.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon.dart';

class CatalogSyncService {
  static const String resourceKey = 'catalog';

  static const String refreshResourceKey = 'catalog_refresh';

  static const int pageSize = 20;
  static const int refreshBatchSize = 20;

  final AppDatabase db;
  final PokemonRemoteDataSource remote;
  final PokemonLocalDataSource local;
  final SyncMetadataLocalDataSource metadata;
  final SyncCoordinator? coordinator;

  Future<int>? _currentSync;
  Future<int>? _currentRefresh;

  CatalogSyncService({
    required this.db,
    required this.remote,
    required this.local,
    required this.metadata,
    this.coordinator,
  });

  /// Descarga la siguiente pagina disponible.
  Future<int> syncNextPage() {
    if (_currentSync != null) {
      return _currentSync!;
    }

    final previousRefresh = _currentRefresh;

    return _currentSync = _runSyncAfter(previousRefresh).whenComplete(() {
      _currentSync = null;
    });
  }

  /// Actualiza los Pokemon que ya existen localmente.
  ///
  /// No modifica el offset ni depende del estado exhausted.
  Future<int> refreshStoredCatalog() {
    if (_currentRefresh != null) {
      return _currentRefresh!;
    }

    final previousSync = _currentSync;

    return _currentRefresh = _runRefreshAfter(previousSync).whenComplete(() {
      _currentRefresh = null;
    });
  }

  /// Espera una operacion anterior sin propagar su fallo
  /// a una nueva operacion independiente.
  Future<void> _waitForPrevious(Future<int>? previous) async {
    if (previous == null) {
      return;
    }

    try {
      await previous;
    } catch (_) {
      // La operacion anterior registra y comunica su propio fallo.
      // Una nueva operacion puede continuar de forma independiente.
    }
  }

  Future<int> _runSyncAfter(Future<int>? previous) async {
    await _waitForPrevious(previous);

    return _performSync();
  }

  Future<int> _runRefreshAfter(Future<int>? previous) async {
    await _waitForPrevious(previous);

    return _performRefresh();
  }

  /// Aplica disponibilidad y reintentos a consultas remotas.
  Future<T> _runRemote<T>(Future<T> Function() operation) {
    final activeCoordinator = coordinator;

    if (activeCoordinator == null) {
      return operation();
    }

    return activeCoordinator.run(operation);
  }

  /// Sincronizacion incremental mediante paginacion.
  Future<int> _performSync() async {
    final previous = await metadata.watchMetadata(resourceKey).first;

    if (previous?.status == SyncStatus.exhausted) {
      return 0;
    }

    final marker = previous?.paginationMarker;

    final offset = marker == null ? 0 : int.tryParse(marker);

    if (offset == null || offset < 0) {
      throw const FormatException('El marcador de paginacion no es valido.');
    }

    await metadata.saveMetadata(
      SyncMetadata(
        resourceKey: resourceKey,
        status: SyncStatus.syncing,
        paginationMarker: offset.toString(),
        lastSuccessAt: previous?.lastSuccessAt,
      ),
    );

    try {
      final pokemons = await _runRemote(
        () => remote.fetchPage(limit: pageSize, offset: offset),
      );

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

  /// Obtiene identificadores estables desde la persistencia local.
  Future<List<int>> _readStoredIds() async {
    final query = db.selectOnly(db.pokemons)..addColumns([db.pokemons.id]);

    final rows = await query.get();

    final ids = rows.map((row) => row.read(db.pokemons.id)!).toList();

    ids.sort();

    return ids;
  }

  /// Actualiza el catalogo local utilizando la informacion
  /// autoritativa de PokeAPI.
  Future<int> _performRefresh() async {
    final ids = await _readStoredIds();

    if (ids.isEmpty) {
      return 0;
    }

    final previous = await metadata.watchMetadata(refreshResourceKey).first;

    await metadata.saveMetadata(
      SyncMetadata(
        resourceKey: refreshResourceKey,
        status: SyncStatus.syncing,
        lastSuccessAt: previous?.lastSuccessAt,
      ),
    );

    try {
      final updatedPokemons = <Pokemon>[];

      // Descarga por lotes sin modificar SQLite hasta que
      // todas las respuestas hayan sido validadas.
      for (var start = 0; start < ids.length; start += refreshBatchSize) {
        final batch = ids.skip(start).take(refreshBatchSize).toList();

        final received = await _runRemote(() => remote.fetchByIds(batch));

        updatedPokemons.addAll(received);
      }

      // PokeAPI prevalece sobre los datos locales del catalogo.
      // Los favoritos y sus fechas permanecen intactos.
      await db.transaction(() async {
        await local.upsertPokemons(updatedPokemons);

        await metadata.saveMetadata(
          SyncMetadata(
            resourceKey: refreshResourceKey,
            status: SyncStatus.completed,
            lastSuccessAt: DateTime.now().toUtc(),
          ),
        );
      });

      return updatedPokemons.length;
    } catch (_) {
      await metadata.saveMetadata(
        SyncMetadata(
          resourceKey: refreshResourceKey,
          status: SyncStatus.failed,
          lastSuccessAt: previous?.lastSuccessAt,
        ),
      );

      rethrow;
    }
  }
}
