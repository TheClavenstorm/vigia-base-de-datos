USE [VigIA_Mininter_Piloto];
GO
SET NOCOUNT ON;

-- Volumen por zona y estado del expediente consolidado.
SELECT z.id_zona, z.nombre_sector, i.estado_incidente, COUNT(*) AS expedientes
FROM dbo.Zona_Riesgo AS z
JOIN dbo.Incidente AS i ON i.id_zona = z.id_zona
GROUP BY z.id_zona, z.nombre_sector, i.estado_incidente
ORDER BY z.id_zona, i.estado_incidente;

-- Despachos activos y cerrados, con su resultado operativo.
SELECT a.id_asignacion, a.id_incidente, a.id_unidad, a.fecha_hora_asignacion,
       a.fecha_hora_cierre, a.resultado_intervencion
FROM dbo.Asignacion AS a
ORDER BY a.fecha_hora_asignacion DESC;

-- Casos que consolidaron más de un aviso ciudadano.
SELECT i.id_incidente, i.codigo_referencia, COUNT(*) AS avisos
FROM dbo.Incidente AS i
JOIN dbo.Reporte AS r ON r.id_incidente = i.id_incidente
GROUP BY i.id_incidente, i.codigo_referencia
HAVING COUNT(*) > 1;

-- Proyección pública que se puede cotejar con zonas_monitoreo.incidentes_recientes.
SELECT i.id_zona AS codigo_zona, i.id_incidente, p.codigo_referencia, p.tipo_incidente,
       p.fecha_hora_creacion, p.evidencias
FROM dbo.VW_Feed_Incidentes_Publicos AS p
JOIN dbo.Incidente AS i ON i.codigo_referencia = p.codigo_referencia
ORDER BY i.id_zona, p.fecha_hora_creacion DESC;

-- Grupos observados que alimentan los mapas históricos del lote documental.
SELECT id_zona, franja_horaria, SUM(total_incidentes) AS total_observado
FROM dbo.VW_Dataset_Entrenamiento
WHERE fecha >= '20261128' AND fecha < '20261202'
GROUP BY id_zona, franja_horaria
ORDER BY id_zona, franja_horaria;
