import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pokedex_flutter/core/sync/automatic_sync_service.dart';
import 'package:pokedex_flutter/core/sync/sync_metadata.dart';
import 'package:pokedex_flutter/features/pokemon/domain/repositories/pokemon_repository.dart';
import 'package:pokedex_flutter/features/pokemon/presentation/pages/catalog_page.dart';

import 'package:pokedex_flutter/core/errors/failures.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex_flutter/features/pokemon/domain/repositories/pokemon_detail_repository.dart';
import 'package:pokedex_flutter/features/pokemon/presentation/controllers/pokemon_detail_controller.dart';
import 'package:pokedex_flutter/features/pokemon/presentation/pages/pokemon_detail_page.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class _FakeRepository implements PokemonDetailRepository {
  final changes = StreamController<PokemonDetail?>.broadcast(sync: true);

  Completer<void> pending = Completer<void>();

  int reads = 0;
  int refreshes = 0;

  @override
  Stream<PokemonDetail?> watchById(int pokemonId) {
    expect(pokemonId, 25);

    reads++;

    return changes.stream;
  }

  @override
  Future<void> refreshById(int pokemonId) {
    expect(pokemonId, 25);

    refreshes++;

    return pending.future;
  }
}

PokemonDetail _detail({List<PokemonMove> moves = const []}) {
  final date = DateTime.utc(2026, 12, 4);

  return PokemonDetail(
    pokemon: Pokemon(
      id: 25,
      nationalDexNumber: 25,
      name: 'pikachu',
      types: const [PokemonType(id: 13, name: 'electric', slot: 1)],
      updatedAt: date,
    ),
    height: 4,
    weight: 60,
    stats: const PokemonStats(
      hp: 35,
      attack: 55,
      defense: 40,
      specialAttack: 50,
      specialDefense: 50,
      speed: 90,
    ),
    species: PokemonSpeciesInfo(
      id: 25,
      name: 'pikachu',
      isLegendary: false,
      isMythical: false,
      isBaby: false,
      updatedAt: date,
      eggGroups: const [],
    ),
    updatedAt: date,
    abilities: const [],
    evolutions: const [],
    variants: const [],
    moves: moves,
    matchups: const [],
  );
}

class _FakeCatalogRepository implements PokemonRepository {
  final Pokemon pokemon;

  _FakeCatalogRepository(this.pokemon);

  @override
  Stream<List<Pokemon>> watchCatalog({
    required int limit,
    required int offset,
  }) {
    return Stream.value([pokemon]);
  }

  @override
  Stream<Pokemon?> watchById(int id) {
    return Stream.value(id == pokemon.id ? pokemon : null);
  }
}

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  group('Controlador Offline First del detalle', () {
    late _FakeRepository repository;
    late PokemonDetailController controller;

    setUp(() {
      repository = _FakeRepository();

      controller = PokemonDetailController(
        repository: repository,
        pokemonId: 25,
      );
    });

    tearDown(() async {
      controller.dispose();

      await repository.changes.close();
    });

    test('Espera datos locales y presenta el estado vacio', () async {
      controller.start();
      controller.start();

      expect(controller.phase, PokemonDetailPhase.loading);
      expect(repository.reads, 1);
      expect(repository.refreshes, 1);

      repository.changes.add(null);

      expect(controller.phase, PokemonDetailPhase.loading);

      final operation = controller.refresh();

      repository.pending.complete();

      await operation;

      expect(controller.phase, PokemonDetailPhase.empty);
    });

    test('Conserva detalle local cuando falla la red', () async {
      controller.start();

      repository.changes.add(_detail());

      expect(controller.phase, PokemonDetailPhase.ready);
      expect(controller.detail?.stats.total, 320);
      expect(controller.isRefreshing, isTrue);

      final operation = controller.refresh();

      repository.pending.completeError(const NetworkFailure());

      await operation;

      expect(controller.phase, PokemonDetailPhase.ready);
      expect(controller.hasRemoteError, isTrue);
      expect(controller.isRefreshing, isFalse);
      expect(controller.detail?.pokemon.name, 'pikachu');
    });

    test('Deduplica actualizaciones y permite reintentar', () async {
      controller.start();

      repository.changes.add(null);

      final first = controller.refresh();
      final second = controller.refresh();

      expect(identical(first, second), isTrue);
      expect(repository.refreshes, 1);

      repository.pending.completeError(const NetworkFailure());

      await first;

      expect(controller.phase, PokemonDetailPhase.error);

      repository.pending = Completer<void>();

      final retry = controller.refresh();

      expect(repository.refreshes, 2);
      expect(controller.hasRemoteError, isFalse);

      repository.changes.add(_detail());
      repository.pending.complete();

      await retry;

      expect(controller.phase, PokemonDetailPhase.ready);
      expect(controller.detail?.id, 25);
    });

    test('Distingue errores locales de errores remotos', () async {
      controller.start();

      repository.changes.addError(StateError('Error local simulado'));

      expect(controller.hasLocalError, isTrue);
      expect(controller.hasRemoteError, isFalse);
      expect(controller.phase, PokemonDetailPhase.error);

      repository.changes.add(_detail());

      final operation = controller.refresh();

      repository.pending.complete();

      await operation;

      expect(controller.hasLocalError, isFalse);
      expect(controller.phase, PokemonDetailPhase.ready);
    });
  });

  test('Cerrar el controlador durante una actualizacion es seguro', () async {
    final repository = _FakeRepository();

    final controller = PokemonDetailController(
      repository: repository,
      pokemonId: 25,
    );

    var notifications = 0;

    controller.addListener(() {
      notifications++;
    });

    controller.start();

    final operation = controller.refresh();
    final before = notifications;

    controller.dispose();

    repository.pending.completeError(const NetworkFailure());

    await operation;

    expect(notifications, before);

    await repository.changes.close();
  });

  testWidgets('La pantalla conserva el detalle visible ante un fallo remoto', (
    tester,
  ) async {
    final repository = _FakeRepository();

    addTearDown(repository.changes.close);

    await tester.pumpWidget(
      MaterialApp(
        home: PokemonDetailPage(
          pokemonId: 25,
          pokemonName: 'pikachu',
          repository: repository,
        ),
      ),
    );

    expect(find.text('Cargando detalle Pokemon...'), findsOneWidget);

    repository.changes.add(_detail());

    await tester.pump();

    expect(find.text('#0025'), findsOneWidget);
    expect(find.text('El\u00e9ctrico'), findsOneWidget);

    expect(find.text('Actualizando detalle...'), findsOneWidget);

    repository.pending.completeError(const NetworkFailure());

    await tester.pump();

    expect(find.text('#0025'), findsOneWidget);

    expect(
      find.text(
        'No se pudo actualizar. '
        'Se muestran los datos guardados.',
      ),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('La pantalla permite recuperar un detalle sin cache', (
    tester,
  ) async {
    final repository = _FakeRepository();

    addTearDown(repository.changes.close);

    await tester.pumpWidget(
      MaterialApp(
        home: PokemonDetailPage(
          pokemonId: 25,
          pokemonName: 'pikachu',
          repository: repository,
        ),
      ),
    );

    repository.changes.add(null);

    repository.pending.completeError(const NetworkFailure());

    await tester.pumpAndSettle();

    expect(find.text('No se pudo cargar el detalle'), findsOneWidget);

    repository.pending = Completer<void>();

    await tester.tap(find.text('Reintentar'));

    await tester.pump();

    expect(repository.refreshes, 2);

    repository.changes.add(_detail());
    repository.pending.complete();

    await tester.pumpAndSettle();

    expect(find.text('#0025'), findsOneWidget);
    expect(find.text('El\u00e9ctrico'), findsOneWidget);

    expect(find.text('No se pudo cargar el detalle'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Navega desde el catalogo al detalle y regresa', (tester) async {
    final repository = _FakeRepository();

    final catalogRepository = _FakeCatalogRepository(_detail().pokemon);

    final automaticSync = AutomaticSyncService(
      readPagination: () async => null,
      refreshStoredCatalog: () {
        throw StateError('No debe sincronizar el catalogo.');
      },
      syncNextPage: () {
        throw StateError('No debe descargar otra pagina.');
      },
      networkChanges: const Stream<bool>.empty(),
    );

    addTearDown(repository.changes.close);
    addTearDown(automaticSync.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: CatalogPage(
          repository: catalogRepository,
          detailRepository: repository,
          automaticSync: automaticSync,
          paginationStream: Stream<SyncMetadata?>.value(null),
          refreshStream: Stream<SyncMetadata?>.value(null),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byType(CatalogPage), findsOneWidget);
    expect(find.text('PIKACHU'), findsOneWidget);
    expect(repository.refreshes, 0);

    // Abrimos el detalle desde la tarjeta.
    await tester.tap(find.text('PIKACHU'));

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(PokemonDetailPage), findsOneWidget);

    expect(repository.reads, 1);
    expect(repository.refreshes, 1);

    // Simulamos los datos locales y completamos
    // la actualización del repositorio.
    repository.changes.add(_detail());
    repository.pending.complete();

    await tester.pumpAndSettle();

    expect(find.text('#0025'), findsOneWidget);

    final localData = find.text('Datos almacenados localmente');

    final detailScrollable = find
        .descendant(
          of: find.byType(PokemonDetailPage),
          matching: find.byType(Scrollable),
        )
        .first;

    // Bajamos hasta la información de almacenamiento.
    await tester.scrollUntilVisible(
      localData,
      200,
      scrollable: detailScrollable,
    );

    // Evitamos pumpAndSettle aquí porque una animación
    // persistente puede mantener fotogramas pendientes.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Comprobamos que aparecen los datos locales
    // y que no se duplicaron las consultas.
    expect(localData, findsOneWidget);
    expect(repository.reads, 1);
    expect(repository.refreshes, 1);

    // Regresamos realmente al catálogo.
    await tester.pageBack();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(PokemonDetailPage), findsNothing);
    expect(find.byType(CatalogPage), findsOneWidget);
    expect(find.text('PIKACHU'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Abre ataques desde el detalle offline', (tester) async {
    final repository = _FakeRepository();

    addTearDown(repository.changes.close);

    await tester.pumpWidget(
      MaterialApp(
        home: PokemonDetailPage(
          pokemonId: 25,
          pokemonName: 'pikachu',
          repository: repository,
        ),
      ),
    );

    repository.changes.add(
      _detail(
        moves: const [
          PokemonMove(
            id: 84,
            name: 'thunder-shock',
            versionGroup: PokemonVersionGroup(
              id: 25,
              name: 'scarlet-violet',
              sortOrder: 25,
            ),
            learnMethodId: 1,
            learnMethod: 'level-up',
            levelLearned: 1,
            power: 40,
            accuracy: 100,
            pp: 30,
          ),
        ],
      ),
    );

    repository.pending.completeError(const NetworkFailure());

    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('open-pokemon-moves')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('open-pokemon-moves')));

    await tester.pumpAndSettle();

    expect(find.text('Ataques de Pikachu'), findsOneWidget);
    expect(find.text('Thunder Shock'), findsOneWidget);
    expect(find.text('Poder: 40'), findsOneWidget);

    expect(repository.refreshes, 1);
    expect(repository.reads, 1);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.byType(PokemonDetailPage), findsOneWidget);

    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
