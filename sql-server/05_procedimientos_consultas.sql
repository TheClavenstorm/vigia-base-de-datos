--Procedimiento 1. Listar zonas que alcanzan un mínimo de expedientes 
--validados en un periodo. Usa HAVING, una subconsulta y manejo de errores.

CREATE OR ALTER PROCEDURE dbo.USP_ReporteExpedientesPorZona
    @Desde DATE, @Hasta DATE, @Minimo INT = 1
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @Desde IS NULL OR @Hasta IS NULL OR @Desde >= @Hasta
           OR @Minimo IS NULL OR @Minimo < 1
            THROW 52001, N'Indique un periodo válido y un mínimo positivo.', 1;

        SELECT z.id_zona, z.nombre_sector, COUNT(*) AS expedientes
        FROM dbo.Zona_Riesgo AS z
        JOIN (
            SELECT id_zona
            FROM dbo.Incidente
            WHERE esta_validado_oficial = 1
              AND fecha_hora_creacion >= @Desde
              AND fecha_hora_creacion < @Hasta
        ) AS i ON i.id_zona = z.id_zona
        GROUP BY z.id_zona, z.nombre_sector
        HAVING COUNT(*) >= @Minimo
        ORDER BY expedientes DESC, z.id_zona;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
END;
GO
EXEC dbo.USP_ReporteExpedientesPorZona '20261128', '20261202', 1;
GO
--Procedimiento 2. Recorrer las zonas y generar un reporte de expedientes validados. 
--Usa cursor, IF/ELSE y manejo de errores. El umbral es un parámetro de la consulta.

CREATE OR ALTER PROCEDURE dbo.USP_ReporteZonasConCursor
    @Umbral INT = 4
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @Umbral IS NULL OR @Umbral < 1
            THROW 52002, N'El umbral debe ser positivo.', 1;

        DECLARE @Zona INT, @Total INT, @Nivel NVARCHAR(20);
        DECLARE @Reporte TABLE (id_zona INT, total INT, clasificacion NVARCHAR(20));
        DECLARE zonas CURSOR LOCAL FAST_FORWARD FOR
            SELECT id_zona FROM dbo.Zona_Riesgo;
        OPEN zonas;
        FETCH NEXT FROM zonas INTO @Zona;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            SELECT @Total = COUNT(*) FROM dbo.Incidente
            WHERE id_zona = @Zona AND esta_validado_oficial = 1;
            IF @Total >= @Umbral
                SET @Nivel = N'Alcanza umbral';
            ELSE
                SET @Nivel = N'Bajo el umbral';
            INSERT INTO @Reporte VALUES (@Zona, @Total, @Nivel);
            FETCH NEXT FROM zonas INTO @Zona;
        END;
        CLOSE zonas;
        DEALLOCATE zonas;
        SELECT id_zona, total, clasificacion FROM @Reporte ORDER BY id_zona;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
END;
GO
EXEC dbo.USP_ReporteZonasConCursor @Umbral = 4;
GO
