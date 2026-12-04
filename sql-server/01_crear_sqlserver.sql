-- VigIA: revisión acotada de opcion3.sql para SQL Server.
-- DDL de creación para una base seleccionada. Todas las marcas de tiempo se interpretan en UTC.
-- Las predicciones de riesgo se almacenan en MongoDB. Zona_Riesgo conserva la clasificación operativa.
-- Vehiculo mantiene vigilancia vigente. La reincidencia se calcula desde Incidente_Vehiculo.
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
GO

CREATE TABLE dbo.Usuario (
    id_usuario        INT IDENTITY(1,1) NOT NULL,
    dni               CHAR(8)           NOT NULL,
    nombres           VARCHAR(100)      NOT NULL,
    apellidos         VARCHAR(100)      NOT NULL,
    telefono          CHAR(9)           NULL,
    correo            VARCHAR(100)      NOT NULL,
    contrasena        VARCHAR(255)      NOT NULL,
    tipo_usuario      VARCHAR(20)       NOT NULL,
    estado_cuenta     VARCHAR(20)       NOT NULL DEFAULT 'Activo',
    intentos_fallidos TINYINT           NOT NULL DEFAULT 0,
    PRIMARY KEY (id_usuario),
    CONSTRAINT UQ_Usuario_dni    UNIQUE (dni),
    CONSTRAINT UQ_Usuario_correo UNIQUE (correo),
    CONSTRAINT CK_Usuario_Dni CHECK (LEN(dni) = 8 AND dni COLLATE Latin1_General_100_BIN2 NOT LIKE '%[^0-9]%'),
    CONSTRAINT CK_Usuario_Telefono CHECK (telefono IS NULL OR (telefono LIKE '9%' AND LEN(telefono) = 9 AND telefono COLLATE Latin1_General_100_BIN2 NOT LIKE '%[^0-9]%')),
    CONSTRAINT CK_Usuario_Nombres CHECK (LEN(LTRIM(RTRIM(nombres))) > 0 AND LEN(LTRIM(RTRIM(apellidos))) > 0),
    CONSTRAINT CK_Usuario_Correo CHECK (correo LIKE '%_@_%._%' AND correo NOT LIKE '%@%@%' AND correo NOT LIKE '% %' AND CHARINDEX(CHAR(9), correo) = 0 AND CHARINDEX(CHAR(10), correo) = 0 AND CHARINDEX(CHAR(13), correo) = 0),
    CONSTRAINT CK_Usuario_Hash CHECK (contrasena COLLATE Latin1_General_100_BIN2 LIKE '$argon2id$%$%$%$%' OR (DATALENGTH(contrasena) = 60 AND contrasena COLLATE Latin1_General_100_BIN2 LIKE '$2[aby]$[0-9][0-9]$%')),
    CONSTRAINT CK_Usuario_Rol CHECK (tipo_usuario IN ('Ciudadano', 'Operador', 'Oficial', 'Administrador')),
    CONSTRAINT CK_Usuario_EstadoIntentos CHECK ((estado_cuenta = 'Activo' AND intentos_fallidos BETWEEN 0 AND 4) OR (estado_cuenta = 'Bloqueado' AND intentos_fallidos = 5) OR (estado_cuenta = 'Inactivo' AND intentos_fallidos BETWEEN 0 AND 5))
);

CREATE TABLE dbo.Ciudadano (
    id_ciudadano           INT IDENTITY(1,1) NOT NULL,
    id_usuario             INT               NOT NULL,
    es_anonimo_por_defecto BIT               NOT NULL DEFAULT 0,
    recibir_notificaciones BIT               NOT NULL DEFAULT 1,
    PRIMARY KEY (id_ciudadano),
    CONSTRAINT UQ_Ciudadano_usuario UNIQUE (id_usuario),
    CONSTRAINT FK_Ciudadano_Usuario FOREIGN KEY (id_usuario) REFERENCES dbo.Usuario(id_usuario)
);

CREATE TABLE dbo.Operador (
    id_operador     INT IDENTITY(1,1) NOT NULL,
    id_usuario      INT               NOT NULL,
    codigo_operador VARCHAR(20)       NOT NULL,
    PRIMARY KEY (id_operador),
    CONSTRAINT UQ_Operador_usuario UNIQUE (id_usuario),
    CONSTRAINT UQ_Operador_codigo  UNIQUE (codigo_operador),
    CONSTRAINT FK_Operador_Usuario FOREIGN KEY (id_usuario) REFERENCES dbo.Usuario(id_usuario),
    CONSTRAINT CK_Operador_Codigo CHECK (LEN(LTRIM(RTRIM(codigo_operador))) > 0)
);

CREATE TABLE dbo.Unidad_Serenazgo (
    id_unidad        INT IDENTITY(1,1) NOT NULL,
    codigo_vehiculo  VARCHAR(20)       NOT NULL,
    placa            VARCHAR(10)       NULL,
    tipo_unidad      VARCHAR(30)       NOT NULL,
    estado_operativo VARCHAR(20)       NOT NULL DEFAULT 'Disponible',
    latitud_actual   DECIMAL(9,6)      NULL,
    longitud_actual  DECIMAL(9,6)      NULL,
    PRIMARY KEY (id_unidad),
    CONSTRAINT UQ_Unidad_codigo UNIQUE (codigo_vehiculo),
    CONSTRAINT CK_Unidad_Serenazgo_Codigo CHECK (LEN(LTRIM(RTRIM(codigo_vehiculo))) > 0),
    CONSTRAINT CK_Unidad_Serenazgo_Placa CHECK (placa IS NULL OR (LEN(placa) BETWEEN 4 AND 10 AND DATALENGTH(placa) = LEN(placa) AND placa COLLATE Latin1_General_100_BIN2 NOT LIKE '%[^A-Z0-9]%')),
    CONSTRAINT CK_Unidad_Serenazgo_Tipo CHECK (tipo_unidad IN ('Automovil', 'Camioneta', 'Motocicleta', 'Bicicleta', 'Otro')),
    CONSTRAINT CK_Unidad_Serenazgo_Estado CHECK (estado_operativo IN ('Disponible', 'En Atencion', 'Mantenimiento', 'Fuera de Servicio')),
    CONSTRAINT CK_Unidad_Serenazgo_GPS CHECK ((latitud_actual IS NULL AND longitud_actual IS NULL) OR (latitud_actual IS NOT NULL AND longitud_actual IS NOT NULL AND latitud_actual BETWEEN -90 AND 90 AND longitud_actual BETWEEN -180 AND 180))
);

CREATE TABLE dbo.Oficial_Serenazgo (
    id_oficial            INT IDENTITY(1,1) NOT NULL,
    id_usuario            INT               NOT NULL,
    id_unidad             INT               NULL,
    numero_placa_efectivo VARCHAR(20)       NOT NULL,
    estado_disponibilidad VARCHAR(20)       NOT NULL DEFAULT 'Disponible',
    PRIMARY KEY (id_oficial),
    CONSTRAINT UQ_Oficial_usuario UNIQUE (id_usuario),
    CONSTRAINT UQ_Oficial_placa   UNIQUE (numero_placa_efectivo),
    CONSTRAINT FK_Oficial_Usuario FOREIGN KEY (id_usuario) REFERENCES dbo.Usuario(id_usuario),
    CONSTRAINT FK_Oficial_Unidad  FOREIGN KEY (id_unidad)  REFERENCES dbo.Unidad_Serenazgo(id_unidad),
    CONSTRAINT CK_Oficial_Serenazgo_Placa CHECK (LEN(LTRIM(RTRIM(numero_placa_efectivo))) > 0),
    CONSTRAINT CK_Oficial_Serenazgo_Disponibilidad CHECK (estado_disponibilidad IN ('Disponible', 'Patrullaje', 'En Atencion', 'Fuera de Servicio'))
);

CREATE TABLE dbo.Administrador (
    id_administrador INT IDENTITY(1,1) NOT NULL,
    id_usuario       INT               NOT NULL,
    nivel_permisos   VARCHAR(20)       NOT NULL,
    PRIMARY KEY (id_administrador),
    CONSTRAINT UQ_Administrador_usuario UNIQUE (id_usuario),
    CONSTRAINT FK_Administrador_Usuario FOREIGN KEY (id_usuario) REFERENCES dbo.Usuario(id_usuario),
    CONSTRAINT CK_Administrador_Permisos CHECK (nivel_permisos IN ('Gestion', 'Total'))
);

CREATE TABLE dbo.Zona_Riesgo (
    id_zona              INT IDENTITY(1,1) NOT NULL,
    distrito             VARCHAR(60)       NOT NULL,
    nombre_sector        VARCHAR(100)      NOT NULL,
    nivel_peligrosidad   VARCHAR(20)       NOT NULL,
    poligono_coordenadas VARCHAR(MAX)      NOT NULL,
    PRIMARY KEY (id_zona),
    CONSTRAINT UQ_Zona_DistritoSector UNIQUE (distrito, nombre_sector),
    CONSTRAINT CK_Zona_Riesgo_Datos CHECK (LEN(LTRIM(RTRIM(distrito))) > 0 AND LEN(LTRIM(RTRIM(nombre_sector))) > 0 AND LEN(LTRIM(RTRIM(poligono_coordenadas))) > 0),
    CONSTRAINT CK_Zona_Riesgo_Peligrosidad CHECK (nivel_peligrosidad IN ('Baja', 'Media', 'Alta', 'Critica'))
);

CREATE TABLE dbo.Vehiculo (
    id_vehiculo     INT IDENTITY(1,1) NOT NULL,
    placa           VARCHAR(10)       NOT NULL,
    marca           VARCHAR(40)       NULL,
    modelo          VARCHAR(40)       NULL,
    color           VARCHAR(30)       NULL,
    estado_vehiculo VARCHAR(20) NOT NULL DEFAULT 'SinRegistro',
    fecha_registro  DATETIME2(0)      NOT NULL,
    en_vigilancia BIT NOT NULL DEFAULT 0,
    fecha_inicio_vigilancia DATETIME2(0) NULL,
    PRIMARY KEY (id_vehiculo),
    CONSTRAINT UQ_Vehiculo_placa UNIQUE (placa),
    CONSTRAINT CK_Vehiculo_Placa CHECK (LEN(placa) BETWEEN 4 AND 10 AND DATALENGTH(placa) = LEN(placa) AND placa COLLATE Latin1_General_100_BIN2 NOT LIKE '%[^A-Z0-9]%'),
    CONSTRAINT CK_Vehiculo_Descriptores CHECK ((marca IS NULL OR (LEN(LTRIM(RTRIM(marca))) > 0)) AND (modelo IS NULL OR (LEN(LTRIM(RTRIM(modelo))) > 0)) AND (color IS NULL OR (LEN(LTRIM(RTRIM(color))) > 0))),
    CONSTRAINT CK_Vehiculo_Estado CHECK (estado_vehiculo IN ('SinRegistro', 'Robado', 'Recuperado')),
    CONSTRAINT CK_Vehiculo_Vigilancia CHECK ((en_vigilancia = 0 AND fecha_inicio_vigilancia IS NULL) OR (en_vigilancia = 1 AND fecha_inicio_vigilancia IS NOT NULL AND fecha_inicio_vigilancia >= fecha_registro))
);

CREATE TABLE dbo.Camara_ALPR (
    id_camara_alpr       INT IDENTITY(1,1) NOT NULL,
    id_zona              INT               NOT NULL,
    codigo_camara        VARCHAR(20)       NOT NULL,
    latitud              DECIMAL(9,6)      NOT NULL,
    longitud             DECIMAL(9,6)      NOT NULL,
    ubicacion_referencia VARCHAR(150)      NOT NULL,
    estado_camara        VARCHAR(20)       NOT NULL DEFAULT 'Activa',
    PRIMARY KEY (id_camara_alpr),
    CONSTRAINT UQ_Camara_codigo UNIQUE (codigo_camara),
    CONSTRAINT FK_Camara_Zona   FOREIGN KEY (id_zona) REFERENCES dbo.Zona_Riesgo(id_zona),
    CONSTRAINT CK_Camara_ALPR_Datos CHECK (LEN(LTRIM(RTRIM(codigo_camara))) > 0 AND LEN(LTRIM(RTRIM(ubicacion_referencia))) > 0),
    CONSTRAINT CK_Camara_ALPR_GPS CHECK (latitud BETWEEN -90 AND 90 AND longitud BETWEEN -180 AND 180),
    CONSTRAINT CK_Camara_ALPR_Estado CHECK (estado_camara IN ('Activa', 'Inactiva', 'Mantenimiento'))
);

CREATE TABLE dbo.Incidente (
    id_incidente            INT IDENTITY(1,1) NOT NULL,
    id_zona                 INT               NOT NULL,
    id_operador_verificador INT               NULL,
    codigo_referencia       VARCHAR(20)       NOT NULL,
    origen_alerta           VARCHAR(20)       NOT NULL DEFAULT 'ReporteVecinal',
    tipo_incidente          VARCHAR(50)       NOT NULL,
    nivel_urgencia          VARCHAR(20)       NOT NULL,
    latitud                 DECIMAL(9,6)      NOT NULL,
    longitud                DECIMAL(9,6)      NOT NULL,
    direccion_referencia    VARCHAR(200)      NULL,
    descripcion             VARCHAR(MAX)      NULL,
    estado_incidente        VARCHAR(25)       NOT NULL DEFAULT 'Pendiente',
    esta_validado_oficial   BIT               NOT NULL DEFAULT 0,
    fecha_hora_creacion     DATETIME2(0)      NOT NULL,
    fecha_hora_cierre DATETIME2(0) NULL,
    PRIMARY KEY (id_incidente),
    CONSTRAINT UQ_Incidente_codigo    UNIQUE (codigo_referencia),
    CONSTRAINT FK_Incidente_Zona      FOREIGN KEY (id_zona)                 REFERENCES dbo.Zona_Riesgo(id_zona),
    CONSTRAINT FK_Incidente_Operador  FOREIGN KEY (id_operador_verificador) REFERENCES dbo.Operador(id_operador),
    CONSTRAINT CK_Incidente_Codigo CHECK (LEN(LTRIM(RTRIM(codigo_referencia))) > 0),
    CONSTRAINT CK_Incidente_Origen CHECK (origen_alerta IN ('ReporteVecinal', 'BotonPanico', 'ALPR', 'Manual')),
    CONSTRAINT CK_Incidente_Tipo CHECK (tipo_incidente IN ('Robo', 'Hurto', 'Violencia', 'Sospecha', 'VehiculoRobado', 'EmergenciaMedica', 'Incendio', 'Otro')),
    CONSTRAINT CK_Incidente_Urgencia CHECK (nivel_urgencia IN ('Baja', 'Media', 'Alta', 'Critica')),
    CONSTRAINT CK_Incidente_GPS CHECK (latitud BETWEEN -90 AND 90 AND longitud BETWEEN -180 AND 180),
    CONSTRAINT CK_Incidente_Textos CHECK ((direccion_referencia IS NULL OR (LEN(LTRIM(RTRIM(direccion_referencia))) > 0)) AND (descripcion IS NULL OR (LEN(LTRIM(RTRIM(descripcion))) > 0))),
    CONSTRAINT CK_Incidente_Estado CHECK (estado_incidente IN ('Pendiente', 'Confirmado', 'En Atencion', 'Cerrado', 'Descartado')),
    CONSTRAINT CK_Incidente_Validacion CHECK ((esta_validado_oficial = 0 OR id_operador_verificador IS NOT NULL) AND (estado_incidente NOT IN ('Confirmado', 'En Atencion', 'Cerrado') OR esta_validado_oficial = 1)),
    CONSTRAINT CK_Incidente_Cierre CHECK ((estado_incidente = 'Cerrado' AND fecha_hora_cierre IS NOT NULL AND fecha_hora_cierre >= fecha_hora_creacion) OR (estado_incidente <> 'Cerrado' AND fecha_hora_cierre IS NULL))
);

CREATE TABLE dbo.Reporte (
    id_reporte INT IDENTITY(1,1) NOT NULL,
    id_ciudadano INT NOT NULL,
    id_incidente INT NULL,
    es_anonimo BIT NOT NULL DEFAULT 0,
    canal_reporte VARCHAR(20) NOT NULL DEFAULT 'ReporteVecinal',
    descripcion VARCHAR(MAX) NULL,
    latitud DECIMAL(9,6) NOT NULL,
    longitud DECIMAL(9,6) NOT NULL,
    fecha_hora_reporte DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    PRIMARY KEY (id_reporte),
    CONSTRAINT FK_Reporte_Ciudadano FOREIGN KEY (id_ciudadano) REFERENCES dbo.Ciudadano(id_ciudadano),
    CONSTRAINT FK_Reporte_Incidente FOREIGN KEY (id_incidente) REFERENCES dbo.Incidente(id_incidente),
    CONSTRAINT CK_Reporte_Canal CHECK (canal_reporte IN ('ReporteVecinal', 'BotonPanico')),
    CONSTRAINT CK_Reporte_Descripcion CHECK ((canal_reporte = 'BotonPanico' AND descripcion IS NULL) OR (descripcion IS NOT NULL AND LEN(LTRIM(RTRIM(descripcion))) > 0)),
    CONSTRAINT CK_Reporte_GPS CHECK (latitud BETWEEN -90 AND 90 AND longitud BETWEEN -180 AND 180)
);

CREATE TABLE dbo.Incidente_Vehiculo (
    id_incidente INT NOT NULL,
    id_vehiculo INT NOT NULL,
    PRIMARY KEY (id_incidente, id_vehiculo),
    CONSTRAINT FK_Incidente_Vehiculo_Incidente FOREIGN KEY (id_incidente) REFERENCES dbo.Incidente(id_incidente),
    CONSTRAINT FK_Incidente_Vehiculo_Vehiculo FOREIGN KEY (id_vehiculo) REFERENCES dbo.Vehiculo(id_vehiculo)
);

CREATE TABLE dbo.Lectura_ALPR (
    id_lectura_alpr INT IDENTITY(1,1) NOT NULL,
    id_camara_alpr INT NOT NULL,
    id_vehiculo INT NULL,
    id_incidente INT NULL,
    placa_ocr NVARCHAR(40) NOT NULL,
    nivel_confianza DECIMAL(5,2) NOT NULL,
    estado_validacion VARCHAR(20) NOT NULL DEFAULT 'Pendiente',
    fecha_hora_lectura DATETIME2(0) NOT NULL,
    id_operador_validador INT NULL,
    fecha_hora_validacion DATETIME2(0) NULL,
    PRIMARY KEY (id_lectura_alpr),
    CONSTRAINT FK_Lectura_ALPR_Camara FOREIGN KEY (id_camara_alpr) REFERENCES dbo.Camara_ALPR(id_camara_alpr),
    CONSTRAINT FK_Lectura_ALPR_Vehiculo FOREIGN KEY (id_vehiculo) REFERENCES dbo.Vehiculo(id_vehiculo),
    CONSTRAINT FK_Lectura_ALPR_Incidente FOREIGN KEY (id_incidente) REFERENCES dbo.Incidente(id_incidente),
    CONSTRAINT FK_Lectura_ALPR_Operador FOREIGN KEY (id_operador_validador) REFERENCES dbo.Operador(id_operador),
    CONSTRAINT CK_Lectura_ALPR_OCR CHECK (LEN(LTRIM(RTRIM(placa_ocr))) > 0),
    CONSTRAINT CK_Lectura_ALPR_Confianza CHECK (nivel_confianza BETWEEN 0 AND 100),
    CONSTRAINT CK_Lectura_ALPR_Estado CHECK (estado_validacion IN ('Pendiente', 'Validada', 'Rechazada')),
    CONSTRAINT CK_Lectura_ALPR_Validacion CHECK ((estado_validacion = 'Pendiente' AND id_operador_validador IS NULL AND fecha_hora_validacion IS NULL) OR (estado_validacion <> 'Pendiente' AND id_operador_validador IS NOT NULL AND fecha_hora_validacion IS NOT NULL AND fecha_hora_validacion >= fecha_hora_lectura)),
    CONSTRAINT CK_Lectura_ALPR_Asociacion CHECK ((estado_validacion <> 'Validada' OR id_vehiculo IS NOT NULL) AND (id_incidente IS NULL OR estado_validacion = 'Validada')),
    CONSTRAINT FK_Lectura_ALPR_IncidenteVehiculo FOREIGN KEY (id_incidente, id_vehiculo) REFERENCES dbo.Incidente_Vehiculo(id_incidente, id_vehiculo)
);

CREATE TABLE dbo.Evidencia (
    id_evidencia      INT IDENTITY(1,1) NOT NULL,
    id_incidente INT NULL,
    tipo_archivo      VARCHAR(20)       NOT NULL,
    etapa_registro    VARCHAR(20)       NOT NULL DEFAULT 'Reporte',
    url_archivo       VARCHAR(255)      NOT NULL,
    fecha_hora_subida DATETIME2(0)      NOT NULL,
    id_reporte INT NULL,
    estado_aprobacion VARCHAR(20) NOT NULL DEFAULT 'Pendiente',
    url_publica VARCHAR(255) NULL,
    id_operador_moderador INT NULL,
    fecha_hora_moderacion DATETIME2(0) NULL,
    PRIMARY KEY (id_evidencia),
    CONSTRAINT FK_Evidencia_Incidente FOREIGN KEY (id_incidente) REFERENCES dbo.Incidente(id_incidente),
    CONSTRAINT FK_Evidencia_Reporte FOREIGN KEY (id_reporte) REFERENCES dbo.Reporte(id_reporte),
    CONSTRAINT FK_Evidencia_Moderador FOREIGN KEY (id_operador_moderador) REFERENCES dbo.Operador(id_operador),
    CONSTRAINT CK_Evidencia_Origen CHECK ((id_incidente IS NOT NULL AND id_reporte IS NULL) OR (id_incidente IS NULL AND id_reporte IS NOT NULL)),
    CONSTRAINT CK_Evidencia_Tipo CHECK (tipo_archivo IN ('Foto', 'Video')),
    CONSTRAINT CK_Evidencia_Etapa CHECK (etapa_registro IN ('Reporte', 'Validacion', 'Cierre')),
    CONSTRAINT CK_Evidencia_Original CHECK (LEN(LTRIM(RTRIM(url_archivo))) > 0),
    CONSTRAINT CK_Evidencia_EstadoAprobacion CHECK (estado_aprobacion IN ('Pendiente', 'Aprobada', 'Rechazada')),
    CONSTRAINT CK_Evidencia_Moderacion CHECK ((estado_aprobacion = 'Pendiente' AND id_operador_moderador IS NULL AND fecha_hora_moderacion IS NULL) OR (estado_aprobacion <> 'Pendiente' AND id_operador_moderador IS NOT NULL AND fecha_hora_moderacion IS NOT NULL AND fecha_hora_moderacion >= fecha_hora_subida)),
    CONSTRAINT CK_Evidencia_CopiaPublica CHECK ((estado_aprobacion = 'Aprobada' AND url_publica IS NOT NULL AND LEN(LTRIM(RTRIM(url_publica))) > 0 AND url_publica <> url_archivo) OR (estado_aprobacion <> 'Aprobada' AND url_publica IS NULL))
);

CREATE TABLE dbo.Asignacion (
    id_asignacion         INT IDENTITY(1,1) NOT NULL,
    id_incidente          INT               NOT NULL,
    id_unidad             INT               NOT NULL,
    id_operador           INT               NOT NULL,
    id_oficial            INT               NOT NULL,
    tipo_asignacion       VARCHAR(20)       NOT NULL DEFAULT 'Principal',
    tiempo_estimado_min   SMALLINT          NULL,
    fecha_hora_asignacion DATETIME2(0)      NOT NULL,
    fecha_hora_llegada    DATETIME2(0)      NULL,
    fecha_hora_cierre     DATETIME2(0)      NULL,
    observacion_cierre    VARCHAR(MAX)      NULL,
    resultado_intervencion VARCHAR(20) NULL,
    PRIMARY KEY (id_asignacion),
    CONSTRAINT FK_Asignacion_Incidente       FOREIGN KEY (id_incidente) REFERENCES dbo.Incidente(id_incidente),
    CONSTRAINT FK_Asignacion_Unidad          FOREIGN KEY (id_unidad)    REFERENCES dbo.Unidad_Serenazgo(id_unidad),
    CONSTRAINT FK_Asignacion_Operador        FOREIGN KEY (id_operador)  REFERENCES dbo.Operador(id_operador),
    CONSTRAINT FK_Asignacion_Oficial         FOREIGN KEY (id_oficial)   REFERENCES dbo.Oficial_Serenazgo(id_oficial),
    CONSTRAINT CK_Asignacion_Tipo CHECK (tipo_asignacion IN ('Principal', 'Refuerzo')),
    CONSTRAINT CK_Asignacion_ETA CHECK (tiempo_estimado_min IS NULL OR (tiempo_estimado_min >= 0)),
    CONSTRAINT CK_Asignacion_Llegada CHECK (fecha_hora_llegada IS NULL OR (fecha_hora_llegada >= fecha_hora_asignacion)),
    CONSTRAINT CK_Asignacion_Cierre CHECK ((fecha_hora_cierre IS NULL AND resultado_intervencion IS NULL AND observacion_cierre IS NULL) OR (fecha_hora_cierre IS NOT NULL AND resultado_intervencion IS NOT NULL AND resultado_intervencion IN ('Atendido', 'Derivado a PNP', 'Falsa Alarma') AND fecha_hora_cierre >= COALESCE(fecha_hora_llegada, fecha_hora_asignacion) AND (observacion_cierre IS NULL OR (LEN(LTRIM(RTRIM(observacion_cierre))) > 0))))
);

CREATE TABLE dbo.Solicitud_Refuerzo (
    id_solicitud_refuerzo INT IDENTITY(1,1) NOT NULL,
    id_asignacion_solicitante INT NOT NULL,
    id_unidad_destino INT NULL,
    dependencia_destino VARCHAR(100) NULL,
    fecha_hora_solicitud DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    latitud DECIMAL(9,6) NOT NULL,
    longitud DECIMAL(9,6) NOT NULL,
    id_asignacion_refuerzo INT NULL,
    PRIMARY KEY (id_solicitud_refuerzo),
    CONSTRAINT FK_Solicitud_Refuerzo_Solicitante FOREIGN KEY (id_asignacion_solicitante) REFERENCES dbo.Asignacion(id_asignacion),
    CONSTRAINT FK_Solicitud_Refuerzo_Unidad FOREIGN KEY (id_unidad_destino) REFERENCES dbo.Unidad_Serenazgo(id_unidad),
    CONSTRAINT FK_Solicitud_Refuerzo_Despacho FOREIGN KEY (id_asignacion_refuerzo) REFERENCES dbo.Asignacion(id_asignacion),
    CONSTRAINT CK_Solicitud_Refuerzo_Destino CHECK ((id_unidad_destino IS NOT NULL AND dependencia_destino IS NULL) OR (id_unidad_destino IS NULL AND dependencia_destino IS NOT NULL AND LEN(LTRIM(RTRIM(dependencia_destino))) > 0)),
    CONSTRAINT CK_Solicitud_Refuerzo_GPS CHECK (latitud BETWEEN -90 AND 90 AND longitud BETWEEN -180 AND 180),
    CONSTRAINT CK_Solicitud_Refuerzo_Despacho CHECK (id_asignacion_refuerzo IS NULL OR id_asignacion_refuerzo > id_asignacion_solicitante)
);

CREATE TABLE dbo.Configuracion_Sistema (
    id_configuracion          INT IDENTITY(1,1) NOT NULL,
    id_administrador          INT               NOT NULL,
    clave_parametro           VARCHAR(50)       NOT NULL,
    valor_parametro           VARCHAR(100)      NOT NULL,
    descripcion               VARCHAR(200)      NULL,
    fecha_ultima_modificacion DATETIME2(0)      NOT NULL,
    PRIMARY KEY (id_configuracion),
    CONSTRAINT UQ_Config_clave         UNIQUE (clave_parametro),
    CONSTRAINT FK_Config_Administrador FOREIGN KEY (id_administrador) REFERENCES dbo.Administrador(id_administrador),
    CONSTRAINT CK_Configuracion_Sistema_Datos CHECK (LEN(LTRIM(RTRIM(clave_parametro))) > 0 AND LEN(LTRIM(RTRIM(valor_parametro))) > 0),
    CONSTRAINT CK_Configuracion_Sistema_Descripcion CHECK (descripcion IS NULL OR (LEN(LTRIM(RTRIM(descripcion))) > 0)),
    CONSTRAINT CK_Configuracion_Sistema_Parametros CHECK (clave_parametro NOT IN ('radio_despacho_m', 'radio_duplicados_m', 'umbral_reasignacion_s') OR (TRY_CONVERT(INT, valor_parametro) IS NOT NULL AND TRY_CONVERT(INT, valor_parametro) > 0))
);

CREATE UNIQUE INDEX UX_Unidad_Serenazgo_Placa ON dbo.Unidad_Serenazgo (placa) WHERE placa IS NOT NULL;
CREATE UNIQUE INDEX UX_Asignacion_IncidenteUnidad_Abierta ON dbo.Asignacion (id_incidente, id_unidad) WHERE fecha_hora_cierre IS NULL;
CREATE UNIQUE INDEX UX_Solicitud_Refuerzo_Despacho ON dbo.Solicitud_Refuerzo (id_asignacion_refuerzo) WHERE id_asignacion_refuerzo IS NOT NULL;
CREATE INDEX IX_Reporte_Incidente ON dbo.Reporte (id_incidente);
CREATE INDEX IX_Incidente_Vehiculo_Vehiculo ON dbo.Incidente_Vehiculo (id_vehiculo, id_incidente);
GO

CREATE TRIGGER dbo.TR_Ciudadano_Integridad ON dbo.Ciudadano
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN dbo.Usuario u WITH (UPDLOCK, HOLDLOCK) ON u.id_usuario = i.id_usuario
        WHERE u.tipo_usuario <> 'Ciudadano'
    )
        THROW 51001, N'El rol de Usuario no coincide con el perfil Ciudadano.', 1;
END;
GO

CREATE TRIGGER dbo.TR_Operador_Integridad ON dbo.Operador
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN dbo.Usuario u WITH (UPDLOCK, HOLDLOCK) ON u.id_usuario = i.id_usuario
        WHERE u.tipo_usuario <> 'Operador'
    )
        THROW 51001, N'El rol de Usuario no coincide con el perfil Operador.', 1;
END;
GO

CREATE TRIGGER dbo.TR_Oficial_Serenazgo_Integridad ON dbo.Oficial_Serenazgo
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN dbo.Usuario u WITH (UPDLOCK, HOLDLOCK) ON u.id_usuario = i.id_usuario
        WHERE u.tipo_usuario <> 'Oficial'
    )
        THROW 51001, N'El rol de Usuario no coincide con el perfil Oficial.', 1;
END;
GO

CREATE TRIGGER dbo.TR_Administrador_Integridad ON dbo.Administrador
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN dbo.Usuario u WITH (UPDLOCK, HOLDLOCK) ON u.id_usuario = i.id_usuario
        WHERE u.tipo_usuario <> 'Administrador'
    )
        THROW 51001, N'El rol de Usuario no coincide con el perfil Administrador.', 1;
END;
GO

CREATE TRIGGER dbo.TR_Usuario_Integridad ON dbo.Usuario
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT UPDATE(tipo_usuario) RETURN;
    IF EXISTS (
        SELECT 1
        FROM inserted i JOIN deleted d ON d.id_usuario = i.id_usuario
        WHERE i.tipo_usuario <> d.tipo_usuario AND (
            EXISTS (SELECT 1 FROM dbo.Ciudadano p WITH (UPDLOCK, HOLDLOCK) WHERE p.id_usuario = i.id_usuario)
            OR EXISTS (SELECT 1 FROM dbo.Operador p WITH (UPDLOCK, HOLDLOCK) WHERE p.id_usuario = i.id_usuario)
            OR EXISTS (SELECT 1 FROM dbo.Oficial_Serenazgo p WITH (UPDLOCK, HOLDLOCK) WHERE p.id_usuario = i.id_usuario)
            OR EXISTS (SELECT 1 FROM dbo.Administrador p WITH (UPDLOCK, HOLDLOCK) WHERE p.id_usuario = i.id_usuario)
        )
    )
        THROW 51002, N'El rol debe coincidir con el perfil existente.', 1;
END;
GO

CREATE TRIGGER dbo.TR_Solicitud_Refuerzo_Integridad ON dbo.Solicitud_Refuerzo
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted r
        JOIN dbo.Asignacion s WITH (UPDLOCK, HOLDLOCK)
          ON s.id_asignacion = r.id_asignacion_solicitante
        LEFT JOIN deleted anterior ON anterior.id_solicitud_refuerzo = r.id_solicitud_refuerzo
        WHERE r.fecha_hora_solicitud < s.fecha_hora_asignacion
           OR (s.fecha_hora_cierre IS NOT NULL AND (
               anterior.id_solicitud_refuerzo IS NULL
               OR anterior.id_asignacion_solicitante <> r.id_asignacion_solicitante
               OR r.fecha_hora_solicitud > s.fecha_hora_cierre
           ))
    )
        THROW 51003, N'El refuerzo se debe solicitar durante la intervención de origen.', 1;

    IF EXISTS (
        SELECT 1
        FROM inserted r
        JOIN dbo.Asignacion s ON s.id_asignacion = r.id_asignacion_solicitante
        JOIN dbo.Asignacion a WITH (UPDLOCK, HOLDLOCK) ON a.id_asignacion = r.id_asignacion_refuerzo
        WHERE a.id_incidente <> s.id_incidente
           OR (r.id_unidad_destino IS NOT NULL AND a.id_unidad <> r.id_unidad_destino)
           OR a.tipo_asignacion <> 'Refuerzo'
           OR a.fecha_hora_asignacion < r.fecha_hora_solicitud
    )
        THROW 51004, N'El despacho de refuerzo debe corresponder al incidente y ser posterior a la solicitud.', 1;
END;
GO

CREATE TRIGGER dbo.TR_Asignacion_Integridad ON dbo.Asignacion
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1 FROM inserted a
        JOIN dbo.Incidente i WITH (UPDLOCK, HOLDLOCK) ON i.id_incidente = a.id_incidente
        WHERE a.fecha_hora_asignacion < i.fecha_hora_creacion
           OR (i.fecha_hora_cierre IS NOT NULL AND
               (a.fecha_hora_cierre IS NULL OR a.fecha_hora_cierre > i.fecha_hora_cierre))
    )
        THROW 51005, N'Las fechas de asignación y cierre deben respetar las del expediente.', 1;

    IF EXISTS (
        SELECT 1
        FROM inserted a
        JOIN dbo.Solicitud_Refuerzo r WITH (UPDLOCK, HOLDLOCK)
          ON r.id_asignacion_solicitante = a.id_asignacion
        LEFT JOIN dbo.Asignacion d ON d.id_asignacion = r.id_asignacion_refuerzo
        WHERE r.fecha_hora_solicitud < a.fecha_hora_asignacion
           OR r.fecha_hora_solicitud > a.fecha_hora_cierre
           OR d.id_incidente <> a.id_incidente
    ) OR EXISTS (
        SELECT 1
        FROM inserted a
        JOIN dbo.Solicitud_Refuerzo r WITH (UPDLOCK, HOLDLOCK)
          ON r.id_asignacion_refuerzo = a.id_asignacion
        JOIN dbo.Asignacion s ON s.id_asignacion = r.id_asignacion_solicitante
        WHERE a.id_incidente <> s.id_incidente
           OR (r.id_unidad_destino IS NOT NULL AND a.id_unidad <> r.id_unidad_destino)
           OR a.tipo_asignacion <> 'Refuerzo'
           OR a.fecha_hora_asignacion < r.fecha_hora_solicitud
    )
        THROW 51006, N'La asignación debe conservar la coherencia con la solicitud de refuerzo vinculada.', 1;
END;
GO

CREATE TRIGGER dbo.TR_Incidente_Integridad ON dbo.Incidente
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT (UPDATE(fecha_hora_creacion) OR UPDATE(fecha_hora_cierre)) RETURN;
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN dbo.Asignacion a WITH (UPDLOCK, HOLDLOCK) ON a.id_incidente = i.id_incidente
        WHERE a.fecha_hora_asignacion < i.fecha_hora_creacion
           OR (i.fecha_hora_cierre IS NOT NULL AND
               (a.fecha_hora_cierre IS NULL OR a.fecha_hora_cierre > i.fecha_hora_cierre))
    )
        THROW 51007, N'El cierre del expediente debe respetar las intervenciones asociadas.', 1;
END;
GO

-- Registrar primero Solicitud_Refuerzo, luego usar este procedimiento para un despacho municipal.
CREATE PROCEDURE dbo.USP_Despachar_Refuerzo
    @id_solicitud_refuerzo INT,
    @id_unidad INT,
    @id_operador INT,
    @id_oficial INT,
    @tiempo_estimado_min SMALLINT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @inicio_transaccion BIT = CASE WHEN @@TRANCOUNT = 0 THEN 1 ELSE 0 END;
    DECLARE @incidente INT, @unidad_destino INT, @despacho INT;

    IF @inicio_transaccion = 1 BEGIN TRANSACTION;
    BEGIN TRY
        SELECT @incidente = a.id_incidente, @unidad_destino = r.id_unidad_destino
        FROM dbo.Solicitud_Refuerzo r WITH (UPDLOCK, HOLDLOCK)
        JOIN dbo.Asignacion a ON a.id_asignacion = r.id_asignacion_solicitante
        WHERE r.id_solicitud_refuerzo = @id_solicitud_refuerzo
          AND r.id_asignacion_refuerzo IS NULL;

        IF @incidente IS NULL
            THROW 51008, N'Solicitud inexistente o ya despachada.', 1;
        IF @unidad_destino IS NOT NULL AND @unidad_destino <> @id_unidad
            THROW 51009, N'La unidad debe coincidir con el destino de la solicitud.', 1;

        INSERT dbo.Asignacion (id_incidente, id_unidad, id_operador, id_oficial,
                               tipo_asignacion, tiempo_estimado_min, fecha_hora_asignacion)
        VALUES (@incidente, @id_unidad, @id_operador, @id_oficial,
                'Refuerzo', @tiempo_estimado_min, SYSUTCDATETIME());

        SET @despacho = CONVERT(INT, SCOPE_IDENTITY());
        UPDATE dbo.Solicitud_Refuerzo SET id_asignacion_refuerzo = @despacho
        WHERE id_solicitud_refuerzo = @id_solicitud_refuerzo;

        IF @inicio_transaccion = 1 COMMIT TRANSACTION;
        SELECT @despacho AS id_asignacion_refuerzo;
    END TRY
    BEGIN CATCH
        IF @inicio_transaccion = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

-- Conceder al consumidor público SELECT sobre esta vista, sin acceso a tablas base.
-- Nombres y apellidos se muestran únicamente en reportes identificados.
-- La URL pública debe pertenecer a la copia revisada y desidentificada.
CREATE VIEW dbo.VW_Feed_Incidentes_Publicos
AS
SELECT i.codigo_referencia, i.tipo_incidente, i.estado_incidente, i.fecha_hora_creacion,
       z.distrito, z.nombre_sector,
       (
           SELECT r.es_anonimo,
                  CASE WHEN r.es_anonimo = 0 THEN CONCAT(u.nombres, ' ', u.apellidos) END AS nombre_denunciante
           FROM dbo.Reporte r
           JOIN dbo.Ciudadano c ON c.id_ciudadano = r.id_ciudadano
           JOIN dbo.Usuario u ON u.id_usuario = c.id_usuario
           WHERE r.id_incidente = i.id_incidente
           ORDER BY r.fecha_hora_reporte, r.id_reporte
           FOR JSON PATH, INCLUDE_NULL_VALUES
       ) AS reportes,
       (
           SELECT e.tipo_archivo, e.url_publica
           FROM dbo.Evidencia e
           LEFT JOIN dbo.Reporte r ON r.id_reporte = e.id_reporte
           WHERE COALESCE(e.id_incidente, r.id_incidente) = i.id_incidente
             AND e.estado_aprobacion = 'Aprobada'
           ORDER BY e.fecha_hora_subida, e.id_evidencia
           FOR JSON PATH
       ) AS evidencias
FROM dbo.Incidente i
JOIN dbo.Zona_Riesgo z ON z.id_zona = i.id_zona
WHERE i.esta_validado_oficial = 1
  AND i.estado_incidente IN ('Confirmado', 'En Atencion', 'Cerrado');
GO

-- El conteo considera expedientes validados y anteriores en el orden cronológico.
CREATE VIEW dbo.VW_Reincidencia_Vehiculo
AS
SELECT v.id_vehiculo, v.id_incidente,
       COUNT(*) OVER (PARTITION BY v.id_vehiculo
                      ORDER BY i.fecha_hora_creacion, i.id_incidente
                      ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) AS incidentes_previos
FROM dbo.Incidente_Vehiculo v
JOIN dbo.Incidente i ON i.id_incidente = v.id_incidente
WHERE i.esta_validado_oficial = 1
  AND i.estado_incidente IN ('Confirmado', 'En Atencion', 'Cerrado');
GO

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
