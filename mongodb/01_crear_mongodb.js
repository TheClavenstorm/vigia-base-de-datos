// VigIA | Instalación del modelo documental con mongosh.
// mongosh "mongodb://127.0.0.1:27017/vigia_nosql" --file vigia_nosql-aciclico.js
{
    const nombre = db.getName();
    if (nombre !== "vigia_nosql" && !/^vigia_nosql_prueba(?:_[a-z0-9]+)*$/.test(nombre)) {
        throw new Error("Seleccione vigia_nosql o vigia_nosql_prueba en la URI.");
    }

    if (db.getCollectionInfos({ name: "feed_zona" }).length) {
        throw new Error("Base del modelo anterior detectada. Use una base nueva o migre los datos antes de instalar.");
    }

    const zonasExistentes = db.getCollectionInfos({ name: "zonas_monitoreo" });
    const esquemaExistente = zonasExistentes[0]?.options?.validator?.$and?.[0]?.$jsonSchema;
    if (esquemaExistente?.properties?.id_mapa_calor_vigente) {
        throw new Error("Modelo anterior detectado. Migre sus datos e índices antes de instalar en esa base.");
    }
    const mapaExistente = db.getCollectionInfos({ name: "mapa_calor" })[0];
    if (mapaExistente && (
        mapaExistente.options?.validator?.$and?.[0]?.$jsonSchema?.properties?.ventana_tiempo?.bsonType !== "object" ||
        db.mapa_calor.getIndexes().some(indice => indice.name === "uq_mapa_activo_por_zona")
    )) {
        throw new Error("Ejecute 04_migrar_mapa_calor.js antes de instalar sobre la base existente.");
    }

    const entero = (minimum = 0, maximum = 2147483647) => ({ bsonType: "int", minimum, maximum });
    const numero = (minimum, maximum) => ({
        bsonType: ["int", "long", "double", "decimal"], minimum, maximum
    });
    const texto = (maxLength) => ({ bsonType: "string", minLength: 1, maxLength, pattern: "\\S" });
    const objeto = (properties) => ({
        bsonType: "object", additionalProperties: false, required: Object.keys(properties), properties
    });
    const arreglo = (items, maxItems, minItems = 0) => ({
        bsonType: "array", items, maxItems, minItems
    });
    const opciones = (...valores) => ({ bsonType: "string", enum: valores });
    const id = entero(1);
    const idNullable = { anyOf: [id, { bsonType: "null" }] };
    const oid = { bsonType: "objectId" };
    const oidNullable = { bsonType: ["objectId", "null"] };
    const fecha = { bsonType: "date" };
    const bool = { bsonType: "bool" };
    const nivel = opciones("Bajo", "Moderado", "Alto");
    const metadatosModelo = {
        bsonType: ["object", "null"],
        additionalProperties: false,
        properties: {
            algoritmo: texto(80),
            version: texto(40),
            probabilidad_ocurrencia: numero(0, 1),
            patrullas_sugeridas: entero()
        }
    };
    const punto = objeto({
        type: opciones("Point"),
        coordinates: {
            bsonType: "array", minItems: 2, maxItems: 2,
            items: [numero(-180, 180), numero(-90, 90)],
            additionalItems: false
        }
    });
    const segundo = 1000;
    const hora = 60 * 60 * segundo;
    const dia = 24 * hora;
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

    const esquemas = {
        alpr_eventos: objeto({
            _id: oid,
            id_zona_monitoreo: oid,
            id_evidencia_meta: oidNullable,
            id_camara_alpr: id,
            id_lectura_alpr: idNullable,
            id_vehiculo: idNullable,
            placa_ocr: texto(40),
            nivel_confianza: numero(0, 100),
            candidatos: arreglo(objeto({ placa: texto(40), confianza: numero(0, 100) }), 5),
            imagen: objeto({
                objeto: texto(255),
                ancho: entero(1),
                alto: entero(1),
                bbox: { bsonType: "array", items: entero(), minItems: 4, maxItems: 4 },
                atributos_estimados: { bsonType: "object" }
            }),
            ubicacion: punto,
            procesamiento: objeto({ version_software: texto(80), latencia_ms: entero() }),
            promovido: bool,
            capturado_en: fecha
        }),
        evidencia_metadatos: objeto({
            _id: oid,
            id_zona_monitoreo: oid,
            id_evidencia: idNullable,
            tipo_archivo: opciones("Foto", "Video"),
            hash_sha256: { bsonType: "string", pattern: "^[A-Fa-f0-9]{64}$", minLength: 64, maxLength: 64 },
            captura: objeto({
                dispositivo: texto(120),
                sistema: texto(120),
                ancho: entero(1),
                alto: entero(1),
                duracion_s: { anyOf: [numero(0, Number.MAX_SAFE_INTEGER), { bsonType: "null" }] },
                tamano_bytes: { bsonType: ["int", "long"], minimum: 1 },
                tomada_en: fecha,
                ubicacion: punto
            }),
            moderacion: objeto({
                etiquetas: { bsonType: "array", items: texto(80), uniqueItems: true },
                rostros_difuminados: bool,
                placas_difuminadas: bool,
                puntaje_sensibilidad: numero(0, 1)
            }),
            registrado_en: fecha
        }),
        telemetria_gps: objeto({
            _id: oid,
            id_zona_monitoreo: oid,
            id_unidad: id,
            id_oficial: id,
            inicio: fecha,
            fin: fecha,
            total_puntos: entero(1, 720),
            posiciones: arreglo(objeto({
                ts: fecha,
                loc: punto,
                velocidad_kmh: numero(0, Number.MAX_SAFE_INTEGER),
                precision_m: numero(0, Number.MAX_SAFE_INTEGER),
                bateria_pct: numero(0, 100)
            }), 720, 1),
            expira_en: fecha
        }),
        mapa_calor: objeto({
            _id: oid,
            id_zona_monitoreo: oid,
            tipo_calculo: opciones("HISTORICO", "PREDICTIVO"),
            metadatos_modelo: metadatosModelo,
            ventana_tiempo: objeto({ desde: fecha, hasta: fecha }),
            franja_horaria: opciones("MADRUGADA", "MANANA", "TARDE", "NOCHE"),
            nivel_general: nivel,
            total_incidentes: entero(),
            puntos_calor: { bsonType: "array", items: objeto({
                ubicacion: punto,
                intensidad: numero(0, 1),
                cantidad: entero(1),
                categoria_predominante: texto(80)
            }) },
            vigente: bool,
            actualizado_en: fecha
        }),
        zonas_monitoreo: objeto({
            _id: oid,
            codigo_zona: id,
            distrito: texto(60),
            nombre_sector: texto(100),
            nivel_riesgo_actual: { anyOf: [nivel, { bsonType: "null" }] },
            incidentes_recientes: arreglo(objeto({
                id_incidente: id,
                codigo_referencia: texto(20),
                tipo_incidente: texto(40),
                resumen_publico: texto(500),
                fecha,
                ubicacion_aprox: punto,
                fotos_publicas: { bsonType: "array", uniqueItems: true, items: {
                    bsonType: "string", maxLength: 255, pattern: "^https://[^\\s]+$"
                } }
            }), 20),
            actualizado_en: fecha
        })
    };

    // Los filtros de tipo también se aplican antes de evaluar operaciones aritméticas.
    const validarSi = (condicion, expresion) => ({ $cond: [condicion, expresion, false] });
    const esFecha = (campo) => ({ $eq: [{ $type: campo }, "date"] });
    const bbox = { $cond: [{ $isArray: "$imagen.bbox" }, "$imagen.bbox", []] };
    const bboxEnImagen = (eje, longitud, limite) => ({
        $lte: [{ $add: [{ $arrayElemAt: [bbox, eje] }, { $arrayElemAt: [bbox, longitud] }] }, limite]
    });
    const bboxNumerico = { $and: [
        { $eq: [{ $size: bbox }, 4] },
        { $allElementsTrue: [{ $map: { input: bbox, as: "c", in: { $isNumber: "$$c" } } }] }
    ] };
    const posiciones = { $cond: [{ $isArray: "$posiciones" }, "$posiciones", []] };
    const recientes = { $cond: [{ $isArray: "$incidentes_recientes" }, "$incidentes_recientes", []] };
    const idsIncidentes = { $map: { input: recientes, as: "i", in: "$$i.id_incidente" } };
    const puntos = { $cond: [{ $isArray: "$puntos_calor" }, "$puntos_calor", []] };

    const reglas = {
        alpr_eventos: { $and: [
            { $eq: ["$promovido", { $eq: [{ $type: "$id_lectura_alpr" }, "int"] }] },
            validarSi(bboxNumerico, { $and: [
                { $gt: [{ $arrayElemAt: [bbox, 2] }, 0] },
                { $gt: [{ $arrayElemAt: [bbox, 3] }, 0] },
                bboxEnImagen(0, 2, "$imagen.ancho"),
                bboxEnImagen(1, 3, "$imagen.alto")
            ] })
        ] },
        evidencia_metadatos: { $and: [
            { $lte: ["$captura.tomada_en", "$registrado_en"] },
            { $cond: [
                { $eq: ["$tipo_archivo", "Foto"] },
                { $eq: ["$captura.duracion_s", null] },
                { $and: [{ $isNumber: "$captura.duracion_s" }, { $gt: ["$captura.duracion_s", 0] }] }
            ] }
        ] },
        telemetria_gps: validarSi({ $and: [esFecha("$inicio"), esFecha("$fin")] }, { $and: [
            { $eq: ["$fin", { $add: ["$inicio", hora] }] },
            { $eq: ["$expira_en", { $add: ["$fin", 180 * dia] }] },
            { $eq: ["$total_puntos", { $size: posiciones }] },
            { $allElementsTrue: [{ $map: { input: posiciones, as: "p", in: {
                $and: [{ $gte: ["$$p.ts", "$inicio"] }, { $lt: ["$$p.ts", "$fin"] }]
            } } }] }
        ] }),
        mapa_calor: { $and: [
            { $allElementsTrue: [{ $map: { input: puntos, as: "p", in: { $lte: ["$$p.cantidad", "$total_incidentes"] } } }] },
            { $lt: ["$ventana_tiempo.desde", "$ventana_tiempo.hasta"] },
            { $cond: [
                { $eq: ["$tipo_calculo", "PREDICTIVO"] },
                { $and: [
                    { $eq: [{ $type: "$metadatos_modelo" }, "object"] },
                    ...Object.keys(metadatosModelo.properties).map(campo => ({
                        $ne: [{ $type: "$metadatos_modelo." + campo }, "missing"]
                    })),
                    { $eq: ["$nivel_general", nivelSegunProbabilidad] }
                ] },
                { $eq: [{ $type: "$metadatos_modelo" }, "null"] }
            ] }
        ] },
        zonas_monitoreo: { $and: [
            { $eq: [{ $size: recientes }, { $size: { $setUnion: [idsIncidentes, []] } }] },
            { $allElementsTrue: [{ $map: { input: recientes, as: "i", in: { $lte: ["$$i.fecha", "$actualizado_en"] } } }] }
        ] }
    };

    const indices = {
        alpr_eventos: [
            [{ capturado_en: 1 }, { name: "ttl_capturas_90_dias", expireAfterSeconds: 90 * dia / segundo }],
            [{ id_camara_alpr: 1, capturado_en: -1 }, { name: "ix_camara_fecha" }],
            [{ id_zona_monitoreo: 1, capturado_en: -1 }, { name: "ix_alpr_zona_fecha" }],
            [{ id_evidencia_meta: 1 }, {
                name: "uq_evento_evidencia_meta", unique: true,
                partialFilterExpression: { id_evidencia_meta: { $type: "objectId" } }
            }]
        ],
        evidencia_metadatos: [
            [{ id_evidencia: 1 }, {
                name: "uq_evidencia_sql", unique: true,
                partialFilterExpression: { id_evidencia: { $type: "int" } }
            }],
            [{ id_zona_monitoreo: 1, registrado_en: -1 }, { name: "ix_evidencia_zona_fecha" }]
        ],
        telemetria_gps: [
            [{ expira_en: 1 }, { name: "ttl_gps_expira_en", expireAfterSeconds: 0 }],
            [{ id_unidad: 1, inicio: -1, id_oficial: 1, id_zona_monitoreo: 1 }, {
                name: "uq_unidad_inicio_oficial_zona", unique: true
            }],
            [{ id_zona_monitoreo: 1, inicio: -1 }, { name: "ix_gps_zona_inicio" }]
        ],
        mapa_calor: [
            [{ id_zona_monitoreo: 1, tipo_calculo: 1, vigente: 1 }, {
                name: "uq_mapa_activo_por_zona_tipo", unique: true, partialFilterExpression: { vigente: true }
            }],
            [{ id_zona_monitoreo: 1, tipo_calculo: 1, franja_horaria: 1, "ventana_tiempo.desde": 1, "ventana_tiempo.hasta": 1 }, {
                name: "ix_mapas_zona_tipo_franja_intervalo"
            }]
        ],
        zonas_monitoreo: [
            [{ codigo_zona: 1 }, { name: "uq_codigo_zona", unique: true }]
        ]
    };

    for (const [coleccion, esquema] of Object.entries(esquemas)) {
        const opcionesValidacion = {
            validator: { $and: [{ $jsonSchema: esquema }, { $expr: reglas[coleccion] }] },
            validationLevel: "strict",
            validationAction: "error"
        };
        const existe = db.getCollectionInfos({ name: coleccion }).length > 0;
        const resultado = existe
            ? db.runCommand({ collMod: coleccion, ...opcionesValidacion })
            : db.createCollection(coleccion, opcionesValidacion);
        if (resultado.ok !== 1) throw new Error(EJSON.stringify(resultado));
        const datos = db.getCollection(coleccion);
        for (const [clave, opcionesIndice] of indices[coleccion]) {
            datos.createIndex(clave, opcionesIndice);
        }
        print(coleccion + " | strict/error | índices: " + datos.getIndexes().length);
    }
}
