import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:pokedex_flutter/core/errors/failures.dart';
import 'package:pokedex_flutter/core/network/graphql_client.dart';

const _query = 'query { pokemon { id name } }';

/// Construye un cliente aislado para probar sin Internet.
GraphqlClient _createClient(
  Future<http.Response> Function(http.Request) handler, {
  String? endpointUrl,
  Duration timeout = GraphqlClient.defaultTimeout,
}) {
  final client = GraphqlClient(
    client: MockClient(handler),
    endpointUrl: endpointUrl,
    timeout: timeout,
  );

  addTearDown(client.dispose);

  return client;
}

/// Genera respuestas JSON simuladas.
http.Response _jsonResponse(Map<String, dynamic> body) {
  return http.Response(
    jsonEncode(body),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

void main() {
  group('Cliente GraphQL', () {
    test('Ejecuta consultas utilizando el endpoint configurable', () async {
      const url = 'https://example.com/graphql';

      final client = _createClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.toString(), url);
        expect(request.headers['content-type'], contains('application/json'));

        expect(jsonDecode(request.body), {
          'query': _query,
          'variables': {'limit': 20, 'offset': 0},
        });

        return _jsonResponse({
          'data': {
            'pokemon': [
              {'id': 1, 'name': 'bulbasaur'},
            ],
          },
        });
      }, endpointUrl: url);

      final result = await client.query(
        _query,
        variables: {'limit': 20, 'offset': 0},
      );

      expect(result['pokemon'], [
        {'id': 1, 'name': 'bulbasaur'},
      ]);
    });

    test('Utiliza el endpoint predeterminado de PokeAPI', () async {
      final client = _createClient((request) async {
        expect(request.url.toString(), GraphqlClient.endpoint);

        return _jsonResponse({
          'data': {'pokemon': []},
        });
      });

      final result = await client.query(_query);

      expect(result['pokemon'], isEmpty);
    });

    test('Clasifica HTTP 503 como un fallo temporal', () async {
      final client = _createClient(
        (_) async => http.Response('Servicio no disponible', 503),
      );

      await expectLater(
        client.query(_query),
        throwsA(
          isA<ServerFailure>()
              .having((failure) => failure.statusCode, 'statusCode', 503)
              .having((failure) => failure.isRetryable, 'isRetryable', isTrue),
        ),
      );
    });

    test('Clasifica HTTP 400 como un fallo no reintentable', () async {
      final client = _createClient(
        (_) async => http.Response('Solicitud inválida', 400),
      );

      await expectLater(
        client.query(_query),
        throwsA(
          isA<ServerFailure>()
              .having((failure) => failure.statusCode, 'statusCode', 400)
              .having((failure) => failure.isRetryable, 'isRetryable', isFalse),
        ),
      );
    });

    test('HTTP 429 conserva Retry-After en segundos', () async {
      final client = _createClient(
        (_) async => http.Response(
          'Too Many Requests',
          429,
          headers: {'retry-after': '30'},
        ),
      );

      await expectLater(
        client.query(_query),
        throwsA(
          isA<RateLimitFailure>()
              .having(
                (failure) => failure.retryAfter,
                'retryAfter',
                const Duration(seconds: 30),
              )
              .having((failure) => failure.isRetryable, 'isRetryable', isTrue),
        ),
      );
    });

    test('Interpreta Retry-After como fecha HTTP', () async {
      final retryDate = DateTime.now().toUtc().add(const Duration(minutes: 10));

      final client = _createClient(
        (_) async => http.Response(
          'Too Many Requests',
          429,
          headers: {'retry-after': HttpDate.format(retryDate)},
        ),
      );

      await expectLater(
        client.query(_query),
        throwsA(
          isA<RateLimitFailure>().having(
            (failure) => failure.retryAfter?.inSeconds,
            'retryAfter',
            inInclusiveRange(590, 600),
          ),
        ),
      );
    });

    test('Acepta HTTP 429 sin un Retry-After válido', () async {
      for (final headers in <Map<String, String>>[
        {},
        {'retry-after': 'invalid'},
        {'retry-after': '-10'},
      ]) {
        final client = _createClient(
          (_) async =>
              http.Response('Too Many Requests', 429, headers: headers),
        );

        await expectLater(
          client.query(_query),
          throwsA(
            isA<RateLimitFailure>().having(
              (failure) => failure.retryAfter,
              'retryAfter',
              isNull,
            ),
          ),
        );
      }
    });

    test('Detecta correctamente el timeout', () async {
      final completer = Completer<http.Response>();

      final client = _createClient(
        (_) => completer.future,
        timeout: const Duration(milliseconds: 10),
      );

      try {
        await expectLater(client.query(_query), throwsA(isA<TimeoutFailure>()));
      } finally {
        completer.complete(_jsonResponse({'data': <String, dynamic>{}}));
      }
    });

    test('Traduce ClientException a NetworkFailure', () async {
      final client = _createClient((_) async {
        throw http.ClientException('Error de conexión');
      });

      await expectLater(client.query(_query), throwsA(isA<NetworkFailure>()));
    });

    test('Traduce SocketException a NetworkFailure', () async {
      final client = _createClient((_) async {
        throw const SocketException('Red no disponible');
      });

      await expectLater(client.query(_query), throwsA(isA<NetworkFailure>()));
    });

    test('Detecta errores GraphQL sin datos', () async {
      final client = _createClient(
        (_) async => _jsonResponse({
          'errors': [
            {'message': 'Consulta inválida'},
          ],
        }),
      );

      await expectLater(
        client.query(_query),
        throwsA(
          isA<GraphqlFailure>().having(
            (failure) => failure.isPartialResponse,
            'isPartialResponse',
            isFalse,
          ),
        ),
      );
    });

    test('Rechaza respuestas parciales de GraphQL', () async {
      final client = _createClient(
        (_) async => _jsonResponse({
          'data': {
            'pokemon': [
              {'id': 1, 'name': 'bulbasaur'},
            ],
          },
          'errors': [
            {'message': 'No se pudieron obtener todos los datos'},
          ],
        }),
      );

      await expectLater(
        client.query(_query),
        throwsA(
          isA<GraphqlFailure>().having(
            (failure) => failure.isPartialResponse,
            'isPartialResponse',
            isTrue,
          ),
        ),
      );
    });

    test('Rechaza respuestas que no contienen JSON válido', () async {
      final client = _createClient(
        (_) async => http.Response('<html>Error</html>', 200),
      );

      await expectLater(
        client.query(_query),
        throwsA(isA<InvalidResponseFailure>()),
      );
    });

    test('Rechaza respuestas sin datos válidos', () async {
      for (final body in <Map<String, dynamic>>[
        {},
        {'data': null},
        {'data': []},
        {'data': 'incorrecto'},
      ]) {
        final client = _createClient((_) async => _jsonResponse(body));

        await expectLater(
          client.query(_query),
          throwsA(isA<InvalidResponseFailure>()),
        );
      }
    });

    test('Rechaza estructuras de errores GraphQL inválidas', () async {
      for (final errors in [
        null,
        'error',
        [],
        [
          {'message': ''},
        ],
      ]) {
        final client = _createClient(
          (_) async => _jsonResponse({'errors': errors}),
        );

        await expectLater(
          client.query(_query),
          throwsA(isA<InvalidResponseFailure>()),
        );
      }
    });

    test('Rechaza respuestas con codificación UTF-8 inválida', () async {
      final client = _createClient(
        (_) async => http.Response.bytes([0xff], 200),
      );

      await expectLater(
        client.query(_query),
        throwsA(isA<InvalidResponseFailure>()),
      );
    });
  });
}
