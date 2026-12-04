import 'package:pokedex_flutter/core/errors/failures.dart';
import 'package:pokedex_flutter/core/sync/sync_coordinator.dart';

import '../../domain/entities/pokemon_detail.dart';
import '../../domain/repositories/pokemon_detail_repository.dart';
import '../local/pokemon_detail_local_data_source.dart';
import '../local/pokemon_detail_reader.dart';
import '../models/pokemon_detail_snapshot.dart';

typedef FetchPokemonDetailSnapshot = Future<PokemonDetailSnapshot> Function(
  int pokemonId,
);

class PokemonDetailRepositoryImpl implements PokemonDetailRepository {
  final PokemonDetailReader reader;
  final PokemonDetailLocalDataSource local;
  final FetchPokemonDetailSnapshot fetchSnapshot;
  final SyncCoordinator? coordinator;
  final void Function(bool isBusy)? onBusyChanged;

  final Map<int, Future<void>> _inFlight = {};

  PokemonDetailRepositoryImpl({
    required this.reader,
    required this.local,
    required this.fetchSnapshot,
    this.coordinator,
    this.onBusyChanged,
  });

  @override
  Stream<PokemonDetail?> watchById(int pokemonId) {
    return reader.watchById(pokemonId);
  }

  @override
  Future<void> refreshById(int pokemonId) {
    if (pokemonId <= 0) {
      return Future<void>.error(ArgumentError.value(pokemonId, 'pokemonId'));
    }

    final existing = _inFlight[pokemonId];

    if (existing != null) {
      return existing;
    }

    final wasBusy = isBusy;

    final operation = _refresh(pokemonId).whenComplete(() {
      _inFlight.remove(pokemonId);

      if (!isBusy) {
        onBusyChanged?.call(false);
      }
    });

    _inFlight[pokemonId] = operation;

    if (!wasBusy) {
      onBusyChanged?.call(true);
    }

    return operation;
  }

  bool get isBusy => _inFlight.isNotEmpty;

  Future<void> waitForIdle() async {
    while (_inFlight.isNotEmpty) {
      final pending = _inFlight.values.toList();

      await Future.wait(
        pending.map((operation) async {
          try {
            await operation;
          } catch (_) {
            // El solicitante original recibe el fallo.
            // El cierre de recursos debe continuar.
          }
        }),
      );
    }
  }

  Future<void> _refresh(int pokemonId) async {
    final sync = coordinator;

    final snapshot = sync == null
        ? await fetchSnapshot(pokemonId)
        : await sync.run(() => fetchSnapshot(pokemonId));

    if (snapshot.detail.id != pokemonId) {
      throw const InvalidResponseFailure(
        'El detalle recibido no corresponde al Pokemon solicitado.',
      );
    }

    await local.saveSnapshot(snapshot);
  }
}
