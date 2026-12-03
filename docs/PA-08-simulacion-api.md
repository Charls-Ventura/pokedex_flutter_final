# PA-08 - Indisponibilidad de PokeAPI

## Objetivo

Comprobar que la aplicacion funciona con datos locales
cuando GraphQL no esta disponible y la red permanece activa.

## Precondiciones

- Emulador Android conectado a Internet.
- Aplicacion instalada.
- Catalogo previamente sincronizado.

## Simulacion

Ejecutar:

```powershell
flutter run -d emulator-5554 --dart-define=POKEAPI_GRAPHQL_ENDPOINT=http://127.0.0.1:1/graphql
```

## Comprobaciones

- La conexion de red permanece activa.
- El indicador muestra Servicio no disponible.
- El catalogo local permanece accesible.
- Los reintentos son limitados.
- No se eliminan registros locales.

## Recuperacion

Detener la aplicacion y ejecutar:

```powershell
flutter run -d emulator-5554
```

Comprobar que el indicador vuelve a Online y que
los datos locales permanecen disponibles.

## Pruebas automatizadas

- test/api_health_service_test.dart
- test/retry_policy_test.dart
- test/sync_coordinator_test.dart
- test/automatic_sync_service_test.dart
- test/connectivity_indicator_test.dart
- test/offline_first_integration_test.dart

## Restricciones

La simulacion utiliza un endpoint configurable.
Cambiar el endpoint requiere reiniciar la aplicacion.

No se modifica directamente SQLite ni se afecta
el funcionamiento del servicio oficial de PokeAPI.
