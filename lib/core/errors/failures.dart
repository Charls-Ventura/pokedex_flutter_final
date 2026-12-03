/// Representa un fallo de la aplicación sin depender de Flutter,
/// GraphQL, HTTP ni de la implementación de la base de datos.
sealed class Failure implements Exception {
  final String message;

  const Failure(this.message);

  /// Indica si el fallo permite considerar un reintento automático.
  ///
  /// El coordinador de sincronización decidirá cuándo reintentar
  /// y cuántos intentos realizar.
  bool get isRetryable => false;

  @override
  String toString() => '$runtimeType: $message';
}

/// Fallo de comunicación con el servicio remoto.
///
/// No implica necesariamente que el dispositivo esté sin Internet.
final class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'No se pudo establecer comunicación con el servicio.',
  ]);

  @override
  bool get isRetryable => true;
}

/// La solicitud superó el tiempo máximo de espera establecido.
final class TimeoutFailure extends Failure {
  const TimeoutFailure([
    super.message = 'El servicio tardó demasiado en responder.',
  ]);

  @override
  bool get isRetryable => true;
}

/// El servicio remoto respondió con un código HTTP de error.
final class ServerFailure extends Failure {
  final int statusCode;

  const ServerFailure({
    required this.statusCode,
    String message = 'El servicio remoto devolvió un error.',
  }) : super(message);

  @override
  bool get isRetryable =>
      statusCode == 408 ||
      statusCode == 500 ||
      statusCode == 502 ||
      statusCode == 503 ||
      statusCode == 504;
}

/// El servicio remoto limitó temporalmente las solicitudes.
final class RateLimitFailure extends Failure {
  final Duration? retryAfter;

  const RateLimitFailure({
    this.retryAfter,
    String message = 'Se realizaron demasiadas solicitudes.',
  }) : super(message);

  @override
  bool get isRetryable => true;
}

/// GraphQL devolvió uno o varios errores.
///
/// Una respuesta parcial puede contener datos y errores al mismo
/// tiempo. No debe persistirse automáticamente como información válida.
final class GraphqlFailure extends Failure {
  final bool isPartialResponse;

  const GraphqlFailure({
    this.isPartialResponse = false,
    String message = 'La consulta GraphQL devolvió errores.',
  }) : super(message);
}

/// La respuesta remota no tiene el formato esperado.
final class InvalidResponseFailure extends Failure {
  const InvalidResponseFailure([
    super.message = 'El servicio devolvió información inválida.',
  ]);
}

/// Representa un fallo que no pertenece a las categorías anteriores.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'Ocurrió un error inesperado.']);
}
