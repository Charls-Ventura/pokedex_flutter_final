# Fase 4 - Modelo de datos y persistencia del detalle Pokemon

## Objetivo

Ampliar el modelo de datos para soportar el detalle completo de
cada Pokemon, manteniendo la arquitectura Offline-First y
SQLite como fuente de verdad.

## Arquitectura

- Domain: entidades, contratos y calculo de efectividad.
- Data/Remote: consultas GraphQL y validacion de respuestas.
- Data/Local: persistencia transaccional y lectura reactiva.
- Repository: coordinacion de lectura local y actualizacion remota.

## Flujo de datos

1. Obtener informacion basica del Pokemon mediante GraphQL.
2. Obtener especie, cadena evolutiva, variedades y formas.
3. Descargar movimientos paginados y relaciones de dano.
4. Construir un PokemonDetailSnapshot completo.
5. Validar y persistir mediante una transaccion SQLite.
6. Reconstruir las entidades desde la base de datos local.
7. Notificar cambios mediante streams reactivos.

La lectura del repositorio no realiza solicitudes HTTP.

## Modelo de persistencia

Motor: SQLite mediante Drift.
Version del esquema: 4.
Total de tablas: 20.

### Tablas originales

- pokemons
- pokemon_types
- pokemon_type_links
- favorites
- sync_records

### Incorporadas en la version 2

- pokemon_details
- abilities
- pokemon_ability_links

### Incorporadas en la version 3

- pokemon_species
- egg_groups
- species_egg_group_links
- pokemon_evolutions
- pokemon_varieties
- pokemon_forms
- pokemon_form_type_links

### Incorporadas en la version 4

- version_groups
- moves
- move_learn_methods
- pokemon_move_links
- type_damage_relations

## Migraciones

Se implementaron migraciones incrementales desde las versiones
anteriores, conservando los datos existentes y los favoritos.

Las relaciones utilizan claves primarias, claves foraneas,
restricciones de unicidad e indices.

## Sincronizacion remota

Endpoint:

https://graphql.pokeapi.co/v1beta2

Fuentes remotas:

- PokemonDetailRemoteDataSource
- PokemonSpeciesRemoteDataSource
- PokemonBattleRemoteDataSource
- PokemonDetailSnapshotRemoteDataSource

Los movimientos se descargan en paginas de 200 registros.

Las solicitudes simultaneas del mismo Pokemon se deduplican
mediante el repositorio de detalle.

Las respuestas incompletas o invalidas son rechazadas antes
de guardar el snapshot.

## Efectividad de tipos

Se utilizan los 18 tipos convencionales de combate.

Los factores de dano se representan como enteros:

- 0: inmunidad.
- 50: resistencia.
- 100: dano neutral.
- 200: debilidad.

Para Pokemon de tipo doble se multiplican ambos factores
normalizados, obteniendo resultados como 4, 2, 1, 0.5,
0.25 y 0.

No se inventan relaciones neutrales cuando faltan datos.

## Garantias verificadas mediante pruebas

- Persistencia del detalle completo.
- Migraciones de SQLite.
- Integridad referencial.
- Actualizaciones sin duplicados.
- Conservacion de favoritos.
- Reversion de transacciones fallidas.
- Recuperacion del detalle tras reiniciar SQLite.
- Lectura local sin solicitudes remotas.
- Aislamiento de movimientos y estadisticas por variedad.
- Conservacion del marcador de paginacion del catalogo.
- Validacion de respuestas GraphQL.
- Efectividad de Pokemon de tipo doble.

## Resultados de validacion

Fecha: 2026-12-04.

- Flutter analyze: sin incidencias.
- Suite automatizada: 147 pruebas aprobadas.
- Pruebas anteriores a la fase 4: 95.
- Pruebas incorporadas durante la fase 4: 52.
- Pruebas opcionales contra PokeAPI real: 4 aprobadas.

Casos reales:

- Eevee: cadena con ocho ramas evolutivas.
- Raichu: variedades y formas regionales.
- Charizard: descarga, efectividad y persistencia completa.
- Raichu de Alola: estadisticas, tipos y movimientos propios.

La consulta basica de Pikachu tambien fue comprobada
directamente contra el endpoint GraphQL.

## Reproducir las pruebas

Analisis estatico:

    flutter analyze

Suite automatizada:

    flutter test

Pruebas reales opcionales desde PowerShell:

    $env:POKEDEX_LIVE_TEST = "1"

    flutter test test/pokemon_species_remote_data_source_test.dart --plain-name "PokeAPI real"

    flutter test test/pokemon_battle_remote_data_source_test.dart --plain-name "PokeAPI real snapshot completo"

    Remove-Item Env:POKEDEX_LIVE_TEST

## Alcance y limitaciones

La fase 4 implementa el dominio, las fuentes de datos y
la persistencia del detalle Pokemon.

La pantalla de detalle y su conexion con la navegacion
de la aplicacion se implementaran en la fase 5.

La efectividad corresponde a los tipos convencionales
actuales y no reproduce todas las mecanicas historicas
o especiales de combate.

Los movimientos conservan su disponibilidad por grupo
de versiones, pero sus propiedades corresponden a los
datos actuales del movimiento.

Las condiciones evolutivas especiales de formas y
versiones no se representan exhaustivamente.

La prueba de reinicio utiliza una base SQLite temporal.
Las pruebas de fallo de red utilizan errores simulados.

La conservacion del marcador del catalogo no implica
que la descarga bajo demanda no agregue nuevos Pokemon
a la tabla principal.

La recuperacion ante toda posible alteracion manual
de la base de datos requiere validaciones adicionales.

## Siguiente fase

Implementar la pantalla de detalle Pokemon, incluyendo:

- Imagen oficial y alternativa shiny.
- Estadisticas y grafico.
- Habilidades.
- Cadena evolutiva.
- Movimientos con filtros.
- Efectividad de tipos.
- Variedades y formas.
- Favoritos y acciones complementarias.
