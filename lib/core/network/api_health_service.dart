import 'package:connectivity_plus/connectivity_plus.dart';

import '../errors/failures.dart';
import 'graphql_client.dart';

/// Representa la disponibilidad efectiva del servicio remoto.
///
/// La actividad de sincronización se modelará de manera independiente.
enum ApiHealthStatus { unknown, offline, online, serviceUnavailable }

/// Resultado de una comprobación de disponibilidad.
class ApiHealthResult {
  final ApiHealthStatus status;
  final Failure? failure;

  const ApiHealthResult(this.status, {this.failure});

  bool get isOnline => status == ApiHealthStatus.online;
}

/// Comprueba la conectividad del dispositivo y la disponibilidad
/// efectiva de PokeAPI mediante una consulta GraphQL ligera.
class ApiHealthService {
  final GraphqlClient client;

  final Future<List<ConnectivityResult>> Function() _checkConnectivity;

  Future<ApiHealthResult>? _inFlight;

  ApiHealthService({
    required this.client,
    Future<List<ConnectivityResult>> Function()? checkConnectivity,
  }) : _checkConnectivity =
           checkConnectivity ?? Connectivity().checkConnectivity;

  /// Solicita únicamente un identificador para comprobar que
  /// el servicio GraphQL responde con información válida.
  static const String healthQuery = '''
    query ApiHealth {
      pokemon(limit: 1, order_by: {id: asc}) {
        id
      }
    }
  ''';

  /// Evita ejecutar comprobaciones concurrentes duplicadas.
  ///
  /// Si ya existe una comprobación en curso, todos los consumidores
  /// reciben el resultado de la misma operación.
  Future<ApiHealthResult> check() {
    return _inFlight ??= _performCheck().whenComplete(() {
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

    Failure? failure;

    try {
      final data = await client.query(healthQuery);

      _validateHealthResponse(data);
    } on Failure catch (error) {
      failure = error;
    } on Exception {
      failure = const UnexpectedFailure(
        'No se pudo comprobar la disponibilidad de PokeAPI.',
      );
    }

    // La conectividad puede cambiar mientras GraphQL responde.
    // Volvemos a comprobarla antes de clasificar el resultado.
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

  /// Comprueba si existe una interfaz de red disponible.
  ///
  /// null representa un estado que no pudo determinarse.
  Future<bool?> _readNetwork() async {
    try {
      final results = await _checkConnectivity();

      if (results.isEmpty) {
        return null;
      }

      return results.any((result) => result != ConnectivityResult.none);
    } on Exception {
      return null;
    }
  }

  /// Verifica que GraphQL devolvió exactamente el registro esperado.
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
}
