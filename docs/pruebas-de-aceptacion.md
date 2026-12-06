# Pruebas de aceptación

## Preparación

Usa un emulador Android o dispositivo físico con datos sincronizados. Abre
Android Studio App Inspection para consultar SQLite. Para PA-01 conserva
una segunda instalación vacía en un emulador de pruebas. El registro de la
demostración debe incluir el commit, el dispositivo y el resultado observado.

| Caso | Acción | Resultado esperado |
|---|---|---|
| PA-01 | Abre una instalación vacía con Internet. | La interfaz responde desde el inicio y la primera página se guarda en SQLite. |
| PA-02 | Abre el catálogo y luego un detalle con Internet. | Se muestran los datos locales y se reflejan las actualizaciones del servicio. |
| PA-03 | Desactiva Wi-Fi y datos. Abre un Pokémon consultado antes. | El catálogo y el detalle descargado se mantienen. El indicador muestra Offline. |
| PA-04 | Cierra completamente y vuelve a abrir la app sin red. | El catálogo, el detalle guardado y los favoritos siguen disponibles. |
| PA-05 | Busca por nombre y aplica filtros y orden sin red. | La búsqueda y los filtros operan sobre el catálogo local. |
| PA-06 | Agrega y quita un favorito sin red. | El catálogo, el detalle y la pantalla de favoritos reflejan los cambios. |
| PA-07 | Reactiva la red después de usar la app offline. | La disponibilidad real del servicio se comprueba y la sincronización continúa automáticamente. |
| PA-08 | Sigue el documento de simulación con la red activa. | El indicador muestra servicio no disponible y se conservan los datos válidos. |
| PA-09 | Interrumpe la conexión mientras se descarga una página. | Se conserva la última página guardada. Al reconectar, se reanuda sin duplicados. |
| PA-10 | Abre un Pokémon con imagen en caché y otro sin imagen disponible, sin red. | Se muestra la imagen guardada y un icono de respaldo donde corresponde. |
| PA-11 | Carga al menos cuatro siluetas, desactiva la red y completa la trivia. Reinicia. | La partida funciona offline. El ranking y los logros se conservan tras reiniciar. |
| PA-12 | Observa el encabezado al conectarte, desconectarte, sincronizar y simular la caída de GraphQL. | Los estados se distinguen mediante texto e icono. El indicador conserva el contexto de los datos. |
| PA-13 | Solicita varias sincronizaciones y compara identificadores en SQLite. | No aparecen registros duplicados. |
| PA-14 | Navega entre pantallas mientras sincroniza. | La interfaz sigue respondiendo durante la operación. |
| PA-15 | Abre una instalación vacía sin conexión. | Se muestra el estado vacío y se puede volver a intentar tras conectarse. |
| PA-16 | En una base de prueba, cambia temporalmente un dato del catálogo. Reconecta o abre el detalle. | PokeAPI restaura el dato alterado. Favoritos y partidas se conservan. |

## Evidencia de pantalla

Captura catálogo, detalle, favoritos, trivia, logros y los cuatro estados
del indicador. Prueba la transición al detalle y abre el menú de compartir
para verificar que recibe el archivo PNG. Cambia la trivia a inglés,
reinicia la app y confirma que el idioma se conserva.

Revisa las pantallas principales con texto al 200 %, objetivos táctiles
de al menos 48 dp y contraste AA. Comprueba con TalkBack o VoiceOver los
controles principales y la descripción del indicador.
