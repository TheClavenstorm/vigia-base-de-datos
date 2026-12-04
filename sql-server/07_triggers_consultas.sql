--Trigger de control del script de instalación. Impide modificar las fechas
---de un expediente cuando el cambio contradice las fechas de sus despachos. 
--La consulta final verifica que está instalado y habilitado. Para demostrar 
--el rechazo, prueben un cierre anterior al de una asignación asociada en una copia de la demo.

CREATE OR ALTER TRIGGER dbo.TR_Incidente_Integridad ON dbo.Incidente
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT (UPDATE(fecha_hora_creacion) OR UPDATE(fecha_hora_cierre)) RETURN;
    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.Asignacion AS a WITH (UPDLOCK, HOLDLOCK)
            ON a.id_incidente = i.id_incidente
        WHERE a.fecha_hora_asignacion < i.fecha_hora_creacion
           OR (i.fecha_hora_cierre IS NOT NULL
               AND (a.fecha_hora_cierre IS NULL
                    OR a.fecha_hora_cierre > i.fecha_hora_cierre))
    )
        THROW 51007, N'El cierre del expediente debe respetar las intervenciones asociadas.', 1;
END;
GO
SELECT name, is_disabled FROM sys.triggers
WHERE parent_id = OBJECT_ID(N'dbo.Incidente')
  AND name = N'TR_Incidente_Integridad';
GO
