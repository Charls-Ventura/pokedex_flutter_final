import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:pokedex_flutter/core/database/app_database.dart';
import 'package:pokedex_flutter/core/errors/failures.dart';
import 'package:pokedex_flutter/core/network/api_health_service.dart';
import 'package:pokedex_flutter/core/network/graphql_client.dart';
import 'package:pokedex_flutter/core/sync/automatic_sync_service.dart';
import 'package:pokedex_flutter/core/sync/catalog_sync_service.dart';
import 'package:pokedex_flutter/core/sync/retry_policy.dart';
import 'package:pokedex_flutter/core/sync/sync_coordinator.dart';
import 'package:pokedex_flutter/core/sync/sync_metadata.dart';
import 'package:pokedex_flutter/core/sync/sync_metadata_local_data_source.dart';
import 'package:pokedex_flutter/features/favorites/data/local/favorite_local_data_source.dart';
import 'package:pokedex_flutter/features/pokemon/data/local/pokemon_local_data_source.dart';
import 'package:pokedex_flutter/features/pokemon/data/remote/pokemon_remote_data_source.dart';

class _IntegrationFixture {
  final AppDatabase db;

  final network = StreamController<bool>.broadcast(sync: true);

  final errors = <Object>[];
  final retryDelays = <Duration>[];

  late final GraphqlClient client;
  late final ApiHealthService health;
  late final CatalogSyncService catalog;
  late final AutomaticSyncService automatic;

  late final PokemonLocalDataSource local;
  late final FavoriteLocalDataSource favorites;
  late final SyncMetadataLocalDataSource metadata;

  bool hasNetwork;
  bool apiAvailable = true;

  int requests = 0;

  String pokemonName = 'bulbasaur';

  _IntegrationFixture(this.db, {this.hasNetwork = true}) {
    client = GraphqlClient(client: MockClient(_handleRequest));

    local = PokemonLocalDataSource(db);
    favorites = FavoriteLocalDataSource(db);
    metadata = SyncMetadataLocalDataSource(db);

    health = ApiHealthService(
      client: client,
      checkConnectivity: () async => [
        hasNetwork ? ConnectivityResult.wifi : ConnectivityResult.none,
      ],
    );

    final coordinator = SyncCoordinator(
      checkHealth: health.check,
      retryPolicy: RetryPolicy(
        maxAttempts: 2,
        sleep: (delay) async {
          retryDelays.add(delay);
        },
      ),
      onRemoteFailure: health.reportRemoteFailure,
    );

    catalog = CatalogSyncService(
      db: db,
      remote: PokemonRemoteDataSource(client),
      local: local,
      metadata: metadata,
      coordinator: coordinator,
    );

    automatic = AutomaticSyncService(
      readPagination: readPagination,
      refreshStoredCatalog: catalog.refreshStoredCatalog,
      syncNextPage: catalog.syncNextPage,
      networkChanges: network.stream,
      interval: const Duration(days: 1),
      networkDebounce: Duration.zero,
      onError: (error, stackTrace) {
        errors.add(error);
      },
    );
  }

  Future<http.Response> _handleRequest(http.Request request) async {
    requests++;

    if (!apiAvailable) {
      return http.Response('Service Unavailable', 503);
    }

    final body = jsonDecode(request.body);

    if (body['query'] == ApiHealthService.healthQuery) {
      return _response([
        {'id': 1},
      ]);
    }

    return _response([
      {
        'id': 1,
        'name': pokemonName,
        'pokemonspecy': {'id': 1},
        'pokemontypes': [
          {
            'slot': 1,
            'type': {'id': 12, 'name': 'grass'},
          },
          {
            'slot': 2,
            'type': {'id': 4, 'name': 'poison'},
          },
        ],
      },
    ]);
  }

  http.Response _response(List<Map<String, dynamic>> pokemons) {
    return http.Response(
      jsonEncode({
        'data': {'pokemon': pokemons},
      }),
      200,
      headers: {'content-type': 'application/json'},
    );
  }

  Future<SyncMetadata?> readPagination() {
    return metadata.watchMetadata(CatalogSyncService.resourceKey).first;
  }

  Future<SyncMetadata?> readRefresh() {
    return metadata.watchMetadata(CatalogSyncService.refreshResourceKey).first;
  }

  void setNetwork(bool value) {
    hasNetwork = value;

    network.add(value);
  }

  void startHealthMonitoring() {
    health.startMonitoring(
      networkChanges: network.stream,
      isSyncBusy: () => automatic.isBusy,
      interval: const Duration(days: 1),
      debounce: Duration.zero,
      onRecovered: () {
        unawaited(automatic.requestSync(followUpIfBusy: true));
      },
    );
  }

  Future<void> nextCompletedOperation() {
    return automatic.busyChanges
        .firstWhere((busy) => !busy)
        .then<void>((_) {})
        .timeout(const Duration(seconds: 5));
  }

  Future<void> dispose() async {
    health.pauseMonitoring();

    await automatic.dispose();

    await health.dispose();

    client.dispose();

    await db.close();

    await network.close();
  }
}

void main() {
  group('Integracion Offline-First', () {
    test('Una instalacion sin Internet se recupera al reconectar', () async {
      final fixture = _IntegrationFixture(
        AppDatabase.forTesting(NativeDatabase.memory()),
        hasNetwork: false,
      );

      addTearDown(fixture.dispose);

      await fixture.automatic.start();

      expect(fixture.health.current.status, ApiHealthStatus.offline);

      expect(fixture.requests, 0);
      expect(fixture.errors.single, isA<NetworkFailure>());

      final emptyCatalog = await fixture.local.watchCatalogEntities().first;

      expect(emptyCatalog, isEmpty);

      final failed = await fixture.readPagination();

      expect(failed?.status, SyncStatus.failed);
      expect(failed?.paginationMarker, '0');

      final recovered = fixture.nextCompletedOperation();

      fixture.setNetwork(true);

      await recovered;

      expect(fixture.health.current.status, ApiHealthStatus.online);

      final stored = await fixture.local.watchCatalogEntities().first;

      expect(stored.length, 1);
      expect(stored.single.name, 'bulbasaur');
      expect(stored.single.types.length, 2);

      final progress = await fixture.readPagination();

      expect(progress?.status, SyncStatus.exhausted);
      expect(progress?.paginationMarker, '1');
      expect(progress?.lastSuccessAt, isNotNull);
    });

    test('Conserva catalogo y favoritos tras reiniciar sin Internet', () async {
      final directory = await Directory.systemTemp.createTemp(
        'pokedex_offline_test_',
      );

      final file = File(
        '${directory.path}${Platform.pathSeparator}catalog.sqlite',
      );

      addTearDown(() async {
        await directory.delete(recursive: true);
      });

      final first = _IntegrationFixture(
        AppDatabase.forTesting(NativeDatabase(file)),
      );

      DateTime? originalSyncDate;
      late DateTime originalFavoriteDate;

      try {
        await first.automatic.start();

        await first.favorites.addFavorite(1);

        final saved = await first.favorites.watchFavorites().first;

        originalFavoriteDate = saved.single.createdAt;

        originalSyncDate = (await first.readPagination())?.lastSuccessAt;

        expect(originalSyncDate, isNotNull);

        final stored = await first.local.watchCatalogEntities().first;

        expect(stored.length, 1);
      } finally {
        await first.dispose();
      }

      // Nueva instancia sobre el mismo archivo SQLite.
      final reopened = _IntegrationFixture(
        AppDatabase.forTesting(NativeDatabase(file)),
        hasNetwork: false,
      );

      addTearDown(reopened.dispose);

      await reopened.automatic.start();

      expect(reopened.requests, 0);

      expect(reopened.health.current.status, ApiHealthStatus.offline);

      final stored = await reopened.local.watchCatalogEntities().first;

      expect(stored.length, 1);
      expect(stored.single.name, 'bulbasaur');
      expect(stored.single.types.length, 2);

      final saved = await reopened.favorites.watchFavorites().first;

      expect(saved.length, 1);
      expect(saved.single.pokemonId, 1);

      expect(saved.single.createdAt, originalFavoriteDate);

      final pagination = await reopened.readPagination();

      expect(pagination?.status, SyncStatus.exhausted);

      expect(pagination?.lastSuccessAt, originalSyncDate);

      final refresh = await reopened.readRefresh();

      expect(refresh?.status, SyncStatus.failed);
    });

    test(
      'Conserva SQLite ante una API caida y se recupera automaticamente',
      () async {
        final fixture = _IntegrationFixture(
          AppDatabase.forTesting(NativeDatabase.memory()),
        );

        addTearDown(fixture.dispose);

        await fixture.automatic.start();

        await fixture.favorites.addFavorite(1);

        final originalPagination = await fixture.readPagination();

        final originalFavorite =
            (await fixture.favorites.watchFavorites().first).single;

        // La red permanece activa, pero GraphQL devuelve HTTP 503.
        fixture.apiAvailable = false;

        await fixture.automatic.requestSync();

        expect(fixture.hasNetwork, isTrue);

        expect(
          fixture.health.current.status,
          ApiHealthStatus.serviceUnavailable,
        );

        expect(fixture.errors.single, isA<ServerFailure>());

        expect(fixture.retryDelays, [const Duration(seconds: 1)]);

        final failedRefresh = await fixture.readRefresh();

        expect(failedRefresh?.status, SyncStatus.failed);

        final cached = await fixture.local.watchCatalogEntities().first;

        expect(cached.length, 1);
        expect(cached.single.name, 'bulbasaur');

        // El servicio se recupera sin cambiar la conectividad.
        fixture.apiAvailable = true;
        fixture.pokemonName = 'bulbasaur-updated';

        final recovered = fixture.nextCompletedOperation();

        fixture.startHealthMonitoring();

        await recovered;

        expect(fixture.health.current.status, ApiHealthStatus.online);

        final refreshed = await fixture.local.watchCatalogEntities().first;

        expect(refreshed.length, 1);

        expect(refreshed.single.name, 'bulbasaur-updated');

        final refresh = await fixture.readRefresh();

        expect(refresh?.status, SyncStatus.completed);
        expect(refresh?.lastSuccessAt, isNotNull);

        final pagination = await fixture.readPagination();

        expect(
          pagination?.paginationMarker,
          originalPagination?.paginationMarker,
        );

        expect(pagination?.status, SyncStatus.exhausted);

        final favorites = await fixture.favorites.watchFavorites().first;

        expect(favorites.length, 1);
        expect(favorites.single.pokemonId, 1);

        expect(favorites.single.createdAt, originalFavorite.createdAt);
      },
    );
  });
}
