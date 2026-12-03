import 'package:flutter_test/flutter_test.dart';

import 'package:pokedex_flutter/core/errors/failures.dart';
import 'package:pokedex_flutter/core/sync/retry_policy.dart';

void main() {
  group('Politica de reintentos', () {
    late List<Duration> delays;
    late RetryPolicy policy;

    setUp(() {
      delays = [];

      policy = RetryPolicy(
        sleep: (duration) async {
          delays.add(duration);
        },
      );
    });

    test('Una operacion exitosa no genera reintentos', () async {
      var attempts = 0;

      final result = await policy.run(() async {
        attempts++;
        return 'success';
      });

      expect(result, 'success');
      expect(attempts, 1);
      expect(delays, isEmpty);
    });

    test('Recupera errores temporales con backoff exponencial', () async {
      var attempts = 0;
      final reportedAttempts = <int>[];

      final result = await policy.run(
        () async {
          attempts++;

          if (attempts < 4) {
            throw const NetworkFailure();
          }

          return 'success';
        },
        onRetry: (nextAttempt, delay, failure) {
          reportedAttempts.add(nextAttempt);
        },
      );

      expect(result, 'success');
      expect(attempts, 4);

      expect(delays, [
        const Duration(seconds: 1),
        const Duration(seconds: 2),
        const Duration(seconds: 4),
      ]);

      expect(reportedAttempts, [2, 3, 4]);
    });

    test('Respeta el limite maximo de intentos', () async {
      var attempts = 0;

      const failure = TimeoutFailure();

      await expectLater(
        policy.run(() async {
          attempts++;
          throw failure;
        }),
        throwsA(same(failure)),
      );

      expect(attempts, 4);
      expect(delays.length, 3);
    });

    test('No reintenta errores permanentes', () async {
      var attempts = 0;

      const failure = ServerFailure(statusCode: 400);

      await expectLater(
        policy.run(() async {
          attempts++;
          throw failure;
        }),
        throwsA(same(failure)),
      );

      expect(attempts, 1);
      expect(delays, isEmpty);
    });

    test('No reintenta excepciones ajenas al modelo de fallos', () async {
      var attempts = 0;

      await expectLater(
        policy.run(() async {
          attempts++;
          throw StateError('Error de programacion');
        }),
        throwsA(isA<StateError>()),
      );

      expect(attempts, 1);
      expect(delays, isEmpty);
    });

    test('El backoff no supera el retraso maximo', () async {
      var attempts = 0;

      final limitedPolicy = RetryPolicy(
        maxAttempts: 6,
        initialDelay: const Duration(seconds: 1),
        maxDelay: const Duration(seconds: 3),
        sleep: (duration) async {
          delays.add(duration);
        },
      );

      final result = await limitedPolicy.run(() async {
        attempts++;

        if (attempts < 6) {
          throw const TimeoutFailure();
        }

        return true;
      });

      expect(result, isTrue);
      expect(attempts, 6);

      expect(delays, [
        const Duration(seconds: 1),
        const Duration(seconds: 2),
        const Duration(seconds: 3),
        const Duration(seconds: 3),
        const Duration(seconds: 3),
      ]);
    });

    test('Respeta Retry-After cuando supera el backoff', () async {
      var attempts = 0;

      final result = await policy.run(() async {
        attempts++;

        if (attempts == 1) {
          throw const RateLimitFailure(retryAfter: Duration(seconds: 10));
        }

        return true;
      });

      expect(result, isTrue);
      expect(attempts, 2);

      expect(delays, [const Duration(seconds: 10)]);
    });

    test('Conserva el backoff si Retry-After es menor', () async {
      var attempts = 0;

      final result = await policy.run(() async {
        attempts++;

        if (attempts == 1) {
          throw const RateLimitFailure(retryAfter: Duration(milliseconds: 100));
        }

        return true;
      });

      expect(result, isTrue);

      expect(delays, [const Duration(seconds: 1)]);
    });

    test('No reintenta antes de un Retry-After superior al limite', () async {
      var attempts = 0;

      const failure = RateLimitFailure(retryAfter: Duration(seconds: 60));

      await expectLater(
        policy.run(() async {
          attempts++;
          throw failure;
        }),
        throwsA(same(failure)),
      );

      expect(attempts, 1);
      expect(delays, isEmpty);
    });

    test('Permite impedir un reintento antes de la espera', () async {
      var attempts = 0;

      await expectLater(
        policy.run(() async {
          attempts++;
          throw const NetworkFailure();
        }, canRetry: () => false),
        throwsA(isA<NetworkFailure>()),
      );

      expect(attempts, 1);
      expect(delays, isEmpty);
    });

    test('Permite impedir un reintento despues de la espera', () async {
      var attempts = 0;
      var canContinue = true;

      final cancellablePolicy = RetryPolicy(
        sleep: (duration) async {
          delays.add(duration);
          canContinue = false;
        },
      );

      await expectLater(
        cancellablePolicy.run(() async {
          attempts++;
          throw const NetworkFailure();
        }, canRetry: () => canContinue),
        throwsA(isA<NetworkFailure>()),
      );

      expect(attempts, 1);
      expect(delays.length, 1);
    });

    test('Rechaza configuraciones invalidas', () {
      expect(() => RetryPolicy(maxAttempts: 0), throwsArgumentError);

      expect(
        () => RetryPolicy(initialDelay: Duration.zero),
        throwsArgumentError,
      );

      expect(
        () => RetryPolicy(
          initialDelay: const Duration(seconds: 10),
          maxDelay: const Duration(seconds: 5),
        ),
        throwsArgumentError,
      );
    });
  });
}
