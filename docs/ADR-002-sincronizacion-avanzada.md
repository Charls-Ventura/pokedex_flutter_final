# ADR-002: Sincronización avanzada y resiliencia

**Estado:** Aceptada

## Contexto

La Pokédex debe permanecer operativa cuando el dispositivo
pierde conectividad o PokeAPI presenta fallos temporales.

La existencia de una conexión de red no garantiza la
disponibilidad del servicio GraphQL.

Los datos oficiales de PokeAPI deben prevalecer sobre los
datos locales del catálogo, sin eliminar información del usuario.

## Decisión

Mantener SQLite como fuente de lectura de la interfaz e implementar
una estrategia Offline-First con actualización Online-Preferred.

La sincronización se divide en los siguientes componentes:

- GraphqlClient.
- ApiHealthService.
- RetryPolicy.
- SyncCoordinator.
- CatalogSyncService.
- AutomaticSyncService.
- SyncMetadataLocalDataSource.
- ConnectivityIndicator.

## Disponibilidad del servicio

ApiHealthService comprueba la conectividad del dispositivo
y realiza una consulta GraphQL ligera.

El monitoreo se realiza cada 30 segundos mientras la aplicación
permanece activa.

Se distinguen los estados:

- Online.
- Offline.
- Servicio no disponible.
- Comprobando servicio.

La actividad de sincronización se representa adicionalmente
mediante el estado Sincronizando.

## Manejo de errores

Los fallos remotos se representan mediante errores tipados:

- NetworkFailure.
- TimeoutFailure.
- ServerFailure.
- RateLimitFailure.
- GraphqlFailure.
- InvalidResponseFailure.
- UnexpectedFailure.

Las respuestas incompletas o inválidas no deben sobrescribir
los datos previamente almacenados.

## Política de reintentos

Se utiliza backoff exponencial con los siguientes valores:

- Cuatro intentos como máximo, incluyendo el inicial.
- Espera inicial de un segundo.
- Esperas exponenciales de uno, dos y cuatro segundos.
- Límite configurable de espera de 30 segundos.
- Timeout HTTP de 15 segundos.

Los reintentos se aplican únicamente a fallos recuperables.

Cuando el servidor proporciona Retry-After, se respeta dicho plazo.

## Sincronización incremental

La descarga del catálogo utiliza páginas de 20 Pokémon.

Los registros y los metadatos de paginación se guardan
mediante una transacción.

La paginación conserva su posición ante errores y evita
descargas adicionales cuando alcanza el estado exhausted.

## Actualización de registros existentes

Los Pokémon almacenados se consultan nuevamente por
identificadores mediante GraphQL.

La actualización utiliza lotes de 20 registros.

Todos los lotes deben validarse antes de aplicar los cambios
mediante una transacción.

La información remota reemplaza los datos modificados del
catálogo mediante operaciones UPSERT.

Los favoritos y sus fechas de creación permanecen intactos.

Los metadatos de actualización son independientes de los
metadatos de paginación.

## Sincronización automática

La sincronización puede iniciarse:

- Al abrir la aplicación.
- Al regresar al primer plano.
- Al recuperar la conectividad.
- Al detectar la recuperación de PokeAPI.
- Periódicamente cada diez minutos.
- Mediante una solicitud manual.

Las operaciones concurrentes se agrupan y las operaciones
de actualización y paginación se coordinan.

Los temporizadores se suspenden cuando la aplicación
pasa a segundo plano.

## Alternativas consideradas

### Consultar directamente GraphQL desde la interfaz

Descartada porque compromete el funcionamiento offline.

### Eliminar y reconstruir la base local

Descartada porque puede comprometer los datos del usuario
y generar descargas innecesarias.

### Reintentar indefinidamente

Descartada porque aumenta el consumo de recursos y puede
sobrecargar el servicio remoto.

## Consecuencias

Ventajas:

- Persistencia entre sesiones.
- Recuperación ante fallos temporales.
- Actualización de datos oficiales.
- Protección de favoritos.
- Separación entre red, persistencia e interfaz.
- Mayor facilidad de pruebas automatizadas.

Limitaciones:

- Las comprobaciones periódicas consumen recursos de red.
- La actualización requiere conexión con PokeAPI.
- Las imágenes dependen de su caché independiente.
- Las operaciones activas pueden finalizar en segundo plano.
- La restauración por identificadores cubre los registros
  existentes, no los registros eliminados de SQLite.
- La actualización al abrir un detalle se integrará junto
  con la funcionalidad de detalle.

## Validación

La implementación dispone de pruebas unitarias, de widgets
y de integración con SQLite y respuestas HTTP simuladas.

La validación manual de los escenarios de aceptación debe
completarse sobre Android.

Consultar también:

- ADR-001-fuente-local.md.
- PA-08-simulacion-api.md.
