import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' hide isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:pokedex_flutter/core/database/app_database.dart';
import 'package:pokedex_flutter/core/errors/failures.dart';
import 'package:pokedex_flutter/core/network/graphql_client.dart';
import 'package:pokedex_flutter/core/sync/catalog_sync_service.dart';
import 'package:pokedex_flutter/core/sync/sync_metadata.dart';
import 'package:pokedex_flutter/core/sync/sync_metadata_local_data_source.dart';
import 'package:pokedex_flutter/features/favorites/data/local/favorite_local_data_source.dart';
import 'package:pokedex_flutter/features/pokemon/data/local/pokemon_local_data_source.dart';
import 'package:pokedex_flutter/features/pokemon/data/remote/pokemon_remote_data_source.dart';

class _Fixture {
  final db = AppDatabase.forTesting(NativeDatabase.memory());

  late final GraphqlClient client;
  late final PokemonLocalDataSource local;
  late final FavoriteLocalDataSource favorites;
  late final SyncMetadataLocalDataSource metadata;
  late final CatalogSyncService service;

  int pageRequests = 0;
  int refreshRequests = 0;

  String prefix = 'pokemon';

  final omittedIds = <int>{};
  final requestedBatches = <List<int>>[];

  Future<void> Function(List<int>)? beforeRefresh;
  Future<void> Function()? beforePage;

  _Fixture() {
    client = GraphqlClient(client: MockClient(_handleRequest));

    local = PokemonLocalDataSource(db);
    favorites = FavoriteLocalDataSource(db);
    metadata = SyncMetadataLocalDataSource(db);

    service = CatalogSyncService(
      db: db,
      remote: PokemonRemoteDataSource(client),
      local: local,
      metadata: metadata,
    );
  }

  Future<http.Response> _handleRequest(http.Request request) async {
    final body = jsonDecode(request.body);
    final variables = body['variables'];

    List<int> ids;

    if (variables.containsKey('ids')) {
      refreshRequests++;

      ids = (variables['ids'] as List).cast<int>();

      requestedBatches.add(List<int>.from(ids));

      final callback = beforeRefresh;

      if (callback != null) {
        await callback(ids);
      }

      ids = ids.where((id) => !omittedIds.contains(id)).toList();
    } else {
      pageRequests++;

      final callback = beforePage;

      if (callback != null) {
        await callback();
      }

      final offset = variables['offset'] as int;
      final limit = variables['limit'] as int;

      ids = List.generate(
        21,
        (index) => index + 1,
      ).skip(offset).take(limit).toList();
    }

    return http.Response(
      jsonEncode({
        'data': {
          'pokemon': ids.map((id) {
            return {
              'id': id,
              'name': '$prefix$id',
              'pokemonspecy': {'id': id},
              'pokemontypes': [
                {
                  'slot': 1,
                  'type': {'id': 12, 'name': 'grass'},
                },
              ],
            };
          }).toList(),
        },
      }),
      200,
      headers: {'content-type': 'application/json'},
    );
  }

  Future<void> seedCatalog() async {
    expect(await service.syncNextPage(), 20);

    expect(await service.syncNextPage(), 1);
  }

  Future<void> dispose() async {
    client.dispose();

    await db.close();
  }
}

void main() {
  group('Actualizacion y restauracion del catalogo', () {
    late _Fixture fixture;

    setUp(() {
      fixture = _Fixture();
    });

    tearDown(() async {
      await fixture.dispose();
    });

    test('No consulta GraphQL si el catalogo esta vacio', () async {
      final result = await fixture.service.refreshStoredCatalog();

      expect(result, 0);
      expect(fixture.refreshRequests, 0);
      expect(fixture.pageRequests, 0);
    });

    test(
      'Restaura datos alterados y conserva favoritos y paginacion',
      () async {
        await fixture.seedCatalog();

        await fixture.favorites.addFavorite(1);

        final originalFavorite =
            (await fixture.favorites.watchFavorites().first).single;

        final originalProgress = await fixture.metadata
            .watchMetadata(CatalogSyncService.resourceKey)
            .first;

        // Simula una alteracion mediante un inspector SQLite.
        await (fixture.db.update(
          fixture.db.pokemons,
        )..where((row) => row.id.equals(1))).write(
          const PokemonsCompanion(
            name: Value('PokemonAlterado'),
            nationalDexNumber: Value(999),
          ),
        );

        await (fixture.db.update(fixture.db.pokemonTypes)
              ..where((row) => row.id.equals(12)))
            .write(const PokemonTypesCompanion(name: Value('tipo-alterado')));

        final altered = await fixture.local.watchPokemonEntityById(1).first;

        expect(altered?.name, 'PokemonAlterado');

        final refreshed = await fixture.service.refreshStoredCatalog();

        expect(refreshed, 21);
        expect(fixture.refreshRequests, 2);

        final restored = await fixture.local.watchPokemonEntityById(1).first;

        expect(restored?.name, 'pokemon1');
        expect(restored?.nationalDexNumber, 1);
        expect(restored?.types.single.name, 'grass');
        expect(restored?.updatedAt, isNotNull);

        final favorites = await fixture.favorites.watchFavorites().first;

        expect(favorites.length, 1);
        expect(favorites.single.pokemonId, 1);

        expect(favorites.single.createdAt, originalFavorite.createdAt);

        final progress = await fixture.metadata
            .watchMetadata(CatalogSyncService.resourceKey)
            .first;

        expect(progress?.paginationMarker, '21');
        expect(progress?.status, SyncStatus.exhausted);

        expect(progress?.lastSuccessAt, originalProgress?.lastSuccessAt);

        final refreshProgress = await fixture.metadata
            .watchMetadata(CatalogSyncService.refreshResourceKey)
            .first;

        expect(refreshProgress?.status, SyncStatus.completed);

        expect(refreshProgress?.lastSuccessAt, isNotNull);

        expect(await fixture.service.syncNextPage(), 0);

        expect(fixture.pageRequests, 2);
      },
    );

    test('Tres actualizaciones no generan registros duplicados', () async {
      await fixture.seedCatalog();

      await fixture.favorites.addFavorite(1);

      for (var attempt = 0; attempt < 3; attempt++) {
        expect(await fixture.service.refreshStoredCatalog(), 21);
      }

      final pokemons = await fixture.db.select(fixture.db.pokemons).get();

      final types = await fixture.db.select(fixture.db.pokemonTypes).get();

      final links = await fixture.db.select(fixture.db.pokemonTypeLinks).get();

      final favorites = await fixture.favorites.watchFavorites().first;

      expect(pokemons.length, 21);
      expect(types.length, 1);
      expect(links.length, 21);
      expect(favorites.length, 1);
      expect(fixture.refreshRequests, 6);

      expect(pokemons.map((pokemon) => pokemon.id).toSet().length, 21);
    });

    test('Una actualizacion incompleta no sobrescribe datos validos', () async {
      await fixture.seedCatalog();

      await fixture.favorites.addFavorite(1);

      expect(await fixture.service.refreshStoredCatalog(), 21);

      final previous = await fixture.metadata
          .watchMetadata(CatalogSyncService.refreshResourceKey)
          .first;

      fixture.prefix = 'modificado';

      // El primer lote es correcto, pero el segundo
      // no contiene el Pokemon solicitado.
      fixture.omittedIds.add(21);

      await expectLater(
        fixture.service.refreshStoredCatalog(),
        throwsA(isA<InvalidResponseFailure>()),
      );

      final pokemons = await fixture.local
          .watchCatalogEntities(limit: 100)
          .first;

      expect(pokemons.length, 21);

      expect(
        pokemons.every((pokemon) => pokemon.name == 'pokemon${pokemon.id}'),
        isTrue,
      );

      final favorites = await fixture.favorites.watchFavorites().first;

      expect(favorites.length, 1);

      final refreshProgress = await fixture.metadata
          .watchMetadata(CatalogSyncService.refreshResourceKey)
          .first;

      expect(refreshProgress?.status, SyncStatus.failed);

      expect(refreshProgress?.lastSuccessAt, previous?.lastSuccessAt);

      final pagination = await fixture.metadata
          .watchMetadata(CatalogSyncService.resourceKey)
          .first;

      expect(pagination?.status, SyncStatus.exhausted);

      expect(pagination?.paginationMarker, '21');
    });

    test(
      'Comparte actualizaciones concurrentes y serializa paginacion',
      () async {
        expect(await fixture.service.syncNextPage(), 20);

        final entered = Completer<void>();
        final release = Completer<void>();

        fixture.beforeRefresh = (_) async {
          entered.complete();

          await release.future;
        };

        final first = fixture.service.refreshStoredCatalog();

        final second = fixture.service.refreshStoredCatalog();

        expect(identical(first, second), isTrue);

        await entered.future;

        final nextPage = fixture.service.syncNextPage();

        try {
          expect(fixture.pageRequests, 1);
          expect(fixture.refreshRequests, 1);
        } finally {
          release.complete();
        }

        expect(await first, 20);
        expect(await second, 20);
        expect(await nextPage, 1);

        expect(fixture.pageRequests, 2);
        expect(fixture.refreshRequests, 1);

        final pokemons = await fixture.local
            .watchCatalogEntities(limit: 100)
            .first;

        expect(pokemons.length, 21);
      },
    );

    test('Espera una descarga pendiente antes de actualizar', () async {
      final entered = Completer<void>();
      final release = Completer<void>();

      fixture.beforePage = () async {
        entered.complete();

        await release.future;
      };

      final page = fixture.service.syncNextPage();

      await entered.future;

      final refresh = fixture.service.refreshStoredCatalog();

      try {
        expect(fixture.refreshRequests, 0);
      } finally {
        release.complete();
      }

      expect(await page, 20);
      expect(await refresh, 20);

      expect(fixture.pageRequests, 1);
      expect(fixture.refreshRequests, 1);

      expect(
        fixture.requestedBatches.single,
        List.generate(20, (index) => index + 1),
      );
    });
  });
}
