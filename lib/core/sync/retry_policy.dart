import '../errors/failures.dart';

/// Política de reintentos con backoff exponencial.
class RetryPolicy {
  final int maxAttempts;
  final Duration initialDelay;
  final Duration maxDelay;

  final Future<void> Function(Duration) _sleep;

  RetryPolicy({
    this.maxAttempts = 4,
    this.initialDelay = const Duration(seconds: 1),
    this.maxDelay = const Duration(seconds: 30),
    Future<void> Function(Duration)? sleep,
  }) : _sleep = sleep ?? _defaultSleep {
    if (maxAttempts < 1) {
      throw ArgumentError.value(
        maxAttempts,
        'maxAttempts',
        'Debe ser mayor o igual a 1.',
      );
    }

    if (initialDelay <= Duration.zero) {
      throw ArgumentError.value(
        initialDelay,
        'initialDelay',
        'Debe ser mayor que cero.',
      );
    }

    if (maxDelay < initialDelay) {
      throw ArgumentError.value(
        maxDelay,
        'maxDelay',
        'No puede ser menor que initialDelay.',
      );
    }
  }

  static Future<void> _defaultSleep(Duration duration) {
    return Future<void>.delayed(duration);
  }

  /// Ejecuta una operación y reintenta únicamente fallos recuperables.
  Future<T> run<T>(
    Future<T> Function() operation, {
    bool Function()? canRetry,
    void Function(int nextAttempt, Duration delay, Failure failure)? onRetry,
  }) async {
    var attempt = 1;
    var backoff = initialDelay;

    while (true) {
      try {
        return await operation();
      } on Failure catch (failure) {
        if (!failure.isRetryable || attempt >= maxAttempts) {
          rethrow;
        }

        if (canRetry != null && !canRetry()) {
          rethrow;
        }

        var delay = backoff;

        if (failure is RateLimitFailure) {
          final retryAfter = failure.retryAfter;

          if (retryAfter != null) {
            // Nunca reintentar antes del plazo indicado por el servidor.
            // Si supera nuestro límite, finalizamos esta operación.
            if (retryAfter > maxDelay) {
              rethrow;
            }

            if (retryAfter > delay) {
              delay = retryAfter;
            }
          }
        }

        onRetry?.call(attempt + 1, delay, failure);

        await _sleep(delay);

        if (canRetry != null && !canRetry()) {
          rethrow;
        }

        attempt++;
        backoff = _nextBackoff(backoff);
      }
    }
  }

  Duration _nextBackoff(Duration current) {
    if (current >= maxDelay - current) {
      return maxDelay;
    }

    return current + current;
  }
}
