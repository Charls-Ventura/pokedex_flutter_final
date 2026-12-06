import 'package:material_ui/material_ui.dart';

import 'package:pokedex_flutter/core/network/api_health_service.dart';
import 'package:pokedex_flutter/core/sync/sync_metadata.dart';

class ConnectivityIndicator extends StatelessWidget {
  final ApiHealthResult health;
  final bool isSyncing;
  final SyncMetadata? pagination;
  final SyncMetadata? refresh;

  const ConnectivityIndicator({
    super.key,
    required this.health,
    required this.isSyncing,
    this.pagination,
    this.refresh,
  });

  static const _red = Color(0xFFD83333);
  static const _ink = Color(0xFF243042);

  // ÚLTIMA SINCRONIZACIÓN
  DateTime? get _lastSuccessAt {
    final paginationDate = pagination?.lastSuccessAt;
    final refreshDate = refresh?.lastSuccessAt;

    if (paginationDate == null) return refreshDate;
    if (refreshDate == null) return paginationDate;

    return paginationDate.isAfter(refreshDate) ? paginationDate : refreshDate;
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();

    String pad(int value) => value.toString().padLeft(2, '0');

    return '${pad(local.day)}/${pad(local.month)}/${local.year} '
        '${pad(local.hour)}:${pad(local.minute)}';
  }

  // ESTADO DE CONECTIVIDAD
  String get _serviceLabel {
    return switch (health.status) {
      ApiHealthStatus.online => 'Online',
      ApiHealthStatus.offline => 'Offline',
      ApiHealthStatus.serviceUnavailable => 'Servicio no disponible',
      ApiHealthStatus.unknown => 'Comprobando servicio',
    };
  }

  String get _statusLabel {
    // Si se pierde la conexión durante la sincronización,
    // se muestra el estado real del servicio.
    if (health.status == ApiHealthStatus.offline ||
        health.status == ApiHealthStatus.serviceUnavailable) {
      return _serviceLabel;
    }

    if (isSyncing) {
      return 'Sincronizando';
    }

    return _serviceLabel;
  }

  IconData get _statusIcon {
    if (health.status == ApiHealthStatus.offline) {
      return Icons.wifi_off;
    }

    if (health.status == ApiHealthStatus.serviceUnavailable) {
      return Icons.warning_amber;
    }

    if (isSyncing) {
      return Icons.sync;
    }

    return health.isOnline ? Icons.wifi : Icons.cloud_queue;
  }

  Color get _statusColor {
    if (health.status == ApiHealthStatus.offline ||
        health.status == ApiHealthStatus.serviceUnavailable) {
      return const Color(0xFFB45309);
    }

    if (isSyncing) {
      return const Color(0xFF2563EB);
    }

    if (health.status == ApiHealthStatus.online) {
      return const Color(0xFF15803D);
    }

    return const Color(0xFF64748B);
  }

  // MENSAJES INFORMATIVOS
  String get _freshnessLabel {
    final date = _lastSuccessAt;

    return date == null
        ? 'Sin sincronización exitosa'
        : 'Última sincronización: ${_formatDate(date)}';
  }

  String? get _activityLabel {
    if (isSyncing) {
      return _statusLabel == 'Sincronizando'
          ? '$_serviceLabel · Puedes seguir navegando'
          : 'Actualización en curso';
    }

    if (pagination?.status == SyncStatus.failed ||
        refresh?.status == SyncStatus.failed) {
      return 'Actualización pendiente';
    }

    return null;
  }

  // INTERFAZ COMPACTA
  @override
  Widget build(BuildContext context) {
    final activity = _activityLabel;
    final statusColor = _statusColor;

    final semanticLabel = [
      _statusLabel,
      'Origen: datos locales',
      _freshnessLabel,
      ?activity,
    ].join('. ');

    return Semantics(
      container: true,
      liveRegion: true,
      excludeSemantics: true,
      label: semanticLabel,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: const BoxDecoration(
          color: Color(0xFFFFF1F1),
          border: Border(bottom: BorderSide(color: Color(0xFFF7D5D5))),
        ),

        // Column permite colocar la barra de progreso
        // debajo del estado de conectividad.
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Ícono principal de la Pokédex.
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: _red.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.catching_pokemon,
                    size: 20,
                    color: _red,
                  ),
                ),

                const SizedBox(width: 10),

                // Expanded evita desbordamientos
                // en pantallas pequeñas.
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'REGISTRO POKÉMON',
                        softWrap: true,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                          color: _ink,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(_statusIcon, size: 17, color: statusColor),

                          const SizedBox(width: 6),

                          Expanded(
                            child: Text(
                              _statusLabel,
                              softWrap: true,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: statusColor,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 3),

                      const Text(
                        'Origen: datos locales',
                        softWrap: true,
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF64748B),
                        ),
                      ),

                      const SizedBox(height: 2),

                      Text(
                        _freshnessLabel,
                        softWrap: true,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF64748B),
                        ),
                      ),

                      if (activity != null) ...[
                        const SizedBox(height: 3),

                        Text(
                          activity,
                          softWrap: true,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),

            // BARRA DE PROGRESO DE SINCRONIZACIÓN
            if (isSyncing) ...[
              const SizedBox(height: 8),

              const LinearProgressIndicator(minHeight: 2),
            ],
          ],
        ),
      ),
    );
  }
}
