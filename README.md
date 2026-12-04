# Pokédex Flutter Offline-First

Proyecto académico de Desarrollo de Aplicaciones Móviles
de la Pontificia Universidad Católica Madre y Maestra (PUCMM).

## Objetivo

Desarrollar una Pokédex utilizando Flutter y Dart que permita
consultar información de Pokémon con y sin conexión a Internet.

La aplicación implementa una estrategia Offline-First y
Online-Preferred utilizando PokeAPI GraphQL, SQLite y Drift.

## Arquitectura

Se utiliza una arquitectura Feature-First con separación
de responsabilidades:

- Presentation: interfaz y estados visuales.
- Domain: entidades y contratos de repositorios.
- Data: fuentes de datos y repositorios.
- Core: persistencia, comunicación remota y sincronización.
- App: configuración y estructura global de la aplicación.

## Flujo de datos

PokeAPI GraphQL
↓
GraphqlClient
↓
PokemonRemoteDataSource
↓
SyncCoordinator / CatalogSyncService
↓
SQLite / Drift
↓
PokemonLocalRepository
↓
CatalogPage

SQLite es la fuente de lectura del catálogo.

Los widgets no dependen directamente de las respuestas
remotas para mostrar los Pokémon.

## Tecnologías

- Flutter.
- Dart.
- SQLite.
- Drift.
- drift_flutter.
- PokeAPI GraphQL.
- HTTP.
- cached_network_image.
- connectivity_plus.
- Git y GitHub.

## Modelo de datos

La persistencia local contiene las siguientes tablas:

- pokemons.
- pokemon_types.
- pokemon_type_links.
- favorites.
- sync_records.

Se utilizan operaciones UPSERT, transacciones y consultas
observables mediante Streams.

## Estrategia Offline-First

Los datos descargados permanecen almacenados en SQLite
y pueden consultarse sin conexión.

La interfaz reacciona a los cambios de la base de datos.

Los errores remotos no eliminan los registros locales.

Las imágenes utilizan una caché independiente. Si una imagen
no está disponible, se muestra un icono alternativo.

## Estrategia Online-Preferred

PokeAPI constituye la fuente autoritativa del catálogo.

Cuando existe disponibilidad remota, la aplicación puede
actualizar los Pokémon almacenados mediante consultas
GraphQL por identificadores.

La actualización conserva los favoritos y utiliza
transacciones para proteger la consistencia local.

## Sincronización

- Paginación de 20 Pokémon.
- Actualización por lotes de 20 registros.
- Metadatos persistentes e independientes.
- Control de operaciones concurrentes.
- Conservación del progreso ante errores.
- Sincronización automática al iniciar.
- Recuperación de sincronización al reconectar.
- Actualización periódica cada diez minutos.
- Actualización al regresar al primer plano.
- Solicitudes manuales de actualización.

## Resiliencia

El cliente GraphQL utiliza un timeout de 15 segundos.

Los errores se clasifican mediante tipos específicos.

La política de reintentos aplica backoff exponencial
con un máximo de cuatro intentos.

Se manejan:

- Fallos de conectividad.
- Timeout.
- Errores HTTP.
- Rate limiting.
- Errores GraphQL.
- Respuestas parciales.
- Respuestas inválidas.

Las escrituras de sincronización utilizan transacciones.

## Indicador global

El indicador permanece visible en la estructura global
de la aplicación.

Presenta los siguientes estados:

- Online.
- Offline.
- Sincronizando.
- Servicio no disponible.
- Comprobando servicio.

El estado Online requiere comprobar la disponibilidad
efectiva de GraphQL.

También presenta:

- Origen local de los datos.
- Última sincronización exitosa.
- Actividad de sincronización.
- Actualizaciones pendientes.

Se utilizan textos, iconos y etiquetas semánticas para
mejorar la accesibilidad.

## Configuración del entorno

Requisitos:

- Flutter SDK.
- Android Studio.
- Android SDK.
- Emulador Android o dispositivo físico.

Instalar dependencias:

```bash
flutter pub get
```

Consultar dispositivos:

```bash
flutter devices
```

Ejecutar la aplicación:

```bash
flutter run
```

## Configuración GraphQL

Endpoint predeterminado:

https://graphql.pokeapi.co/v1beta2

El endpoint puede configurarse mediante:

```bash
flutter run --dart-define=POKEAPI_GRAPHQL_ENDPOINT=https://graphql.pokeapi.co/v1beta2
```

Para simular una indisponibilidad remota:

```bash
flutter run --dart-define=POKEAPI_GRAPHQL_ENDPOINT=http://127.0.0.1:1/graphql
```

Consultar la documentación de PA-08 para conocer
el procedimiento de recuperación.

## Pruebas automatizadas

Ejecutar el análisis estático:

```bash
flutter analyze
```

Ejecutar todas las pruebas:

```bash
flutter test
```

Las pruebas incluyen:

- Persistencia local.
- Repositorios.
- Cliente GraphQL.
- Errores tipados.
- Disponibilidad del servicio.
- Política de reintentos.
- Coordinación de sincronización.
- Actualización y restauración de registros.
- Sincronización automática.
- Indicador global y accesibilidad.
- Persistencia offline entre reinicios.
- Recuperación ante indisponibilidad remota.

## Estado del desarrollo

Implementado:

- Arquitectura Feature-First.
- Persistencia local.
- Catálogo reactivo.
- Integración GraphQL.
- Paginación.
- Sincronización avanzada.
- Actualización de registros existentes.
- Recuperación ante fallos remotos.
- Indicador global.
- Documentación arquitectónica.

Pendiente:

- Ampliación del modelo de datos.
- Detalle completo de Pokémon.
- Actualización al abrir el detalle.
- Búsqueda y filtros.
- Interfaz de favoritos.
- Trivia y gamificación.
- Refinamiento visual.
- Validación final de escenarios de aceptación.

## Documentación

- [ADR-001: SQLite como fuente local](docs/ADR-001-fuente-local.md)
- [ADR-002: Sincronización avanzada](docs/ADR-002-sincronizacion-avanzada.md)
- [PA-08: Simulación de indisponibilidad](docs/PA-08-simulacion-api.md)

## Control de versiones

El proyecto utiliza Git y GitHub.

Las funcionalidades se desarrollan mediante ramas,
commits organizados y Pull Requests.

## Uso de inteligencia artificial

Se ha utilizado ChatGPT como herramienta de apoyo para
la planificación, implementación, revisión, documentación
y elaboración de pruebas automatizadas.

Las sugerencias generadas deben ser revisadas, comprendidas
y verificadas por los integrantes del equipo.

La responsabilidad sobre el código y su defensa técnica
corresponde a los integrantes del proyecto.


## Fase 4 - Modelo de datos y persistencia

- SQLite version 4 con 20 tablas.
- Detalle Pokemon mediante GraphQL.
- Persistencia transaccional y lectura reactiva.
- Evoluciones, habilidades, estadisticas, variantes y movimientos.
- Calculo de efectividad de los 18 tipos convencionales.
- 147 pruebas automatizadas aprobadas.

[Documentacion tecnica de la fase 4](docs/fase-4-modelo-de-datos.md)

