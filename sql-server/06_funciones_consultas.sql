
--Función 1. Calcular los minutos transcurridos entre el despacho 
--y la llegada. Devuelve NULL si falta una fecha o si la llegada es anterior al despacho.

CREATE OR ALTER FUNCTION dbo.FN_MinutosHastaLlegada
    (@Asignacion DATETIME2, @Llegada DATETIME2)
RETURNS DECIMAL(12,2)
AS
BEGIN
    IF @Asignacion IS NULL OR @Llegada IS NULL OR @Llegada < @Asignacion
        RETURN NULL;
    RETURN CAST(DATEDIFF_BIG(SECOND, @Asignacion, @Llegada) / 60.0 AS DECIMAL(12,2));
END;
GO
SELECT id_asignacion, id_unidad,
       dbo.FN_MinutosHastaLlegada(fecha_hora_asignacion, fecha_hora_llegada)
       AS minutos_hasta_llegada
FROM dbo.Asignacion
WHERE fecha_hora_llegada IS NOT NULL;
GO


