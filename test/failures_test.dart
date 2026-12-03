import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_flutter/core/errors/failures.dart';

void main() {
  group('Modelo de errores', () {
    test('Los errores de red permiten reintentos', () {
      const failure = NetworkFailure();

      expect(failure, isA<Failure>());
      expect(failure.isRetryable, isTrue);
    });

    test('Los errores de timeout permiten reintentos', () {
      const failure = TimeoutFailure();

      expect(failure.isRetryable, isTrue);
    });

    test('Los errores HTTP temporales permiten reintentos', () {
      for (final statusCode in [408, 500, 502, 503, 504]) {
        final failure = ServerFailure(statusCode: statusCode);

        expect(failure.isRetryable, isTrue);
        expect(failure.statusCode, statusCode);
      }
    });

    test('Los errores HTTP permanentes no permiten reintentos', () {
      for (final statusCode in [400, 401, 403, 404]) {
        final failure = ServerFailure(statusCode: statusCode);

        expect(failure.isRetryable, isFalse);
      }
    });

    test('La limitación de tasa conserva el tiempo de espera', () {
      const failure = RateLimitFailure(retryAfter: Duration(seconds: 30));

      expect(failure.isRetryable, isTrue);
      expect(failure.retryAfter, const Duration(seconds: 30));
    });

    test('GraphQL distingue las respuestas parciales', () {
      const failure = GraphqlFailure(isPartialResponse: true);

      expect(failure.isPartialResponse, isTrue);
      expect(failure.isRetryable, isFalse);
    });

    test('Las respuestas inválidas no permiten reintentos', () {
      const failure = InvalidResponseFailure();

      expect(failure.isRetryable, isFalse);
    });

    test('Los errores inesperados no permiten reintentos', () {
      const failure = UnexpectedFailure();

      expect(failure.isRetryable, isFalse);
    });

    test('Los fallos contienen un mensaje comprensible', () {
      const failure = NetworkFailure('Error de conexión');

      expect(failure.message, 'Error de conexión');
      expect(failure.toString(), contains('NetworkFailure'));
      expect(failure.toString(), contains('Error de conexión'));
    });
  });
}
