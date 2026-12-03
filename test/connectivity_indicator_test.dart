import 'dart:async';
import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pokedex_flutter/core/errors/failures.dart';
import 'package:pokedex_flutter/core/network/api_health_service.dart';
import 'package:pokedex_flutter/core/network/graphql_client.dart';
import 'package:pokedex_flutter/core/sync/retry_policy.dart';
import 'package:pokedex_flutter/core/sync/sync_coordinator.dart';
import 'package:pokedex_flutter/core/sync/sync_metadata.dart';
import 'package:pokedex_flutter/features/connectivity/presentation/widgets/connectivity_indicator.dart';

const _online = ApiHealthResult(ApiHealthStatus.online);

const _offline = ApiHealthResult(ApiHealthStatus.offline);

const _unavailable = ApiHealthResult(
  ApiHealthStatus.serviceUnavailable,
  failure: ServerFailure(statusCode: 503),
);

http.Response _healthyResponse() {
  return http.Response(
    jsonEncode({
      'data': {
        'pokemon': [
          {'id': 1},
        ],
      },
    }),
    200,
    headers: {'content-type': 'application/json'},
  );
}

Future<void> _pumpIndicator(
  WidgetTester tester, {
  required ApiHealthResult health,
  bool isSyncing = false,
  SyncMetadata? pagination,
  SyncMetadata? refresh,
  double textScale = 1,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        );
      },
      home: Scaffold(
        body: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 320,
            child: ConnectivityIndicator(
              health: health,
              isSyncing: isSyncing,
              pagination: pagination,
              refresh: refresh,
            ),
          ),
        ),
      ),
    ),
  );

  await tester.pump();
}

void main() {
  group('Indicador global', () {
    testWidgets('Muestra Online y el origen local', (tester) async {
      await _pumpIndicator(tester, health: _online);

      expect(find.text('Online'), findsOneWidget);
      expect(find.byIcon(Icons.wifi), findsOneWidget);

      expect(find.text('Origen: datos locales'), findsOneWidget);

      expect(find.text('Sin sincronización exitosa'), findsOneWidget);
    });

    testWidgets('Muestra Offline con texto e icono', (tester) async {
      await _pumpIndicator(tester, health: _offline);

      expect(find.text('Offline'), findsOneWidget);
      expect(find.byIcon(Icons.wifi_off), findsOneWidget);
    });

    testWidgets('No confunde una API caída con Online', (tester) async {
      await _pumpIndicator(tester, health: _unavailable);

      expect(find.text('Servicio no disponible'), findsOneWidget);

      expect(find.text('Online'), findsNothing);

      expect(find.byIcon(Icons.warning_amber), findsOneWidget);
    });

    testWidgets('Muestra la actividad de sincronización', (tester) async {
      await _pumpIndicator(tester, health: _online, isSyncing: true);

      expect(find.text('Sincronizando'), findsOneWidget);

      expect(find.text('Online · Puedes seguir navegando'), findsOneWidget);

      expect(find.byType(LinearProgressIndicator), findsOneWidget);
    });

    testWidgets('No oculta la pérdida de red durante una operación', (
      tester,
    ) async {
      await _pumpIndicator(tester, health: _offline, isSyncing: true);

      expect(find.text('Offline'), findsOneWidget);

      expect(find.text('Actualización en curso'), findsOneWidget);

      expect(find.text('Online'), findsNothing);
    });

    testWidgets('Utiliza la fecha exitosa más reciente', (tester) async {
      final older = SyncMetadata(
        resourceKey: 'catalog',
        status: SyncStatus.completed,
        lastSuccessAt: DateTime(2026, 12, 3, 8, 0),
      );

      final newer = SyncMetadata(
        resourceKey: 'catalog_refresh',
        status: SyncStatus.failed,
        lastSuccessAt: DateTime(2026, 12, 3, 9, 30),
      );

      await _pumpIndicator(
        tester,
        health: _offline,
        pagination: older,
        refresh: newer,
      );

      expect(
        find.text('Última sincronización: 03/12/2026 09:30'),
        findsOneWidget,
      );

      expect(find.text('Actualización pendiente'), findsOneWidget);
    });

    testWidgets('Es utilizable con escalado de texto al 200%', (tester) async {
      final semantics = tester.ensureSemantics();

      try {
        await _pumpIndicator(
          tester,
          health: _unavailable,
          textScale: 2,
          isSyncing: true,
          refresh: SyncMetadata(
            resourceKey: 'catalog_refresh',
            status: SyncStatus.syncing,
            lastSuccessAt: DateTime(2026, 12, 3, 9, 30),
          ),
        );

        expect(tester.takeException(), isNull);

        expect(
          find.bySemanticsLabel(
            RegExp('Servicio no disponible.*datos locales'),
          ),
          findsOneWidget,
        );
      } finally {
        semantics.dispose();
      }
    });
  });

  group('Disponibilidad observable', () {
    test('Publica automáticamente resultados de disponibilidad', () async {
      var hasNetwork = true;

      final client = GraphqlClient(
        client: MockClient((_) async => _healthyResponse()),
      );

      final service = ApiHealthService(
        client: client,
        checkConnectivity: () async => [
          hasNetwork ? ConnectivityResult.wifi : ConnectivityResult.none,
        ],
      );

      addTearDown(() async {
        await service.dispose();
        client.dispose();
      });

      final events = expectLater(
        service.changes.map((result) => result.status),
        emitsInOrder([ApiHealthStatus.online, ApiHealthStatus.offline]),
      );

      expect((await service.check()).isOnline, isTrue);

      hasNetwork = false;

      await service.check();

      expect(service.current.status, ApiHealthStatus.offline);

      await events;
    });

    test('Una consulta real fallida actualiza la disponibilidad', () async {
      final client = GraphqlClient(
        client: MockClient((_) async => _healthyResponse()),
      );

      final service = ApiHealthService(
        client: client,
        checkConnectivity: () async => [ConnectivityResult.wifi],
      );

      addTearDown(() async {
        await service.dispose();
        client.dispose();
      });

      final coordinator = SyncCoordinator(
        checkHealth: service.check,
        retryPolicy: RetryPolicy(maxAttempts: 1),
        onRemoteFailure: service.reportRemoteFailure,
      );

      await expectLater(
        coordinator.run(() async {
          throw const ServerFailure(statusCode: 503);
        }),
        throwsA(isA<ServerFailure>()),
      );

      expect(service.current.status, ApiHealthStatus.serviceUnavailable);

      expect(service.current.failure, isA<ServerFailure>());
    });

    test('No realiza comprobaciones durante Retry-After', () async {
      var requests = 0;
      var now = DateTime.utc(2026, 12, 3);

      final client = GraphqlClient(
        client: MockClient((_) async {
          requests++;

          if (requests == 1) {
            return http.Response(
              'Too Many Requests',
              429,
              headers: {'retry-after': '60'},
            );
          }

          return _healthyResponse();
        }),
      );

      final service = ApiHealthService(
        client: client,
        now: () => now,
        checkConnectivity: () async => [ConnectivityResult.wifi],
      );

      addTearDown(() async {
        await service.dispose();
        client.dispose();
      });

      await service.check();
      await service.check();

      expect(requests, 1);

      expect(service.current.status, ApiHealthStatus.serviceUnavailable);

      now = now.add(const Duration(seconds: 60));

      final recovered = await service.check();

      expect(recovered.isOnline, isTrue);
      expect(requests, 2);
    });

    test('El monitor observa la pérdida de red', () async {
      var hasNetwork = true;

      final network = StreamController<bool>.broadcast();

      final client = GraphqlClient(
        client: MockClient((_) async => _healthyResponse()),
      );

      final service = ApiHealthService(
        client: client,
        checkConnectivity: () async => [
          hasNetwork ? ConnectivityResult.wifi : ConnectivityResult.none,
        ],
      );

      addTearDown(() async {
        await service.dispose();
        await network.close();
        client.dispose();
      });

      final online = service.changes.firstWhere((result) => result.isOnline);

      service.startMonitoring(
        networkChanges: network.stream,
        isSyncBusy: () => false,
        interval: const Duration(days: 1),
        debounce: Duration.zero,
      );

      await online.timeout(const Duration(seconds: 3));

      final offline = service.changes.firstWhere(
        (result) => result.status == ApiHealthStatus.offline,
      );

      hasNetwork = false;

      network.add(false);

      await offline.timeout(const Duration(seconds: 3));

      expect(service.current.status, ApiHealthStatus.offline);
    });

    test('Detecta recuperación de la API sin cambiar de red', () async {
      var available = false;

      final network = StreamController<bool>.broadcast();

      final recovered = Completer<void>();

      final client = GraphqlClient(
        client: MockClient((_) async {
          return available
              ? _healthyResponse()
              : http.Response('Unavailable', 503);
        }),
      );

      final service = ApiHealthService(
        client: client,
        checkConnectivity: () async => [ConnectivityResult.wifi],
      );

      addTearDown(() async {
        await service.dispose();
        await network.close();
        client.dispose();
      });

      final unavailable = service.changes.firstWhere((result) {
        return result.status == ApiHealthStatus.serviceUnavailable;
      });

      service.startMonitoring(
        networkChanges: network.stream,
        isSyncBusy: () => false,
        interval: const Duration(milliseconds: 50),
        onRecovered: () {
          if (!recovered.isCompleted) {
            recovered.complete();
          }
        },
      );

      await unavailable.timeout(const Duration(seconds: 3));

      available = true;

      await recovered.future.timeout(const Duration(seconds: 3));

      service.pauseMonitoring();

      expect(service.current.isOnline, isTrue);
    });
  });
}
