// Ejecutar en mongosh en la base piloto o en la demo limpia.
{
    if (!['vigia_nosql_prueba_mininter', 'vigia_nosql_prueba_demo'].includes(db.getName())) {
        throw new Error('Seleccione la base piloto o la demo limpia.');
    }

    // Feed público para cotejar con 03_consultar_sqlserver.sql.
    printjson(db.zonas_monitoreo.aggregate([
        { $unwind: '$incidentes_recientes' },
        { $project: { _id: 0, codigo_zona: 1, incidente: '$incidentes_recientes' } },
        { $sort: { codigo_zona: 1, 'incidente.fecha': -1 } }
    ]).toArray());

    // Total validado por zona y franja, incluyendo el mapa marcado vigente.
    printjson(db.mapa_calor.aggregate([
        { $lookup: { from: 'zonas_monitoreo', localField: 'id_zona_monitoreo', foreignField: '_id', as: 'zona' } },
        { $unwind: '$zona' },
        { $project: { _id: 0, codigo_zona: '$zona.codigo_zona', tipo_calculo: 1, ventana_tiempo: 1,
                      franja_horaria: 1, nivel_general: 1, total_incidentes: 1, vigente: 1 } },
        { $sort: { codigo_zona: 1, tipo_calculo: 1, franja_horaria: 1 } }
    ]).toArray());

    // Capturas ALPR separadas por promoción al registro relacional.
    printjson(db.alpr_eventos.aggregate([
        { $group: { _id: '$promovido', capturas: { $sum: 1 } } },
        { $sort: { _id: 1 } }
    ]).toArray());
}
