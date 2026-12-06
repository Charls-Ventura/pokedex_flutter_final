import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app_shell.dart';
import 'app/pokedex_home_page.dart';

import 'core/database/app_database.dart';
import 'core/network/api_health_service.dart';
import 'core/network/graphql_client.dart';
import 'core/sync/automatic_sync_service.dart';
import 'core/sync/catalog_sync_service.dart';
import 'core/sync/retry_policy.dart';
import 'core/sync/sync_coordinator.dart';
import 'core/sync/sync_metadata.dart';
import 'core/sync/sync_metadata_local_data_source.dart';

import 'features/favorites/data/local/favorite_local_data_source.dart';
import 'features/favorites/data/repositories/favorite_local_repository.dart';

import 'features/pokemon/data/local/pokemon_local_data_source.dart';
import 'features/pokemon/data/local/pokemon_detail_local_data_source.dart';
import 'features/pokemon/data/local/pokemon_detail_reader.dart';
import 'features/pokemon/data/remote/pokemon_detail_snapshot_remote_data_source.dart';
import 'features/pokemon/data/remote/pokemon_remote_data_source.dart';
import 'features/pokemon/data/repositories/pokemon_detail_repository_impl.dart';
import 'features/pokemon/data/repositories/pokemon_local_repository.dart';
import 'features/trivia/data/repositories/trivia_history_repository.dart';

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
  late final FavoriteLocalRepository favoriteRepository;
  late final PokemonDetailRepositoryImpl pokemonDetailRepository;
  late final TriviaHistoryRepository triviaHistoryRepository;

  final detailBusyChanges = StreamController<bool>.broadcast();

  late final ApiHealthService apiHealthService;
  late final CatalogSyncService syncService;
  late final AutomaticSyncService automaticSync;

  late final Stream<SyncMetadata?> paginationStream;
  late final Stream<SyncMetadata?> refreshStream;

  late final Stream<SyncMetadata?> headerPaginationStream;
  late final Stream<SyncMetadata?> headerRefreshStream;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    database = AppDatabase();
    triviaHistoryRepository = TriviaHistoryRepository(database);

    favoriteRepository = FavoriteLocalRepository(
      FavoriteLocalDataSource(database),
    );

    final local = PokemonLocalDataSource(database);

    graphqlClient = GraphqlClient();

    final remote = PokemonRemoteDataSource(graphqlClient);
    final metadata = SyncMetadataLocalDataSource(database);

    final connectivity = Connectivity();

    final networkChanges = connectivity.onConnectivityChanged
        .where((results) => results.isNotEmpty)
        .map(
          (results) =>
              results.any((result) => result != ConnectivityResult.none),
        );

    apiHealthService = ApiHealthService(
      client: graphqlClient,
      checkConnectivity: connectivity.checkConnectivity,
    );

    final coordinator = SyncCoordinator(
      checkHealth: apiHealthService.check,
      retryPolicy: RetryPolicy(),
      onRemoteFailure: apiHealthService.reportRemoteFailure,
      onRetry: (nextAttempt, delay, failure) {
        debugPrint(
          '[SYNC] Reintento $nextAttempt '
          'en ${delay.inMilliseconds} ms. '
          'Fallo: ${failure.runtimeType}',
        );
      },
    );

    pokemonRepository = PokemonLocalRepository(local);

    final detailRemote = PokemonDetailSnapshotRemoteDataSource(graphqlClient);

    pokemonDetailRepository = PokemonDetailRepositoryImpl(
      reader: PokemonDetailReader(database),
      local: PokemonDetailLocalDataSource(database),
      fetchSnapshot: detailRemote.fetchSnapshot,
      coordinator: coordinator,
      onBusyChanged: (isBusy) {
        detailBusyChanges.add(isBusy);
      },
    );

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

    headerPaginationStream = metadata.watchMetadata(
      CatalogSyncService.resourceKey,
    );

    headerRefreshStream = metadata.watchMetadata(
      CatalogSyncService.refreshResourceKey,
    );

    automaticSync = AutomaticSyncService(
      readPagination: () {
        return metadata.watchMetadata(CatalogSyncService.resourceKey).first;
      },
      refreshStoredCatalog: syncService.refreshStoredCatalog,
      syncNextPage: syncService.syncNextPage,
      networkChanges: networkChanges,
      onError: (error, stackTrace) {
        debugPrint('[SYNC] $error');
      },
    );

    unawaited(automaticSync.start());

    apiHealthService.startMonitoring(
      networkChanges: networkChanges,
      isSyncBusy: () => automaticSync.isBusy || pokemonDetailRepository.isBusy,
      onRecovered: () {
        unawaited(automaticSync.requestSync(followUpIfBusy: true));
      },
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        unawaited(automaticSync.resume());
        apiHealthService.resumeMonitoring();

      case AppLifecycleState.inactive:
        break;

      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        automaticSync.pause();
        apiHealthService.pauseMonitoring();
    }
  }

  Future<void> _closeResources() async {
    apiHealthService.pauseMonitoring();

    await automaticSync.dispose();

    await pokemonDetailRepository.waitForIdle();

    await detailBusyChanges.close();

    await apiHealthService.dispose();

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
        return AppShell(
          healthService: apiHealthService,
          automaticSync: automaticSync,
          paginationStream: headerPaginationStream,
          refreshStream: headerRefreshStream,
          detailBusyChanges: detailBusyChanges.stream,
          child: child ?? const SizedBox.shrink(),
        );
      },

      home: PokedexHomePage(
        pokemonRepository: pokemonRepository,
        searchRepository: pokemonRepository,
        filterRepository: pokemonRepository,
        detailRepository: pokemonDetailRepository,
        favoriteRepository: favoriteRepository,
        triviaHistoryRepository: triviaHistoryRepository,
        automaticSync: automaticSync,
        paginationStream: paginationStream,
        refreshStream: refreshStream,
      ),
    );
  }
}
