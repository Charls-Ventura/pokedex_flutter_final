import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

import '../errors/failures.dart';
import 'graphql_client.dart';

enum ApiHealthStatus { unknown, offline, online, serviceUnavailable }

class ApiHealthResult {
  final ApiHealthStatus status;
  final Failure? failure;

  const ApiHealthResult(this.status, {this.failure});

  bool get isOnline => status == ApiHealthStatus.online;
}

class ApiHealthService {
  final GraphqlClient client;

  final Future<List<ConnectivityResult>> Function() _checkConnectivity;

  final DateTime Function() _now;

  final StreamController<ApiHealthResult> _controller =
      StreamController<ApiHealthResult>.broadcast();

  ApiHealthResult _current = const ApiHealthResult(ApiHealthStatus.unknown);

  Future<ApiHealthResult>? _inFlight;

  StreamSubscription<bool>? _networkSubscription;

  Timer? _periodicTimer;
  Timer? _networkTimer;

  Duration _monitorInterval = const Duration(seconds: 30);
  Duration _networkDebounce = const Duration(milliseconds: 500);

  DateTime? _retryNotBefore;

  bool Function()? _isSyncBusy;
  void Function()? _onRecovered;

  bool _monitoring = false;
  bool _disposed = false;
  bool _probeInProgress = false;

  ApiHealthService({
    required this.client,
    Future<List<ConnectivityResult>> Function()? checkConnectivity,
    DateTime Function()? now,
  }) : _checkConnectivity =
           checkConnectivity ?? Connectivity().checkConnectivity,
       _now = now ?? DateTime.now;

  static const String healthQuery = '''
    query ApiHealth {
      pokemon(limit: 1, order_by: {id: asc}) {
        id
      }
    }
  ''';

  ApiHealthResult get current => _current;

  Stream<ApiHealthResult> get changes => _controller.stream;

  void _publish(ApiHealthResult result) {
    if (_disposed) {
      return;
    }

    _current = result;

    _controller.add(result);
  }

  /// Comparte comprobaciones concurrentes.
  Future<ApiHealthResult> check() {
    if (_disposed) {
      return Future.value(const ApiHealthResult(ApiHealthStatus.unknown));
    }

    return _inFlight ??= _performCheck()
        .then((result) {
          _publish(result);

          return result;
        })
        .whenComplete(() {
          _inFlight = null;
        });
  }

  Future<ApiHealthResult> _performCheck() async {
    final hasNetwork = await _readNetwork();

    if (hasNetwork == null) {
      return const ApiHealthResult(ApiHealthStatus.unknown);
    }

    if (!hasNetwork) {
      return const ApiHealthResult(ApiHealthStatus.offline);
    }

    final retryNotBefore = _retryNotBefore;

    if (retryNotBefore != null) {
      final remaining = retryNotBefore.difference(_now());

      if (remaining > Duration.zero) {
        return ApiHealthResult(
          ApiHealthStatus.serviceUnavailable,
          failure: RateLimitFailure(retryAfter: remaining),
        );
      }

      _retryNotBefore = null;
    }

    Failure? failure;

    try {
      final data = await client.query(healthQuery);

      _validateHealthResponse(data);
    } on Failure catch (error) {
      failure = error;

      _rememberRateLimit(error);
    } on Exception {
      failure = const UnexpectedFailure(
        'No se pudo comprobar la disponibilidad de PokeAPI.',
      );
    }

    final stillHasNetwork = await _readNetwork();

    if (stillHasNetwork == null) {
      return const ApiHealthResult(ApiHealthStatus.unknown);
    }

    if (!stillHasNetwork) {
      return const ApiHealthResult(ApiHealthStatus.offline);
    }

    if (failure != null) {
      return ApiHealthResult(
        ApiHealthStatus.serviceUnavailable,
        failure: failure,
      );
    }

    return const ApiHealthResult(ApiHealthStatus.online);
  }

  /// Registra fallos de las consultas reales del catálogo.
  void reportRemoteFailure(Failure failure) {
    if (_disposed) {
      return;
    }

    _rememberRateLimit(failure);

    if (_current.status == ApiHealthStatus.offline ||
        _current.status == ApiHealthStatus.unknown) {
      return;
    }

    _publish(
      ApiHealthResult(ApiHealthStatus.serviceUnavailable, failure: failure),
    );
  }

  void _rememberRateLimit(Failure failure) {
    if (failure is! RateLimitFailure) {
      return;
    }

    final retryAfter = failure.retryAfter;

    if (retryAfter == null || retryAfter <= Duration.zero) {
      return;
    }

    final nextAllowed = _now().add(retryAfter);

    final previous = _retryNotBefore;

    if (previous == null || nextAllowed.isAfter(previous)) {
      _retryNotBefore = nextAllowed;
    }
  }

  Future<bool?> _readNetwork() async {
    try {
      final results = await _checkConnectivity().timeout(
        const Duration(seconds: 5),
      );

      if (results.isEmpty) {
        return null;
      }

      return results.any((result) => result != ConnectivityResult.none);
    } on Exception {
      return null;
    }
  }

  void _validateHealthResponse(Map<String, dynamic> data) {
    final pokemon = data['pokemon'];

    if (pokemon is! List || pokemon.length != 1) {
      throw const InvalidResponseFailure(
        'La comprobación de PokeAPI devolvió datos inválidos.',
      );
    }

    final item = pokemon.single;

    if (item is! Map<String, dynamic> ||
        item['id'] is! int ||
        (item['id'] as int) <= 0) {
      throw const InvalidResponseFailure(
        'PokeAPI no devolvió un identificador válido.',
      );
    }
  }

  /// Inicia el monitoreo de disponibilidad en primer plano.
  void startMonitoring({
    required Stream<bool> networkChanges,
    required bool Function() isSyncBusy,
    void Function()? onRecovered,
    Duration interval = const Duration(seconds: 30),
    Duration debounce = const Duration(milliseconds: 500),
  }) {
    if (_disposed) {
      return;
    }

    if (interval <= Duration.zero || debounce.isNegative) {
      throw ArgumentError('Los intervalos de monitoreo no son válidos.');
    }

    _isSyncBusy = isSyncBusy;
    _onRecovered = onRecovered;

    _monitorInterval = interval;
    _networkDebounce = debounce;

    _networkSubscription ??= networkChanges.listen(
      _handleNetworkChange,
      onError: (Object error, StackTrace stackTrace) {
        if (_monitoring && !_disposed) {
          _publish(const ApiHealthResult(ApiHealthStatus.unknown));
        }
      },
    );

    resumeMonitoring();
  }

  void _handleNetworkChange(bool hasNetwork) {
    if (!_monitoring || _disposed) {
      return;
    }

    _networkTimer?.cancel();

    _networkTimer = Timer(_networkDebounce, () {
      if (!_monitoring || _disposed) {
        return;
      }

      if (!hasNetwork) {
        _publish(const ApiHealthResult(ApiHealthStatus.offline));

        return;
      }

      unawaited(_probeIfIdle());
    });
  }

  Future<void> _probeIfIdle() async {
    if (!_monitoring ||
        _disposed ||
        _probeInProgress ||
        (_isSyncBusy?.call() ?? false)) {
      return;
    }

    _probeInProgress = true;

    final previous = _current.status;

    try {
      final result = await check();

      if (_monitoring &&
          !_disposed &&
          !(_isSyncBusy?.call() ?? false) &&
          previous == ApiHealthStatus.serviceUnavailable &&
          result.isOnline) {
        _onRecovered?.call();
      }
    } finally {
      _probeInProgress = false;
    }
  }

  void resumeMonitoring() {
    if (_disposed || _monitoring) {
      return;
    }

    _monitoring = true;

    _periodicTimer = Timer.periodic(_monitorInterval, (_) {
      unawaited(_probeIfIdle());
    });

    unawaited(_probeIfIdle());
  }

  void pauseMonitoring() {
    _monitoring = false;

    _periodicTimer?.cancel();
    _periodicTimer = null;

    _networkTimer?.cancel();
    _networkTimer = null;
  }

  Future<void> dispose() async {
    if (_disposed) {
      return;
    }

    _disposed = true;

    pauseMonitoring();

    await _networkSubscription?.cancel();

    await _inFlight;

    await _controller.close();
  }
}
