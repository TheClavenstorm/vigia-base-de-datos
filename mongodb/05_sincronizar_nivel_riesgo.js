// Ejecutar tras publicar, revocar o vencer un pronóstico. VIGIA_CORTE_UTC permite reproducir un corte de prueba.
{
    const nombre = db.getName();
    if (nombre !== "vigia_nosql" && !/^vigia_nosql_prueba(?:_[a-z0-9]+)*$/.test(nombre)) {
        throw new Error("Seleccione una base documental VigIA.");
    }

    const fechaCorte = process.env.VIGIA_CORTE_UTC ? new Date(process.env.VIGIA_CORTE_UTC) : new Date();
    if (Number.isNaN(fechaCorte.getTime())) throw new Error("VIGIA_CORTE_UTC no es una fecha válida.");
    const zonas = db.zonas_monitoreo.aggregate([
        { $lookup: {
            from: "mapa_calor",
            localField: "_id",
            foreignField: "id_zona_monitoreo",
            pipeline: [
                { $match: { vigente: true, $or: [
                    { tipo_calculo: "HISTORICO" },
                    { tipo_calculo: "PREDICTIVO",
                      "ventana_tiempo.desde": { $lte: fechaCorte }, "ventana_tiempo.hasta": { $gt: fechaCorte } }
                ] } },
                { $set: { prioridad: { $cond: [{ $eq: ["$tipo_calculo", "PREDICTIVO"] }, 1, 0] } } },
                { $sort: { prioridad: -1 } },
                { $limit: 1 },
                { $project: { nivel_general: 1 } }
            ],
            as: "fuente"
        } },
        { $project: { nivel: { $ifNull: [{ $first: "$fuente.nivel_general" }, null] } } }
    ]).toArray();
    if (zonas.length) {
        const resultado = db.zonas_monitoreo.bulkWrite(zonas.map(zona => ({
            updateOne: { filter: { _id: zona._id, nivel_riesgo_actual: { $ne: zona.nivel } },
                         update: { $set: { nivel_riesgo_actual: zona.nivel } } }
        })));
        printjson({ fechaCorte, zonas_modificadas: resultado.modifiedCount });
    }
}
