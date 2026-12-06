import 'package:material_ui/material_ui.dart';

import 'package:pokedex_flutter/core/network/api_health_service.dart';
import 'package:pokedex_flutter/core/sync/sync_metadata.dart';

class ConnectivityIndicator extends StatefulWidget {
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

  @override
  State<ConnectivityIndicator> createState() => _ConnectivityIndicatorState();
}

class _ConnectivityIndicatorState extends State<ConnectivityIndicator> {
  static const _background = Color(0xFF151820);
  static const _muted = Color(0xFFADB6C7);
  static const _border = Color(0xFF303440);

  bool _expanded = false;

  DateTime? get _lastSuccessAt {
    final paginationDate = widget.pagination?.lastSuccessAt;
    final refreshDate = widget.refresh?.lastSuccessAt;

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
    return switch (widget.health.status) {
      ApiHealthStatus.online => 'Online',
      ApiHealthStatus.offline => 'Offline',
      ApiHealthStatus.serviceUnavailable => 'Servicio no disponible',
      ApiHealthStatus.unknown => 'Comprobando servicio',
    };
  }

  String get _statusLabel {
    if (widget.health.status == ApiHealthStatus.offline ||
        widget.health.status == ApiHealthStatus.serviceUnavailable) {
      return _serviceLabel;
    }

    if (widget.isSyncing) return 'Sincronizando';

    return _serviceLabel;
  }

  Color get _statusColor {
    if (widget.health.status == ApiHealthStatus.offline ||
        widget.health.status == ApiHealthStatus.serviceUnavailable) {
      return const Color(0xFFFFC16C);
    }

    if (widget.isSyncing) {
      return const Color(0xFF61B8FF);
    }

    if (widget.health.status == ApiHealthStatus.online) {
      return const Color(0xFF71E38C);
    }

    return _muted;
  }

  IconData get _statusIcon {
    if (widget.health.status == ApiHealthStatus.offline) {
      return Icons.wifi_off;
    }

    if (widget.health.status == ApiHealthStatus.serviceUnavailable) {
      return Icons.warning_amber;
    }

    if (widget.isSyncing) {
      return Icons.sync;
    }

    return widget.health.isOnline ? Icons.wifi : Icons.cloud_queue;
  }

  String get _freshnessLabel {
    final date = _lastSuccessAt;

    return date == null
        ? 'Sin sincronización exitosa'
        : 'Última sincronización: ${_formatDate(date)}';
  }

  String? get _activityLabel {
    if (widget.isSyncing) {
      return _statusLabel == 'Sincronizando'
          ? '$_serviceLabel · Puedes seguir navegando'
          : 'Actualización en curso';
    }

    if (widget.pagination?.status == SyncStatus.failed ||
        widget.refresh?.status == SyncStatus.failed) {
      return 'Actualización pendiente';
    }

    return null;
  }

  void _toggleExpanded() {
    setState(() {
      _expanded = !_expanded;
    });
  }

  // --------------------------------------------------
  // ENCABEZADO COMPACTO
  // --------------------------------------------------

  Widget _buildCompactHeader() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: const ValueKey('connectivity-toggle'),
        onTap: _toggleExpanded,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            children: [
              Icon(_statusIcon, color: _statusColor, size: 16),

              const SizedBox(width: 7),

              Flexible(
                child: Text(
                  _statusLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),

              const SizedBox(width: 9),

              Container(
                width: 3,
                height: 3,
                decoration: const BoxDecoration(
                  color: _muted,
                  shape: BoxShape.circle,
                ),
              ),

              const SizedBox(width: 9),

              const Expanded(
                child: Text(
                  'Origen: datos locales',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _muted,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              if (widget.isSyncing) ...[
                const SizedBox(width: 6),
                const SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.8,
                    color: Color(0xFF61B8FF),
                  ),
                ),
              ],

              const SizedBox(width: 7),

              Icon(
                _expanded
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                color: _muted,
                size: 21,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // INFORMACIÓN DESPLEGABLE
  // --------------------------------------------------

  Widget _buildExpandedDetails() {
    final activity = _activityLabel;

    return Container(
      key: const ValueKey('connectivity-details'),
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(13, 10, 13, 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: _border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Row(
            children: [
              Icon(Icons.storage_outlined, size: 16, color: _muted),
              SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Origen: datos locales',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.history_rounded, size: 16, color: _muted),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  _freshnessLabel,
                  style: const TextStyle(color: _muted, fontSize: 11),
                ),
              ),
            ],
          ),

          if (activity != null) ...[
            const SizedBox(height: 10),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  widget.isSyncing ? Icons.sync : Icons.info_outline,
                  size: 16,
                  color: _statusColor,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    activity,
                    style: TextStyle(color: _statusColor, fontSize: 11),
                  ),
                ),
              ],
            ),
          ],

          if (widget.isSyncing) ...[
            const SizedBox(height: 11),
            const LinearProgressIndicator(
              minHeight: 2,
              color: Color(0xFF61B8FF),
              backgroundColor: _border,
            ),
          ],
        ],
      ),
    );
  }

  // --------------------------------------------------
  // COMPONENTE PRINCIPAL
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final activity = _activityLabel;

    final semanticLabel = [
      _statusLabel,
      'Origen: datos locales',
      _freshnessLabel,
      ?activity,
      _expanded ? 'Ocultar detalles' : 'Mostrar detalles',
    ].join('. ');

    return Semantics(
      container: true,
      liveRegion: true,
      label: semanticLabel,
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          color: _background,
          border: Border(bottom: BorderSide(color: _border)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildCompactHeader(),

            AnimatedSize(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeInOut,
              alignment: Alignment.topCenter,
              child: _expanded
                  ? _buildExpandedDetails()
                  : const SizedBox(width: double.infinity, height: 0),
            ),
          ],
        ),
      ),
    );
  }
}
