import '../errors/failures.dart';
import '../network/api_health_service.dart';
import 'retry_policy.dart';

class SyncCoordinator {
  final Future<ApiHealthResult> Function() checkHealth;

  final RetryPolicy retryPolicy;

  final void Function(Failure failure)? onRemoteFailure;

  final void Function(int nextAttempt, Duration delay, Failure failure)?
  onRetry;

  SyncCoordinator({
    required this.checkHealth,
    required this.retryPolicy,
    this.onRemoteFailure,
    this.onRetry,
  });

  Future<T> run<T>(Future<T> Function() operation) {
    var allowRetry = true;

    return retryPolicy.run<T>(
      () async {
        final health = await checkHealth();

        switch (health.status) {
          case ApiHealthStatus.online:
            try {
              return await operation();
            } on Failure catch (failure) {
              onRemoteFailure?.call(failure);

              rethrow;
            }

          case ApiHealthStatus.offline:
            allowRetry = false;

            throw const NetworkFailure(
              'No hay conexión de red. Se conservarán los datos locales.',
            );

          case ApiHealthStatus.unknown:
            allowRetry = false;

            throw const UnexpectedFailure(
              'No se pudo determinar el estado de conectividad.',
            );

          case ApiHealthStatus.serviceUnavailable:
            throw health.failure ??
                const UnexpectedFailure('PokeAPI no está disponible.');
        }
      },
      canRetry: () => allowRetry,
      onRetry: onRetry,
    );
  }
}
