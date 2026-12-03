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

  DateTime? get _lastSuccessAt {
    final paginationDate = pagination?.lastSuccessAt;
    final refreshDate = refresh?.lastSuccessAt;

    if (paginationDate == null) {
      return refreshDate;
    }

    if (refreshDate == null) {
      return paginationDate;
    }

    return paginationDate.isAfter(refreshDate) ? paginationDate : refreshDate;
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();

    String pad(int value) {
      return value.toString().padLeft(2, '0');
    }

    return '${pad(local.day)}/${pad(local.month)}/${local.year} '
        '${pad(local.hour)}:${pad(local.minute)}';
  }

  String get _serviceLabel {
    return switch (health.status) {
      ApiHealthStatus.unknown => 'Comprobando servicio',
      ApiHealthStatus.offline => 'Offline',
      ApiHealthStatus.online => 'Online',
      ApiHealthStatus.serviceUnavailable => 'Servicio no disponible',
    };
  }

  String get _statusLabel {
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

  String get _freshnessLabel {
    final date = _lastSuccessAt;

    if (date == null) {
      return 'Sin sincronización exitosa';
    }

    return 'Última sincronización: ${_formatDate(date)}';
  }

  String? get _activityLabel {
    if (isSyncing) {
      if (_statusLabel == 'Sincronizando') {
        return '$_serviceLabel · Puedes seguir navegando';
      }

      return 'Actualización en curso';
    }

    if (pagination?.status == SyncStatus.failed ||
        refresh?.status == SyncStatus.failed) {
      return 'Actualización pendiente';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final activity = _activityLabel;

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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        color: colors.surfaceContainerHighest,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(_statusIcon, size: 24, color: colors.onSurface),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _statusLabel,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    'Origen: datos locales',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurface,
                    ),
                  ),

                  Text(
                    _freshnessLabel,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurface,
                    ),
                  ),

                  if (activity != null)
                    Text(
                      activity,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurface,
                      ),
                    ),

                  if (isSyncing) ...[
                    const SizedBox(height: 8),
                    const LinearProgressIndicator(),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
