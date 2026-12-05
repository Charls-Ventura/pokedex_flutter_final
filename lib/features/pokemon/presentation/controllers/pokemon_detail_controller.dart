import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/entities/pokemon_detail.dart';
import '../../domain/repositories/pokemon_detail_repository.dart';

enum PokemonDetailPhase { loading, ready, empty, error }

class PokemonDetailController extends ChangeNotifier {
  final PokemonDetailRepository repository;
  final int pokemonId;

  StreamSubscription<PokemonDetail?>? _subscription;
  Future<void>? _inFlight;

  PokemonDetail? _detail;

  bool _receivedLocal = false;
  bool _refreshing = false;
  bool _localError = false;
  bool _remoteError = false;
  bool _started = false;
  bool _disposed = false;

  PokemonDetailController({required this.repository, required this.pokemonId}) {
    if (pokemonId <= 0) {
      throw ArgumentError.value(pokemonId, 'pokemonId');
    }
  }

  PokemonDetail? get detail => _detail;
  bool get isRefreshing => _refreshing;
  bool get hasLocalError => _localError;
  bool get hasRemoteError => _remoteError;

  PokemonDetailPhase get phase {
    if (_detail != null) {
      return PokemonDetailPhase.ready;
    }

    if (_localError) {
      return PokemonDetailPhase.error;
    }

    if (!_receivedLocal || _refreshing) {
      return PokemonDetailPhase.loading;
    }

    if (_remoteError) {
      return PokemonDetailPhase.error;
    }

    return PokemonDetailPhase.empty;
  }

  void start() {
    if (_started || _disposed) {
      return;
    }

    _started = true;

    _subscription = repository
        .watchById(pokemonId)
        .listen(
          (value) {
            if (_disposed) {
              return;
            }

            _detail = value;
            _receivedLocal = true;
            _localError = false;

            notifyListeners();
          },
          onError: (Object error, StackTrace stackTrace) {
            if (_disposed) {
              return;
            }

            _receivedLocal = true;
            _localError = true;

            notifyListeners();
          },
        );

    unawaited(refresh());
  }

  Future<void> refresh() {
    if (_disposed) {
      return Future<void>.value();
    }

    final existing = _inFlight;

    if (existing != null) {
      return existing;
    }

    final completion = Completer<void>();

    _inFlight = completion.future;

    unawaited(_performRefresh(completion));

    return completion.future;
  }

  Future<void> _performRefresh(Completer<void> completion) async {
    _refreshing = true;
    _remoteError = false;

    notifyListeners();

    try {
      await repository.refreshById(pokemonId);
    } catch (_) {
      if (!_disposed) {
        _remoteError = true;
      }
    } finally {
      _inFlight = null;

      if (!_disposed) {
        _refreshing = false;

        notifyListeners();
      }

      completion.complete();
    }
  }

  @override
  void dispose() {
    _disposed = true;

    final subscription = _subscription;

    if (subscription != null) {
      unawaited(subscription.cancel());
    }

    super.dispose();
  }
}
