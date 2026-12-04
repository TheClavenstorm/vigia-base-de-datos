-- Ejecutar en la base VigIA seleccionada en SSMS.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.VW_Dataset_Entrenamiento
AS
WITH IncidentesValidados AS (
    SELECT id_zona, DATEADD(HOUR, -5, fecha_hora_creacion) AS fecha_hora_local
    FROM dbo.Incidente
    WHERE esta_validado_oficial = 1
),
IncidentesPorFranja AS (
    SELECT id_zona,
           CONVERT(date, fecha_hora_local) AS fecha,
           CASE
               WHEN DATEPART(HOUR, fecha_hora_local) < 6 THEN 'MADRUGADA'
               WHEN DATEPART(HOUR, fecha_hora_local) < 12 THEN 'MANANA'
               WHEN DATEPART(HOUR, fecha_hora_local) < 18 THEN 'TARDE'
               ELSE 'NOCHE'
           END AS franja_horaria
    FROM IncidentesValidados
)
SELECT id_zona,
       fecha,
       CONVERT(tinyint, (DATEDIFF(DAY, CONVERT(date, '19000101', 112), fecha) % 7 + 7) % 7 + 1)
           AS dia_semana,
       franja_horaria,
       COUNT_BIG(*) AS total_incidentes
FROM IncidentesPorFranja
GROUP BY id_zona, fecha, franja_horaria;
GO
