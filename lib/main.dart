import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app_shell.dart';
import 'core/database/app_database.dart';
import 'core/network/api_health_service.dart';
import 'core/network/graphql_client.dart';
import 'core/sync/automatic_sync_service.dart';
import 'core/sync/catalog_sync_service.dart';
import 'core/sync/retry_policy.dart';
import 'core/sync/sync_coordinator.dart';
import 'core/sync/sync_metadata.dart';
import 'core/sync/sync_metadata_local_data_source.dart';
import 'features/pokemon/data/local/pokemon_local_data_source.dart';
import 'features/pokemon/data/remote/pokemon_remote_data_source.dart';
import 'features/pokemon/data/repositories/pokemon_local_repository.dart';
import 'features/pokemon/presentation/pages/catalog_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const PokedexApp());
}

class PokedexApp extends StatefulWidget {
  const PokedexApp({super.key});

  @override
  State<PokedexApp> createState() => _PokedexAppState();
}

class _PokedexAppState extends State<PokedexApp> with WidgetsBindingObserver {
  late final AppDatabase database;
  late final GraphqlClient graphqlClient;

  late final PokemonLocalRepository pokemonRepository;

  late final CatalogSyncService syncService;
  late final AutomaticSyncService automaticSync;

  late final Stream<SyncMetadata?> paginationStream;
  late final Stream<SyncMetadata?> refreshStream;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    database = AppDatabase();

    final local = PokemonLocalDataSource(database);

    graphqlClient = GraphqlClient();

    final remote = PokemonRemoteDataSource(graphqlClient);
    final metadata = SyncMetadataLocalDataSource(database);

    final connectivity = Connectivity();

    final apiHealthService = ApiHealthService(
      client: graphqlClient,
      checkConnectivity: connectivity.checkConnectivity,
    );

    final coordinator = SyncCoordinator(
      checkHealth: apiHealthService.check,
      retryPolicy: RetryPolicy(),
      onRetry: (nextAttempt, delay, failure) {
        debugPrint(
          '[SYNC] Reintento $nextAttempt '
          'en ${delay.inMilliseconds} ms. '
          'Fallo: ${failure.runtimeType}',
        );
      },
    );

    pokemonRepository = PokemonLocalRepository(local);

    syncService = CatalogSyncService(
      db: database,
      remote: remote,
      local: local,
      metadata: metadata,
      coordinator: coordinator,
    );

    paginationStream = metadata.watchMetadata(CatalogSyncService.resourceKey);

    refreshStream = metadata.watchMetadata(
      CatalogSyncService.refreshResourceKey,
    );

    automaticSync = AutomaticSyncService(
      readPagination: () {
        return metadata.watchMetadata(CatalogSyncService.resourceKey).first;
      },
      refreshStoredCatalog: syncService.refreshStoredCatalog,
      syncNextPage: syncService.syncNextPage,
      networkChanges: connectivity.onConnectivityChanged
          .where((results) => results.isNotEmpty)
          .map(
            (results) =>
                results.any((result) => result != ConnectivityResult.none),
          ),
      onError: (error, stackTrace) {
        debugPrint('[SYNC] $error');
      },
    );

    // La interfaz no espera a que termine la sincronización.
    unawaited(automaticSync.start());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        unawaited(automaticSync.resume());

      case AppLifecycleState.inactive:
        break;

      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        automaticSync.pause();
    }
  }

  Future<void> _closeResources() async {
    await automaticSync.dispose();

    graphqlClient.dispose();

    await database.close();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    unawaited(_closeResources());

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pokédex Flutter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.red),
        useMaterial3: true,
      ),
      builder: (context, child) {
        return AppShell(child: child ?? const SizedBox.shrink());
      },
      home: CatalogPage(
        repository: pokemonRepository,
        automaticSync: automaticSync,
        paginationStream: paginationStream,
        refreshStream: refreshStream,
      ),
    );
  }
}
