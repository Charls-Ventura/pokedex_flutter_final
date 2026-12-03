import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:pokedex_flutter/core/errors/failures.dart';

/// Cliente encargado de realizar consultas GraphQL a PokeAPI.
///
/// No depende de widgets ni de la persistencia local.
/// Traduce los errores de comunicación a fallos tipados.
class GraphqlClient {
  static const String endpoint = String.fromEnvironment(
    'POKEAPI_GRAPHQL_ENDPOINT',
    defaultValue: 'https://graphql.pokeapi.co/v1beta2',
  );

  static const Duration defaultTimeout = Duration(seconds: 15);

  final http.Client _client;
  final Uri _endpoint;
  final Duration timeout;

  GraphqlClient({
    http.Client? client,
    String? endpointUrl,
    this.timeout = defaultTimeout,
  }) : _client = client ?? http.Client(),
       _endpoint = Uri.parse(endpointUrl ?? endpoint);

  /// Ejecuta una consulta GraphQL y devuelve únicamente datos válidos.
  Future<Map<String, dynamic>> query(
    String document, {
    Map<String, dynamic> variables = const {},
  }) async {
    final http.Response response;

    try {
      response = await _client
          .post(
            _endpoint,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'query': document, 'variables': variables}),
          )
          .timeout(timeout);
    } on TimeoutException {
      throw const TimeoutFailure();
    } on SocketException {
      throw const NetworkFailure();
    } on http.ClientException {
      throw const NetworkFailure();
    } on Exception {
      throw const UnexpectedFailure(
        'No se pudo completar la solicitud al servicio remoto.',
      );
    }

    _validateHttpResponse(response);

    final dynamic decoded;

    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const InvalidResponseFailure('PokeAPI devolvió un JSON inválido.');
    }

    if (decoded is! Map<String, dynamic>) {
      throw const InvalidResponseFailure(
        'La respuesta GraphQL no es un objeto válido.',
      );
    }

    final data = decoded['data'];

    // GraphQL puede responder HTTP 200 y contener errores.
    if (decoded.containsKey('errors')) {
      final errors = decoded['errors'];

      if (errors is! List ||
          errors.isEmpty ||
          errors.any((error) {
            if (error is! Map<String, dynamic>) {
              return true;
            }

            final message = error['message'];

            return message is! String || message.trim().isEmpty;
          })) {
        throw const InvalidResponseFailure(
          'La estructura de errores GraphQL no es válida.',
        );
      }

      // Se rechazan las respuestas parciales para impedir
      // que información incompleta sobrescriba datos locales válidos.
      throw GraphqlFailure(isPartialResponse: data is Map<String, dynamic>);
    }

    if (data is! Map<String, dynamic>) {
      throw const InvalidResponseFailure(
        'La respuesta GraphQL no contiene datos válidos.',
      );
    }

    return data;
  }

  /// Traduce los códigos HTTP a fallos de la aplicación.
  void _validateHttpResponse(http.Response response) {
    final statusCode = response.statusCode;

    if (statusCode == 429) {
      throw RateLimitFailure(
        retryAfter: _parseRetryAfter(response.headers['retry-after']),
      );
    }

    if (statusCode != 200) {
      throw ServerFailure(
        statusCode: statusCode,
        message: 'El servicio devolvió el código HTTP $statusCode.',
      );
    }
  }

  /// Interpreta Retry-After como segundos o como fecha HTTP.
  Duration? _parseRetryAfter(String? header) {
    if (header == null || header.trim().isEmpty) {
      return null;
    }

    final value = header.trim();
    final seconds = int.tryParse(value);

    if (seconds != null) {
      return seconds >= 0 ? Duration(seconds: seconds) : null;
    }

    try {
      final retryDate = HttpDate.parse(value);
      final remaining = retryDate.difference(DateTime.now().toUtc());

      return remaining.isNegative ? Duration.zero : remaining;
    } on Exception {
      return null;
    }
  }

  /// Libera los recursos del cliente HTTP.
  void dispose() {
    _client.close();
  }
}
