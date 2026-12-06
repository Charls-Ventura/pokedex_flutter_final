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

  static const _background = Color(0xFF151820);
  static const _muted = Color(0xFFADB6C7);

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

  String get _serviceLabel {
    return switch (health.status) {
      ApiHealthStatus.online => 'Online',
      ApiHealthStatus.offline => 'Offline',
      ApiHealthStatus.serviceUnavailable => 'Servicio no disponible',
      ApiHealthStatus.unknown => 'Comprobando servicio',
    };
  }

  String get _statusLabel {
    if (health.status == ApiHealthStatus.offline ||
        health.status == ApiHealthStatus.serviceUnavailable) {
      return _serviceLabel;
    }

    if (isSyncing) return 'Sincronizando';

    return _serviceLabel;
  }

  Color get _statusColor {
    if (health.status == ApiHealthStatus.offline ||
        health.status == ApiHealthStatus.serviceUnavailable) {
      return const Color(0xFFFFC16C);
    }

    if (isSyncing) {
      return const Color(0xFF61B8FF);
    }

    if (health.status == ApiHealthStatus.online) {
      return const Color(0xFF71E38C);
    }

    return _muted;
  }

  IconData get _statusIcon {
    if (health.status == ApiHealthStatus.offline) {
      return Icons.wifi_off;
    }

    if (health.status == ApiHealthStatus.serviceUnavailable) {
      return Icons.warning_amber;
    }

    if (isSyncing) return Icons.sync;

    return health.isOnline ? Icons.wifi : Icons.cloud_queue;
  }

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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: const BoxDecoration(
          color: _background,
          border: Border(bottom: BorderSide(color: Color(0xFF303440))),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(_statusIcon, size: 17, color: statusColor),

                const SizedBox(width: 9),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _statusLabel,
                        softWrap: true,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),

                      const SizedBox(height: 2),

                      const Text(
                        'Origen: datos locales',
                        softWrap: true,
                        style: TextStyle(color: _muted, fontSize: 10),
                      ),

                      const SizedBox(height: 2),

                      Text(
                        _freshnessLabel,
                        softWrap: true,
                        style: const TextStyle(color: _muted, fontSize: 10),
                      ),

                      if (activity != null) ...[
                        const SizedBox(height: 3),
                        Text(
                          activity,
                          softWrap: true,
                          style: TextStyle(color: statusColor, fontSize: 10),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),

            if (isSyncing) ...[
              const SizedBox(height: 7),
              const LinearProgressIndicator(minHeight: 2),
            ],
          ],
        ),
      ),
    );
  }
}
