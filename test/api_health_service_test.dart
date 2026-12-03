import 'dart:async';
import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:pokedex_flutter/core/errors/failures.dart';
import 'package:pokedex_flutter/core/network/api_health_service.dart';
import 'package:pokedex_flutter/core/network/graphql_client.dart';

/// Simula una conexión Wi-Fi disponible.
Future<List<ConnectivityResult>> _wifi() async {
  return [ConnectivityResult.wifi];
}

/// Genera una respuesta GraphQL simulada.
http.Response _jsonResponse(Map<String, dynamic> body) {
  return http.Response(
    jsonEncode(body),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

/// Genera una respuesta válida para la comprobación de salud.
http.Response _healthyResponse() {
  return _jsonResponse({
    'data': {
      'pokemon': [
        {'id': 1},
      ],
    },
  });
}

/// Construye un servicio aislado, sin utilizar Internet real
/// ni depender del estado de red del dispositivo.
ApiHealthService _createService(
  Future<http.Response> Function(http.Request) handler, {
  Future<List<ConnectivityResult>> Function()? connectivity,
}) {
  final client = GraphqlClient(client: MockClient(handler));

  addTearDown(client.dispose);

  return ApiHealthService(
    client: client,
    checkConnectivity: connectivity ?? _wifi,
  );
}

void main() {
  group('Disponibilidad real de PokeAPI', () {
    test('Sin conectividad no realiza solicitudes GraphQL', () async {
      var requests = 0;

      final service = _createService(
        (_) async {
          requests++;
          return _healthyResponse();
        },
        connectivity: () async {
          return [ConnectivityResult.none];
        },
      );

      final result = await service.check();

      expect(result.status, ApiHealthStatus.offline);
      expect(result.isOnline, isFalse);
      expect(requests, 0);
    });

    test('Red disponible y GraphQL válido producen Online', () async {
      final service = _createService((request) async {
        final body = jsonDecode(request.body);

        expect(request.method, 'POST');
        expect(body['query'], ApiHealthService.healthQuery);

        return _healthyResponse();
      });

      final result = await service.check();

      expect(result.status, ApiHealthStatus.online);
      expect(result.isOnline, isTrue);
      expect(result.failure, isNull);
    });

    test('Rechaza respuestas de salud con datos inválidos', () async {
      for (final pokemon in <dynamic>[
        null,
        [],
        [
          {'id': null},
        ],
        [
          {'id': 'incorrecto'},
        ],
        [
          {'id': 0},
        ],
        [
          {'id': 1},
          {'id': 2},
        ],
      ]) {
        final service = _createService(
          (_) async => _jsonResponse({
            'data': {'pokemon': pokemon},
          }),
        );

        final result = await service.check();

        expect(result.status, ApiHealthStatus.serviceUnavailable);
        expect(result.failure, isA<InvalidResponseFailure>());
      }
    });

    test('Wi-Fi con HTTP 503 no se clasifica como Online', () async {
      final service = _createService(
        (_) async => http.Response('Servicio no disponible', 503),
      );

      final result = await service.check();

      expect(result.status, ApiHealthStatus.serviceUnavailable);
      expect(result.isOnline, isFalse);
      expect(result.failure, isA<ServerFailure>());
    });

    test('Un timeout indica servicio no disponible', () async {
      final service = _createService((_) async {
        throw TimeoutException('Tiempo de espera agotado');
      });

      final result = await service.check();

      expect(result.status, ApiHealthStatus.serviceUnavailable);
      expect(result.failure, isA<TimeoutFailure>());
    });

    test('Los errores parciales de GraphQL impiden Online', () async {
      final service = _createService(
        (_) async => _jsonResponse({
          'data': {
            'pokemon': [
              {'id': 1},
            ],
          },
          'errors': [
            {'message': 'Respuesta parcial'},
          ],
        }),
      );

      final result = await service.check();

      expect(result.status, ApiHealthStatus.serviceUnavailable);
      expect(
        result.failure,
        isA<GraphqlFailure>().having(
          (failure) => failure.isPartialResponse,
          'isPartialResponse',
          isTrue,
        ),
      );
    });

    test('Conserva la información de limitación de solicitudes', () async {
      final service = _createService(
        (_) async => http.Response(
          'Too Many Requests',
          429,
          headers: {'retry-after': '30'},
        ),
      );

      final result = await service.check();

      expect(result.status, ApiHealthStatus.serviceUnavailable);
      expect(
        result.failure,
        isA<RateLimitFailure>().having(
          (failure) => failure.retryAfter,
          'retryAfter',
          const Duration(seconds: 30),
        ),
      );
    });

    test('Una lista de conexiones vacía produce estado desconocido', () async {
      var requests = 0;

      final service = _createService((_) async {
        requests++;
        return _healthyResponse();
      }, connectivity: () async => []);

      final result = await service.check();

      expect(result.status, ApiHealthStatus.unknown);
      expect(requests, 0);
    });

    test('Un fallo al comprobar la red produce estado desconocido', () async {
      var requests = 0;

      final service = _createService(
        (_) async {
          requests++;
          return _healthyResponse();
        },
        connectivity: () async {
          throw Exception('No se pudo comprobar la red');
        },
      );

      final result = await service.check();

      expect(result.status, ApiHealthStatus.unknown);
      expect(requests, 0);
    });

    test('Detecta la pérdida de red durante la comprobación', () async {
      var checks = 0;

      final service = _createService(
        (_) async => _healthyResponse(),
        connectivity: () async {
          checks++;

          return checks == 1
              ? [ConnectivityResult.wifi]
              : [ConnectivityResult.none];
        },
      );

      final result = await service.check();

      expect(result.status, ApiHealthStatus.offline);
      expect(result.isOnline, isFalse);
      expect(checks, 2);
    });

    test('No declara Online si falla la comprobación final de red', () async {
      var checks = 0;

      final service = _createService(
        (_) async => _healthyResponse(),
        connectivity: () async {
          checks++;

          if (checks == 1) {
            return [ConnectivityResult.wifi];
          }

          throw Exception('Error al comprobar nuevamente la red');
        },
      );

      final result = await service.check();

      expect(result.status, ApiHealthStatus.unknown);
      expect(result.isOnline, isFalse);
    });

    test('Comparte comprobaciones concurrentes y permite nuevas', () async {
      var requests = 0;

      final completer = Completer<http.Response>();

      final service = _createService((_) {
        requests++;
        return completer.future;
      });

      final first = service.check();
      final second = service.check();

      expect(identical(first, second), isTrue);

      completer.complete(_healthyResponse());

      final results = await Future.wait([first, second]);

      expect(requests, 1);
      expect(results.first.isOnline, isTrue);
      expect(results.last.isOnline, isTrue);

      final nextResult = await service.check();

      expect(nextResult.isOnline, isTrue);
      expect(requests, 2);
    });
  });
}
