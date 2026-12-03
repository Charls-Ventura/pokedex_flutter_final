import 'dart:async';

import '../errors/failures.dart';
import 'sync_metadata.dart';

/// Gestiona las sincronizaciones automáticas y manuales del catálogo.
class AutomaticSyncService {
  final Future<SyncMetadata?> Function() readPagination;
  final Future<int> Function() refreshStoredCatalog;
  final Future<int> Function() syncNextPage;

  final Stream<bool> networkChanges;

  final Duration interval;
  final Duration networkDebounce;

  final void Function(Object error, StackTrace stackTrace)? onError;

  final DateTime Function() _now;

  final StreamController<bool> _busyController =
      StreamController<bool>.broadcast();

  StreamSubscription<bool>? _subscription;

  Timer? _periodicTimer;
  Timer? _networkTimer;

  Future<void>? _currentOperation;

  DateTime? _retryNotBefore;

  bool _active = false;
  bool _disposed = false;
  bool _pending = false;
  bool? _lastNetwork;

  AutomaticSyncService({
    required this.readPagination,
    required this.refreshStoredCatalog,
    required this.syncNextPage,
    required this.networkChanges,
    this.interval = const Duration(minutes: 10),
    this.networkDebounce = const Duration(milliseconds: 500),
    this.onError,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now {
    if (interval <= Duration.zero) {
      throw ArgumentError.value(interval, 'interval');
    }

    if (networkDebounce.isNegative) {
      throw ArgumentError.value(networkDebounce, 'networkDebounce');
    }
  }

  bool get isBusy => _currentOperation != null;

  Stream<bool> get busyChanges => _busyController.stream;

  /// Inicia la observación de conectividad y la primera sincronización.
  Future<void> start() {
    if (_disposed) {
      return Future<void>.value();
    }

    _subscription ??= networkChanges.listen(
      _handleNetworkChange,
      onError: (Object error, StackTrace stackTrace) {
        onError?.call(error, stackTrace);
      },
    );

    return resume();
  }

  /// Reactiva las comprobaciones cuando la aplicación vuelve al primer plano.
  Future<void> resume() {
    if (_disposed) {
      return Future<void>.value();
    }

    if (_active) {
      return _currentOperation ?? Future<void>.value();
    }

    _active = true;
    _lastNetwork = null;

    _periodicTimer = Timer.periodic(interval, (_) {
      unawaited(requestSync());
    });

    return requestSync(followUpIfBusy: true);
  }

  /// Suspende nuevas operaciones en segundo plano.
  ///
  /// Una operación que ya está en curso puede finalizar normalmente.
  void pause() {
    _active = false;
    _pending = false;

    _periodicTimer?.cancel();
    _periodicTimer = null;

    _networkTimer?.cancel();
    _networkTimer = null;
  }

  void _handleNetworkChange(bool hasNetwork) {
    if (!_active || _disposed) {
      return;
    }

    if (_lastNetwork == hasNetwork) {
      return;
    }

    _lastNetwork = hasNetwork;

    _networkTimer?.cancel();
    _networkTimer = null;

    if (!hasNetwork) {
      return;
    }

    // Evita ejecutar múltiples sincronizaciones por cambios breves de red.
    _networkTimer = Timer(networkDebounce, () {
      unawaited(requestSync(followUpIfBusy: true));
    });
  }

  /// Actualiza el catálogo previamente almacenado y recupera
  /// una primera descarga o una paginación interrumpida.
  Future<void> requestSync({bool followUpIfBusy = false}) {
    if (!_active || _disposed) {
      return Future<void>.value();
    }

    final current = _currentOperation;

    if (current != null) {
      if (followUpIfBusy) {
        _pending = true;
      }

      return current;
    }

    return _startOperation(_runAutomatic);
  }

  /// Permite al usuario solicitar manualmente la siguiente página.
  Future<void> loadMore() {
    if (!_active || _disposed) {
      return Future<void>.value();
    }

    final current = _currentOperation;

    if (current != null) {
      return current;
    }

    return _startOperation(() async {
      await syncNextPage();
    });
  }

  Future<void> _startOperation(Future<void> Function() operation) {
    final future =
        Future<void>.microtask(() async {
          await _execute(operation);

          while (_pending && _active && !_disposed) {
            _pending = false;

            await _execute(_runAutomatic);
          }
        }).whenComplete(() {
          _currentOperation = null;

          if (!_busyController.isClosed) {
            _busyController.add(false);
          }
        });

    _currentOperation = future;

    _busyController.add(true);

    return future;
  }

  Future<void> _execute(Future<void> Function() operation) async {
    if (!_active || _disposed) {
      return;
    }

    final retryNotBefore = _retryNotBefore;

    if (retryNotBefore != null && _now().isBefore(retryNotBefore)) {
      return;
    }

    _retryNotBefore = null;

    try {
      await operation();
    } catch (error, stackTrace) {
      if (error is RateLimitFailure) {
        final retryAfter = error.retryAfter;

        if (retryAfter != null) {
          _retryNotBefore = _now().add(retryAfter);
        }
      }

      // Los servicios de sincronización conservan y registran
      // el estado de los datos locales ante fallos remotos.
      onError?.call(error, stackTrace);
    }
  }

  Future<void> _runAutomatic() async {
    await refreshStoredCatalog();

    if (!_active || _disposed) {
      return;
    }

    final progress = await readPagination();

    if (!_active || _disposed) {
      return;
    }

    if (progress?.status == SyncStatus.exhausted) {
      return;
    }

    final needsPage =
        progress == null ||
        progress.status == SyncStatus.idle ||
        progress.status == SyncStatus.failed ||
        progress.status == SyncStatus.syncing ||
        progress.paginationMarker == null ||
        progress.paginationMarker == '0';

    if (needsPage) {
      await syncNextPage();
    }
  }

  /// Libera los recursos y espera la operación activa antes de cerrar.
  Future<void> dispose() async {
    if (_disposed) {
      return;
    }

    _disposed = true;

    pause();

    await _subscription?.cancel();
    _subscription = null;

    await _currentOperation;

    await _busyController.close();
  }
}
