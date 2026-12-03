import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:pokedex_flutter/core/errors/failures.dart';
import 'package:pokedex_flutter/core/sync/automatic_sync_service.dart';
import 'package:pokedex_flutter/core/sync/sync_metadata.dart';

class _Fixture {
  final network = StreamController<bool>.broadcast(sync: true);

  final errors = <Object>[];

  late final AutomaticSyncService service;

  SyncMetadata? progress;

  int refreshCalls = 0;
  int pageCalls = 0;

  DateTime now = DateTime.utc(2026, 12, 3);

  Future<int> Function()? refreshAction;
  Future<int> Function()? pageAction;

  _Fixture({Duration interval = const Duration(minutes: 10)}) {
    service = AutomaticSyncService(
      readPagination: () async => progress,
      refreshStoredCatalog: () async {
        refreshCalls++;

        final action = refreshAction;

        if (action != null) {
          return action();
        }

        return 20;
      },
      syncNextPage: () async {
        pageCalls++;

        final action = pageAction;

        if (action != null) {
          return action();
        }

        progress = const SyncMetadata(
          resourceKey: 'catalog',
          status: SyncStatus.completed,
          paginationMarker: '20',
        );

        return 20;
      },
      networkChanges: network.stream,
      interval: interval,
      networkDebounce: Duration.zero,
      now: () => now,
      onError: (error, stackTrace) {
        errors.add(error);
      },
    );
  }

  Future<void> dispose() async {
    await service.dispose();

    await network.close();
  }
}

void main() {
  group('Sincronizacion automatica', () {
    test('Al iniciar recupera la primera pagina pendiente', () async {
      final fixture = _Fixture();

      addTearDown(fixture.dispose);

      await fixture.service.start();

      expect(fixture.refreshCalls, 1);
      expect(fixture.pageCalls, 1);
      expect(fixture.errors, isEmpty);
      expect(fixture.service.isBusy, isFalse);
    });

    test('Actualiza datos existentes sin descargar otra pagina', () async {
      final fixture = _Fixture();

      addTearDown(fixture.dispose);

      fixture.progress = const SyncMetadata(
        resourceKey: 'catalog',
        status: SyncStatus.completed,
        paginationMarker: '20',
      );

      await fixture.service.start();
      await fixture.service.requestSync();

      expect(fixture.refreshCalls, 2);
      expect(fixture.pageCalls, 0);
    });

    test('Continua actualizando un catalogo agotado', () async {
      final fixture = _Fixture();

      addTearDown(fixture.dispose);

      fixture.progress = const SyncMetadata(
        resourceKey: 'catalog',
        status: SyncStatus.exhausted,
        paginationMarker: '21',
      );

      await fixture.service.start();

      expect(fixture.refreshCalls, 1);
      expect(fixture.pageCalls, 0);
    });

    test('Recupera paginaciones fallidas o interrumpidas', () async {
      for (final status in [SyncStatus.failed, SyncStatus.syncing]) {
        final fixture = _Fixture();

        try {
          fixture.progress = SyncMetadata(
            resourceKey: 'catalog',
            status: status,
            paginationMarker: '20',
          );

          await fixture.service.start();

          expect(fixture.refreshCalls, 1);
          expect(fixture.pageCalls, 1);
        } finally {
          await fixture.dispose();
        }
      }
    });

    test('Recupera automaticamente una conexion perdida', () async {
      final fixture = _Fixture();

      addTearDown(fixture.dispose);

      fixture.refreshAction = () async {
        throw const NetworkFailure();
      };

      await fixture.service.start();

      expect(fixture.errors, hasLength(1));
      expect(fixture.pageCalls, 0);

      final recovered = Completer<void>();

      fixture.refreshAction = () async => 20;

      fixture.pageAction = () async {
        recovered.complete();

        return 20;
      };

      fixture.network.add(false);

      await Future<void>.delayed(Duration.zero);

      expect(fixture.refreshCalls, 1);

      fixture.network.add(true);
      fixture.network.add(true);

      await recovered.future.timeout(const Duration(seconds: 3));

      await fixture.service.dispose();

      expect(fixture.refreshCalls, 2);
      expect(fixture.pageCalls, 1);
    });

    test('Realiza actualizaciones periodicas', () async {
      final fixture = _Fixture(interval: const Duration(milliseconds: 20));

      addTearDown(fixture.dispose);

      fixture.progress = const SyncMetadata(
        resourceKey: 'catalog',
        status: SyncStatus.completed,
        paginationMarker: '20',
      );

      final periodic = Completer<void>();

      fixture.refreshAction = () async {
        if (fixture.refreshCalls == 2) {
          fixture.service.pause();

          periodic.complete();
        }

        return 20;
      };

      await fixture.service.start();

      await periodic.future.timeout(const Duration(seconds: 3));

      expect(fixture.refreshCalls, 2);
      expect(fixture.pageCalls, 0);
    });

    test(
      'Agrupa operaciones concurrentes y recuperaciones pendientes',
      () async {
        final fixture = _Fixture();

        addTearDown(fixture.dispose);

        fixture.progress = const SyncMetadata(
          resourceKey: 'catalog',
          status: SyncStatus.completed,
          paginationMarker: '20',
        );

        final entered = Completer<void>();
        final release = Completer<int>();

        fixture.refreshAction = () {
          if (fixture.refreshCalls == 1) {
            entered.complete();

            return release.future;
          }

          return Future<int>.value(20);
        };

        final first = fixture.service.start();

        await entered.future;

        try {
          final second = fixture.service.requestSync();

          final recovery = fixture.service.requestSync(followUpIfBusy: true);

          expect(identical(first, second), isTrue);
          expect(identical(first, recovery), isTrue);
          expect(fixture.refreshCalls, 1);
          expect(fixture.service.isBusy, isTrue);
        } finally {
          release.complete(20);
        }

        await first;

        expect(fixture.refreshCalls, 2);
        expect(fixture.pageCalls, 0);
        expect(fixture.service.isBusy, isFalse);
      },
    );

    test(
      'Pausa las operaciones y actualiza al volver al primer plano',
      () async {
        final fixture = _Fixture();

        addTearDown(fixture.dispose);

        await fixture.service.start();

        fixture.service.pause();

        fixture.network.add(false);
        fixture.network.add(true);

        await fixture.service.requestSync();

        await Future<void>.delayed(Duration.zero);

        expect(fixture.refreshCalls, 1);

        await fixture.service.resume();

        expect(fixture.refreshCalls, 2);
        expect(fixture.pageCalls, 1);
      },
    );

    test('Respeta Retry-After entre diferentes sincronizaciones', () async {
      final fixture = _Fixture();

      addTearDown(fixture.dispose);

      fixture.refreshAction = () async {
        throw const RateLimitFailure(retryAfter: Duration(seconds: 60));
      };

      await fixture.service.start();

      expect(fixture.refreshCalls, 1);
      expect(fixture.errors.single, isA<RateLimitFailure>());

      fixture.refreshAction = () async => 20;

      await fixture.service.requestSync();

      await fixture.service.loadMore();

      expect(fixture.refreshCalls, 1);
      expect(fixture.pageCalls, 0);

      fixture.now = fixture.now.add(const Duration(seconds: 60));

      await fixture.service.requestSync();

      expect(fixture.refreshCalls, 2);
      expect(fixture.pageCalls, 1);
    });

    test('Espera una descarga manual antes de liberar recursos', () async {
      final fixture = _Fixture();

      addTearDown(fixture.dispose);

      await fixture.service.start();

      final entered = Completer<void>();
      final release = Completer<int>();

      fixture.pageAction = () {
        entered.complete();

        return release.future;
      };

      final manual = fixture.service.loadMore();

      await entered.future;

      var closed = false;

      final closing = fixture.service.dispose().then((_) {
        closed = true;
      });

      try {
        await Future<void>.delayed(Duration.zero);

        expect(closed, isFalse);
      } finally {
        release.complete(20);
      }

      await manual;
      await closing;

      expect(closed, isTrue);
      expect(fixture.pageCalls, 2);
      expect(fixture.service.isBusy, isFalse);

      await fixture.service.requestSync();

      expect(fixture.refreshCalls, 1);
    });
  });
}
