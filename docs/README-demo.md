# VigIA · Creación e inserción manual

La demo local usa `VigIA_Demo` en SQL Server y `vigia_nosql_prueba_demo` en MongoDB, puerto 27934. Los registros del lote son sintéticos.

## 4.3.1. SQL Server

1. En SQL Server Management Studio, conéctate a `localhost\SQLEXPRESS`. Crea o selecciona la base vacía `VigIA_Demo` en la ventana de consulta.
2. Abre y ejecuta `01_crear_sqlserver.sql`. Crea las 17 tablas y sus restricciones, índices, vistas y procedimientos.
3. Abre y ejecuta `02_insertar_sqlserver.sql`. Contiene sentencias `INSERT INTO` con valores sintéticos explícitos. La transacción registra primero catálogos y perfiles, luego expedientes y sus dependencias. Las solicitudes de refuerzo se insertan antes de cerrar la asignación solicitante.
4. Para el cotejo de la demo, consulta `dbo.VW_Feed_Incidentes_Publicos` y `dbo.VW_Dataset_Entrenamiento` en `VigIA_Demo`.

## 4.3.2. MongoDB

1. Conéctate con `mongosh "mongodb://127.0.0.1:27934/vigia_nosql_prueba_demo"`. En Compass, selecciona esa base y abre `mapa_calor`.
2. Pega y ejecuta `01_crear_mongodb.js`, o abre el archivo desde `mongosh` con `load("01_crear_mongodb.js")` desde esta carpeta. El script crea o aplica los validadores y los índices mediante comandos nativos.
3. Pega y ejecuta `02_insertar_mongodb.js`, o usa `load("02_insertar_mongodb.js")`. El archivo contiene cinco sentencias directas `db.<colección>.insertMany(...)` con valores BSON explícitos. La carga espera colecciones vacías.
4. Ejecuta `03_consultar_mongodb.js` para explorar el feed, los mapas por franja y la promoción de lecturas ALPR.

## Identificadores compartidos

- `Zona_Riesgo.id_zona` equivale a `zonas_monitoreo.codigo_zona`. Los códigos 401 a 408 representan zonas ficticias.
- El feed reutiliza `Incidente.id_incidente` y los enlaces públicos aprobados en SQL Server. Los casos pendientes y descartados solo aparecen en SQL Server.
- Cámaras, lecturas promovidas, vehículos, unidades, oficiales y evidencias con registro relacional usan sus respectivos identificadores SQL. Las cinco referencias internas se almacenan como `ObjectId`.
- La carga incorpora 32 mapas `HISTORICO` que resumen 32 expedientes validados, y un mapa `PREDICTIVO` de ejemplo en la zona 401. La ventana observada es del 28 de noviembre al 1 de diciembre de 2026, hora de Lima. El pronóstico de prueba tiene probabilidad 0,81 y tres incidentes esperados. SQL Server conserva los conteos observados.

## Integración predictiva en bases existentes

1. En SSMS, selecciona la base VigIA y ejecuta `04_crear_vista_entrenamiento.sql`. La vista agrupa los incidentes validados por zona, fecha en hora de Lima y franja. El día de semana usa lunes = 1 y domingo = 7. La vista devuelve grupos con observaciones.
2. En mongosh, selecciona la base VigIA y pausa las escrituras de `mapa_calor` durante la migración. Ejecuta `04_migrar_mapa_calor.js`. Convierte las etiquetas de ventana a intervalos, aplica el validador y reemplaza el índice de consulta. La migración se puede repetir. Para otras etiquetas, configura `VIGIA_VENTANAS_LEGADAS` como objeto JSON con entradas de la forma `"ETIQUETA": {"desde":"2026-01-01T05:00:00Z","hasta":"2026-02-01T05:00:00Z"}`.
3. Ejecuta `05_sincronizar_nivel_riesgo.js` al publicar, revocar o vencer un pronóstico. El campo de zona copia primero el nivel del predictivo vigente cuyo intervalo contiene el corte. Si este falta, copia el del histórico vigente. Si faltan ambos, queda nulo. Se puede fijar `VIGIA_CORTE_UTC` para reproducir un corte.

Cada zona admite un histórico y un predictivo vigentes. La franja se utiliza al consultar mapas, mientras el panel de zona conserva un único nivel general. `ventana_tiempo` es el intervalo UTC `[desde, hasta)`. En `HISTORICO`, `total_incidentes` es el conteo observado. En `PREDICTIVO`, es el número esperado redondeado al entero más cercano. La probabilidad de al menos un incidente está en 0..1. Determina los niveles Bajo (< 0,33), Moderado (0,33 a menos de 0,66) y Alto (desde 0,66).

`$jsonSchema` valida el tipo y los rangos de los metadatos. `$expr` exige el objeto y sus cuatro subcampos al guardar un mapa `PREDICTIVO`. En un mapa `HISTORICO`, el campo `metadatos_modelo` es obligatorio y contiene `null`.

Se trata de una carga inicial coordinada con scripts independientes. Las modificaciones posteriores requieren actualizar las proyecciones de MongoDB que dependan de SQL Server. Las fechas de la muestra están fijadas en los scripts. Los índices TTL pueden retirar la telemetría y las capturas una vez transcurridos sus plazos.
