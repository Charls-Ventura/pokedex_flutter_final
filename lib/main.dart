import 'package:material_ui/material_ui.dart';

import 'core/database/app_database.dart';
import 'core/network/api_health_service.dart';
import 'core/network/graphql_client.dart';
import 'core/sync/catalog_sync_service.dart';
import 'core/sync/retry_policy.dart';
import 'core/sync/sync_coordinator.dart';
import 'core/sync/sync_metadata_local_data_source.dart';
import 'features/pokemon/data/local/pokemon_local_data_source.dart';
import 'features/pokemon/data/remote/pokemon_remote_data_source.dart';
import 'features/pokemon/data/repositories/pokemon_local_repository.dart';
import 'features/pokemon/presentation/pages/catalog_page.dart';
import 'app/app_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PokedexApp());
}

class PokedexApp extends StatefulWidget {
  const PokedexApp({super.key});

  @override
  State<PokedexApp> createState() => _PokedexAppState();
}

class _PokedexAppState extends State<PokedexApp> {
  late final AppDatabase database;
  late final GraphqlClient graphqlClient;
  late final PokemonLocalRepository pokemonRepository;
  late final CatalogSyncService syncService;

  @override
  void initState() {
    super.initState();

    // Base de datos local.
    database = AppDatabase();

    // Fuentes de datos.
    final local = PokemonLocalDataSource(database);

    graphqlClient = GraphqlClient();

    final remote = PokemonRemoteDataSource(graphqlClient);
    final metadata = SyncMetadataLocalDataSource(database);

    // Monitor de disponibilidad efectiva de PokeAPI.
    final apiHealthService = ApiHealthService(client: graphqlClient);

    // Política de reintentos controlados.
    final retryPolicy = RetryPolicy();

    // Coordinación de disponibilidad y reintentos.
    final coordinator = SyncCoordinator(
      checkHealth: apiHealthService.check,
      retryPolicy: retryPolicy,
      onRetry: (nextAttempt, delay, failure) {
        debugPrint(
          '[SYNC] Reintento $nextAttempt '
          'en ${delay.inMilliseconds} ms. '
          'Fallo: ${failure.runtimeType}',
        );
      },
    );

    // Repositorio de lectura local.
    pokemonRepository = PokemonLocalRepository(local);

    // Servicio de sincronización del catálogo.
    syncService = CatalogSyncService(
      db: database,
      remote: remote,
      local: local,
      metadata: metadata,
      coordinator: coordinator,
    );
  }

  @override
  void dispose() {
    graphqlClient.dispose();
    database.close();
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
        syncService: syncService,
      ),
    );
  }
}
