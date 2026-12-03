import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:pokedex_flutter/core/database/app_database.dart';
import 'package:pokedex_flutter/core/errors/failures.dart';
import 'package:pokedex_flutter/core/network/api_health_service.dart';
import 'package:pokedex_flutter/core/network/graphql_client.dart';
import 'package:pokedex_flutter/core/sync/catalog_sync_service.dart';
import 'package:pokedex_flutter/core/sync/retry_policy.dart';
import 'package:pokedex_flutter/core/sync/sync_coordinator.dart';
import 'package:pokedex_flutter/core/sync/sync_metadata.dart';
import 'package:pokedex_flutter/core/sync/sync_metadata_local_data_source.dart';
import 'package:pokedex_flutter/features/pokemon/data/local/pokemon_local_data_source.dart';
import 'package:pokedex_flutter/features/pokemon/data/remote/pokemon_remote_data_source.dart';

const _online = ApiHealthResult(ApiHealthStatus.online);
const _offline = ApiHealthResult(ApiHealthStatus.offline);
const _unknown = ApiHealthResult(ApiHealthStatus.unknown);

SyncCoordinator _createCoordinator(
  Future<ApiHealthResult> Function() checkHealth,
  List<Duration> delays,
) {
  return SyncCoordinator(
    checkHealth: checkHealth,
    retryPolicy: RetryPolicy(
      sleep: (duration) async {
        delays.add(duration);
      },
    ),
  );
}

void main() {
  group('Coordinador de sincronizacion', () {
    late List<Duration> delays;

    setUp(() {
      delays = [];
    });

    test('Ejecuta la operacion cuando la API esta disponible', () async {
      var operations = 0;

      final coordinator = _createCoordinator(() async => _online, delays);

      final result = await coordinator.run(() async {
        operations++;
        return 20;
      });

      expect(result, 20);
      expect(operations, 1);
      expect(delays, isEmpty);
    });

    test('No ejecuta operaciones remotas sin conectividad', () async {
      var operations = 0;

      final coordinator = _createCoordinator(() async => _offline, delays);

      await expectLater(
        coordinator.run(() async {
          operations++;
          return 20;
        }),
        throwsA(isA<NetworkFailure>()),
      );

      expect(operations, 0);
      expect(delays, isEmpty);
    });

    test('No ejecuta operaciones con conectividad desconocida', () async {
      var operations = 0;

      final coordinator = _createCoordinator(() async => _unknown, delays);

      await expectLater(
        coordinator.run(() async {
          operations++;
          return 20;
        }),
        throwsA(isA<UnexpectedFailure>()),
      );

      expect(operations, 0);
      expect(delays, isEmpty);
    });

    test('Reintenta cuando la API presenta un fallo temporal', () async {
      var checks = 0;
      var operations = 0;

      final coordinator = _createCoordinator(() async {
        checks++;

        if (checks < 3) {
          return const ApiHealthResult(
            ApiHealthStatus.serviceUnavailable,
            failure: ServerFailure(statusCode: 503),
          );
        }

        return _online;
      }, delays);

      final result = await coordinator.run(() async {
        operations++;
        return 20;
      });

      expect(result, 20);
      expect(checks, 3);
      expect(operations, 1);

      expect(delays, [const Duration(seconds: 1), const Duration(seconds: 2)]);
    });

    test('Reintenta una descarga remota que falla temporalmente', () async {
      var operations = 0;
      var checks = 0;

      final coordinator = _createCoordinator(() async {
        checks++;
        return _online;
      }, delays);

      final result = await coordinator.run(() async {
        operations++;

        if (operations == 1) {
          throw const TimeoutFailure();
        }

        return 20;
      });

      expect(result, 20);
      expect(operations, 2);
      expect(checks, 2);

      expect(delays, [const Duration(seconds: 1)]);
    });

    test('No reintenta errores permanentes de GraphQL', () async {
      var operations = 0;

      final coordinator = _createCoordinator(() async => _online, delays);

      await expectLater(
        coordinator.run(() async {
          operations++;

          throw const GraphqlFailure(isPartialResponse: true);
        }),
        throwsA(isA<GraphqlFailure>()),
      );

      expect(operations, 1);
      expect(delays, isEmpty);
    });

    test('Detiene los reintentos cuando se pierde la red', () async {
      var checks = 0;
      var operations = 0;

      final coordinator = _createCoordinator(() async {
        checks++;

        return checks == 1 ? _online : _offline;
      }, delays);

      await expectLater(
        coordinator.run(() async {
          operations++;

          throw const NetworkFailure();
        }),
        throwsA(isA<NetworkFailure>()),
      );

      expect(operations, 1);
      expect(checks, 2);

      expect(delays, [const Duration(seconds: 1)]);
    });

    test('Integra disponibilidad, reintentos y persistencia local', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());

      var healthRequests = 0;
      var catalogRequests = 0;

      final client = GraphqlClient(
        client: MockClient((request) async {
          final body = jsonDecode(request.body);

          if (body['query'] == ApiHealthService.healthQuery) {
            healthRequests++;

            return http.Response(
              jsonEncode({
                'data': {
                  'pokemon': [
                    {'id': 1},
                  ],
                },
              }),
              200,
            );
          }

          catalogRequests++;

          // La primera descarga falla temporalmente.
          if (catalogRequests == 1) {
            return http.Response('Servicio no disponible', 503);
          }

          // El reintento conserva la página original.
          expect(body['variables']['offset'], 0);
          expect(body['variables']['limit'], 20);

          return http.Response(
            jsonEncode({
              'data': {
                'pokemon': [
                  {
                    'id': 1,
                    'name': 'bulbasaur',
                    'pokemonspecy': {'id': 1},
                    'pokemontypes': [
                      {
                        'slot': 1,
                        'type': {'id': 12, 'name': 'grass'},
                      },
                    ],
                  },
                ],
              },
            }),
            200,
          );
        }),
      );

      addTearDown(() async {
        client.dispose();
        await db.close();
      });

      final healthService = ApiHealthService(
        client: client,
        checkConnectivity: () async {
          return [ConnectivityResult.wifi];
        },
      );

      final coordinator = _createCoordinator(healthService.check, delays);

      final local = PokemonLocalDataSource(db);
      final metadata = SyncMetadataLocalDataSource(db);

      final service = CatalogSyncService(
        db: db,
        remote: PokemonRemoteDataSource(client),
        local: local,
        metadata: metadata,
        coordinator: coordinator,
      );

      // Las solicitudes concurrentes comparten la sincronización.
      final first = service.syncNextPage();
      final second = service.syncNextPage();

      expect(identical(first, second), isTrue);

      final results = await Future.wait([first, second]);

      expect(results, [1, 1]);
      expect(healthRequests, 2);
      expect(catalogRequests, 2);

      expect(delays, [const Duration(seconds: 1)]);

      final stored = await local.watchCatalog().first;

      expect(stored.length, 1);
      expect(stored.first.name, 'bulbasaur');

      final progress = await metadata
          .watchMetadata(CatalogSyncService.resourceKey)
          .first;

      expect(progress?.paginationMarker, '1');
      expect(progress?.status, SyncStatus.exhausted);
      expect(progress?.lastSuccessAt, isNotNull);

      // El catálogo agotado no genera nuevas solicitudes.
      expect(await service.syncNextPage(), 0);
      expect(healthRequests, 2);
      expect(catalogRequests, 2);
    });
  });
}
