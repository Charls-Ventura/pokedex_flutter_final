import 'package:material_ui/material_ui.dart';

import 'package:pokedex_flutter/core/network/api_health_service.dart';
import 'package:pokedex_flutter/core/sync/automatic_sync_service.dart';
import 'package:pokedex_flutter/core/sync/sync_metadata.dart';
import 'package:pokedex_flutter/features/connectivity/presentation/widgets/connectivity_indicator.dart';

class AppShell extends StatelessWidget {
  final Widget child;

  final ApiHealthService healthService;
  final AutomaticSyncService automaticSync;

  final Stream<SyncMetadata?> paginationStream;
  final Stream<SyncMetadata?> refreshStream;

  const AppShell({
    super.key,
    required this.child,
    required this.healthService,
    required this.automaticSync,
    required this.paginationStream,
    required this.refreshStream,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pokédex'), centerTitle: false),

      body: Column(
        children: [
          _buildConnectivityHeader(),

          Expanded(child: child),
        ],
      ),
    );
  }

  Widget _buildConnectivityHeader() {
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
                      isSyncing: busySnapshot.data ?? false,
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
