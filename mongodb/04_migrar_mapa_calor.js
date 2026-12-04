// Ejecutar con las escrituras de mapa_calor pausadas. Se puede repetir.
// Para otras etiquetas, VIGIA_VENTANAS_LEGADAS puede proporcionar su intervalo ISO en UTC.
{
    const nombre = db.getName();
    if (nombre !== "vigia_nosql" && !/^vigia_nosql_prueba(?:_[a-z0-9]+)*$/.test(nombre)) {
        throw new Error("Seleccione una base documental VigIA.");
    }

    const mapa = db.getCollection("mapa_calor");
    const definicion = db.getCollectionInfos({ name: "mapa_calor" })[0];
    const condiciones = definicion?.options?.validator?.$and;
    const esquema = condiciones?.[0]?.$jsonSchema;
    if (!esquema?.properties?.puntos_calor || !condiciones?.[1]?.$expr || condiciones.length !== 2) {
        throw new Error("Se requiere el validador acíclico actual de mapa_calor.");
    }

    const indiceAnterior = mapa.getIndexes().find(indice => indice.name === "uq_mapa_activo_por_zona");
    if (indiceAnterior && (
        indiceAnterior.unique !== true || indiceAnterior.partialFilterExpression?.vigente !== true ||
        !["id_zona_monitoreo", "id_zona_monitoreo,vigente"].includes(Object.keys(indiceAnterior.key).join(","))
    )) {
        throw new Error("El índice anterior tiene otra definición. Revise la colección antes de migrar.");
    }

    const texto = maxLength => ({ bsonType: "string", minLength: 1, maxLength, pattern: "\\S" });
    const etiquetas = {
        ...(nombre === "vigia_nosql_prueba_mininter" ? {
            SIMULADO_2026_12: { desde: "2026-11-28T05:00:00Z", hasta: "2026-12-02T05:00:00Z" }
        } : {}),
        ...JSON.parse(process.env.VIGIA_VENTANAS_LEGADAS || "{}")
    };
    const ventanas = mapa.distinct("ventana_tiempo", { ventana_tiempo: { $type: "string" } }).map(etiqueta => {
        if (!Object.hasOwn(etiquetas, etiqueta)) {
            throw new Error("Falta el período explícito para ventana_tiempo: " + etiqueta);
        }
        const { desde, hasta } = etiquetas[etiqueta];
        const offset = /(?:Z|[+-]\d{2}:\d{2})$/;
        if (typeof desde !== "string" || typeof hasta !== "string" || !offset.test(desde) || !offset.test(hasta) ||
            !(new Date(desde) < new Date(hasta))) {
            throw new Error("Ventana inválida para " + etiqueta + ". Indique fechas ISO con zona horaria.");
        }
        return { etiqueta, ventana: { desde: new Date(desde), hasta: new Date(hasta) } };
    });
    esquema.properties.ventana_tiempo = {
        bsonType: "object", additionalProperties: false, required: ["desde", "hasta"],
        properties: { desde: { bsonType: "date" }, hasta: { bsonType: "date" } }
    };
    esquema.properties.tipo_calculo = { bsonType: "string", enum: ["HISTORICO", "PREDICTIVO"] };
    esquema.properties.metadatos_modelo = {
        bsonType: ["object", "null"],
        additionalProperties: false,
        properties: {
            algoritmo: texto(80),
            version: texto(40),
            probabilidad_ocurrencia: { bsonType: ["int", "long", "double", "decimal"], minimum: 0, maximum: 1 },
            patrullas_sugeridas: { bsonType: "int", minimum: 0, maximum: 2147483647 }
        }
    };
    esquema.required = [...new Set([...esquema.required, "tipo_calculo", "metadatos_modelo"])];

    // Conservar la regla original (cantidad de cada punto <= total del mapa).
    const reglaActual = condiciones[1].$expr;
    const reglaCantidad = reglaActual.$and?.[0] ?? reglaActual;
    if (!reglaCantidad.$allElementsTrue) throw new Error("Regla de cantidades de mapa_calor inesperada.");
    const probabilidad = "$metadatos_modelo.probabilidad_ocurrencia";
    const menorQue = (double, decimal) => ({ $lt: [probabilidad, { $cond: [
        { $eq: [{ $type: probabilidad }, "decimal"] }, NumberDecimal(decimal), double
    ] }] });
    const nivelSegunProbabilidad = { $switch: {
        branches: [
            { case: menorQue(0.33, "0.33"), then: "Bajo" },
            { case: menorQue(0.66, "0.66"), then: "Moderado" }
        ],
        default: "Alto"
    } };
    const validator = { $and: [
        { $jsonSchema: esquema },
        { $expr: { $and: [
            reglaCantidad,
            { $lt: ["$ventana_tiempo.desde", "$ventana_tiempo.hasta"] },
            { $cond: [
                { $eq: ["$tipo_calculo", "PREDICTIVO"] },
                { $and: [
                    { $eq: [{ $type: "$metadatos_modelo" }, "object"] },
                    ...Object.keys(esquema.properties.metadatos_modelo.properties).map(campo => ({
                        $ne: [{ $type: "$metadatos_modelo." + campo }, "missing"]
                    })),
                    { $eq: ["$nivel_general", nivelSegunProbabilidad] }
                ] },
                { $eq: [{ $type: "$metadatos_modelo" }, "null"] }
            ] }
        ] } }
    ] };

    const existentesSinTipo = { tipo_calculo: { $exists: false } };
    if (mapa.findOne({ ...existentesSinTipo, metadatos_modelo: { $exists: true, $ne: null } }, { _id: 1 })) {
        throw new Error("Hay mapas sin tipo que ya contienen datos de modelo. Clasifíquelos antes de migrar.");
    }
    const actualizacion = mapa.updateMany(existentesSinTipo, {
        $set: { tipo_calculo: "HISTORICO", metadatos_modelo: null }
    }, { bypassDocumentValidation: true });
    mapa.updateMany({ tipo_calculo: "HISTORICO", metadatos_modelo: { $exists: false } },
        { $set: { metadatos_modelo: null } }, { bypassDocumentValidation: true });
    let ventanasConvertidas = 0;
    for (const { etiqueta, ventana } of ventanas) {
        ventanasConvertidas += mapa.updateMany({ ventana_tiempo: etiqueta },
            { $set: { ventana_tiempo: ventana } }, { bypassDocumentValidation: true }).modifiedCount;
    }
    // Regulariza previsiones previas que ya tengan una probabilidad en el dominio permitido.
    mapa.updateMany({ tipo_calculo: "PREDICTIVO",
        "metadatos_modelo.probabilidad_ocurrencia": { $type: "number", $gte: 0, $lte: 1 } },
        [{ $set: { nivel_general: nivelSegunProbabilidad } }], { bypassDocumentValidation: true });
    const invalido = mapa.findOne({ $nor: [validator] }, { _id: 1 });
    if (invalido) throw new Error("El documento no cumple el nuevo validador: " + invalido._id);

    const resultado = db.runCommand({ collMod: "mapa_calor", validator, validationLevel: "strict", validationAction: "error" });
    if (resultado.ok !== 1) throw new Error(EJSON.stringify(resultado));

    const nombreIndice = "uq_mapa_activo_por_zona_tipo";
    mapa.createIndex({ id_zona_monitoreo: 1, tipo_calculo: 1, vigente: 1 }, {
        name: nombreIndice, unique: true, partialFilterExpression: { vigente: true }
    });
    if (indiceAnterior) mapa.dropIndex(indiceAnterior.name);
    mapa.createIndex({ id_zona_monitoreo: 1, tipo_calculo: 1, franja_horaria: 1, "ventana_tiempo.desde": 1, "ventana_tiempo.hasta": 1 },
        { name: "ix_mapas_zona_tipo_franja_intervalo" });
    if (mapa.getIndexes().some(indice => indice.name === "ix_historial_zona_franja")) {
        mapa.dropIndex("ix_historial_zona_franja");
    }

    printjson({ base: nombre, mapas_historicos_migrados: actualizacion.modifiedCount, ventanas_convertidas: ventanasConvertidas, indice: nombreIndice });
}
