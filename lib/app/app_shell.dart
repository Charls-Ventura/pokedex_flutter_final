import 'package:material_ui/material_ui.dart';

import 'package:pokedex_flutter/core/network/api_health_service.dart';
import 'package:pokedex_flutter/core/sync/automatic_sync_service.dart';
import 'package:pokedex_flutter/core/sync/sync_metadata.dart';
import 'package:pokedex_flutter/features/connectivity/presentation/widgets/connectivity_indicator.dart';

class AppShell extends StatelessWidget {
  final Widget child;
  final ApiHealthService healthService;
  final AutomaticSyncService automaticSync;
  final Stream<bool>? detailBusyChanges;
  final Stream<SyncMetadata?> paginationStream;
  final Stream<SyncMetadata?> refreshStream;

  const AppShell({
    super.key,
    required this.child,
    required this.healthService,
    required this.automaticSync,
    this.detailBusyChanges,
    required this.paginationStream,
    required this.refreshStream,
  });

  static const Color _background = Color(0xFF090B10);
  static const Color _red = Color(0xFFE53935);
  static const Color _deepRed = Color(0xFF9F1823);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildPokedexHeader(),
            _buildConnectivityHeader(),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }

  Widget _buildPokedexHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_red, _deepRed],
        ),
        border: Border(bottom: BorderSide(color: Color(0xFFFF6969), width: 2)),
      ),
      child: Column(
        children: [
          // Franja tecnológica superior.
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 9, 18, 0),
            child: Row(
              children: [
                const Icon(Icons.circle, color: Color(0xFF71D7FF), size: 18),
                const SizedBox(width: 8),
                const Text(
                  'POKÉDEX SYSTEM',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.6,
                  ),
                ),
                const Spacer(),
                ...List.generate(
                  3,
                  (index) => Container(
                    width: 7,
                    height: 7,
                    margin: const EdgeInsets.only(left: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFF75F27D),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF75F27D)
                              .withValues(alpha: 0.45),
                          blurRadius: 5,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 13),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'POKÉDEX',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2.2,
                    ),
                  ),
                ),

                // Emblema central del dispositivo.
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFF17191F),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: const Icon(
                    Icons.catching_pokemon,
                    color: Colors.white,
                    size: 25,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectivityHeader() {
    return StreamBuilder<bool>(
      stream: detailBusyChanges,
      initialData: false,
      builder: (context, detailBusySnapshot) {
        return _buildCatalogHeader(detailBusySnapshot.data ?? false);
      },
    );
  }

  Widget _buildCatalogHeader(bool detailBusy) {
    return StreamBuilder<ApiHealthResult>(
      stream: healthService.changes,
      initialData: healthService.current,
      builder: (context, healthSnapshot) {
        return StreamBuilder<bool>(
          stream: automaticSync.busyChanges,
          initialData: automaticSync.isBusy,
          builder: (context, busySnapshot) {
            return StreamBuilder<SyncMetadata?>(
              stream: paginationStream,
              builder: (context, paginationSnapshot) {
                return StreamBuilder<SyncMetadata?>(
                  stream: refreshStream,
                  builder: (context, refreshSnapshot) {
                    return ConnectivityIndicator(
                      health: healthSnapshot.data ?? healthService.current,
                      isSyncing: (busySnapshot.data ?? false) || detailBusy,
                      pagination: paginationSnapshot.data,
                      refresh: refreshSnapshot.data,
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}
