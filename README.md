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

SQLite/Drift almacena el catálogo, los tipos y sus relaciones, el detalle,
favoritos, metadatos de sincronización e historial de trivia. La versión 5
agrega `trivia_games` e índices para fecha y puntuación. Los logros se
calculan desde las partidas guardadas. Las escrituras de sincronización
usan UPSERT y transacciones, y las consultas reactivas usan Streams.

El [modelo de datos v4](docs/fase-4-modelo-de-datos.md) describe las tablas del
catálogo y detalle. La migración v4 → v5 conserva favoritos y los datos
descargados antes de crear la tabla de partidas.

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

## Funcionalidades

- Catálogo con búsqueda local de 400 ms de debounce, filtros por tipo y
  generación y ordenación por nombre, número y estadísticas. Las preferencias
  de búsqueda, filtros y orden se conservan entre sesiones.
- Detalle con estadísticas, habilidades, evoluciones, movimientos, efectividad,
  metadatos, variantes y alternancia shiny. La transición desde el catálogo usa
  el nombre como elemento compartido mediante Hero.
- Favoritos locales y reactivos, con una pantalla dedicada.
- Tarjeta Pokémon PNG de 600 × 720. En dispositivos móviles se comparte desde
  el menú nativo. Si no carga el artwork, la tarjeta incluye un icono de
  respaldo y los datos de la ficha. En Linux se copia un resumen de texto.
- Trivia en español e inglés con 15 segundos por pregunta, 100 puntos por
  acierto y hasta 10 preguntas. Requiere al menos 4 Pokémon con siluetas
  disponibles. Si no hay suficientes imágenes en caché, intenta obtenerlas
  antes de iniciar. La partida usa imágenes cargadas al inicio y guarda el
  resultado en SQLite. El idioma se guarda localmente.
- Logros calculados con el historial local. **Primer paso** se desbloquea al
  completar una partida, **Entrenador constante** al completar cinco y
  **Partida perfecta** al acertar todas las preguntas de una partida.

## Justificación y limitaciones

- `http` permite controlar los tiempos de espera y errores de GraphQL.
  `connectivity_plus` detecta cambios de red. Una comprobación GraphQL
  independiente determina si el servicio está disponible.
- Drift y SQLite permiten consultas observables, índices y escrituras
  transaccionales. `shared_preferences` guarda opciones de la interfaz.
- `cached_network_image` comparte la caché de imágenes entre pantallas,
  reduce descargas repetidas y presenta un respaldo cuando falta la imagen.
- `share_plus` envía el PNG al menú de compartir de Android o iOS.
  `material_ui` provee los componentes Material de la interfaz.
- El catálogo se descarga por páginas de 20. Sin conexión se consulta lo
  descargado. Una imagen que aún no esté en caché puede requerir conexión.
  El ranking es local al dispositivo y el selector de idioma cubre la trivia
  y sus logros.

## Validación en dispositivo

La [guía de aceptación](docs/pruebas-de-aceptacion.md) reúne los 16
escenarios de la demostración y las capturas que se deben preparar.

## Documentación

- [ADR-001: SQLite como fuente local](docs/ADR-001-fuente-local.md)
- [ADR-002: Sincronización avanzada](docs/ADR-002-sincronizacion-avanzada.md)
- [PA-08: Simulación de indisponibilidad](docs/PA-08-simulacion-api.md)
- [Modelo de datos de la fase 4](docs/fase-4-modelo-de-datos.md)
- [Pruebas de aceptación y evidencias](docs/pruebas-de-aceptacion.md)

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
