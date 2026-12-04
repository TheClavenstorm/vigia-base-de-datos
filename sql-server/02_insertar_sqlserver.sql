-- VigIA | Lote completamente sintético. Ejecutar en SSMS después de crear las tablas.
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_WARNINGS ON;
SET ANSI_PADDING ON;
SET ANSI_NULLS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
IF DB_NAME() NOT IN (N'VigIA_Mininter_Piloto', N'VigIA_Demo')
    THROW 51100, 'Seleccione la base piloto local o la demo limpia.', 1;
BEGIN TRANSACTION;
DECLARE @lock INT;
EXEC @lock = sys.sp_getapplock @Resource='VigIA_Carga_MININTER', @LockMode='Exclusive', @LockOwner='Transaction';
IF @lock < 0 THROW 51101, 'No se pudo bloquear la carga.', 1;
IF EXISTS (SELECT 1 FROM dbo.Configuracion_Sistema WHERE clave_parametro='lote_manual')
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.Configuracion_Sistema WHERE clave_parametro='lote_manual' AND valor_parametro='67675e047a890ca7587aa953f6b0ed2080b02970a78bf94461a69f1069c02a90')
        THROW 51102, 'Ya existe un lote diferente. Use una base de piloto limpia.', 1;
    COMMIT;
    RETURN;
END;
IF EXISTS (SELECT 1 FROM dbo.Zona_Riesgo) OR EXISTS (SELECT 1 FROM dbo.Usuario)
    THROW 51103, 'La base contiene otros datos.', 1;
SET IDENTITY_INSERT dbo.Usuario ON;
INSERT INTO dbo.Usuario (id_usuario, dni, nombres, apellidos, correo, contrasena, tipo_usuario, estado_cuenta) VALUES
(1, N'98000001', N'Demo Administrador', N'Perfil 1', N'administrador.1@vigia.example', N'$argon2id$v=19$m=19456,t=2,p=1$+UVhivv5KBo7ieZH4j4PwQ$JrQ91YLEnSuP0bCRSoKzyGgYWvhwjI5AvWKrkNV/lqE', N'Administrador', N'Inactivo'),
(2, N'98000002', N'Demo Operador', N'Perfil 2', N'operador.2@vigia.example', N'$argon2id$v=19$m=19456,t=2,p=1$m/q7tZI5f+ggC1gfbv9I5Q$IX/zwcbABXQaoNRIZtjyg2jUOMGp49VCUgqqltgeYDI', N'Operador', N'Inactivo'),
(3, N'98000003', N'Demo Ciudadano', N'Perfil 3', N'ciudadano.3@vigia.example', N'$argon2id$v=19$m=19456,t=2,p=1$7lyWrI8dcTNaNhpAUFlc8Q$U92wkvSSv1cVe6pVC+Eg+QrQkr+WXejeYMF9UUH2bbA', N'Ciudadano', N'Inactivo'),
(4, N'98000004', N'Demo Oficial', N'Perfil 4', N'oficial.4@vigia.example', N'$argon2id$v=19$m=19456,t=2,p=1$oxxHB1HSbbIGTl9HnKwlaw$HSOXk6iYHYAaUA0ST7xKti1wM/dQQksX1D3ThHa7KhE', N'Oficial', N'Inactivo'),
(5, N'98000005', N'Demo Ciudadano', N'Perfil 5', N'ciudadano.5@vigia.example', N'$argon2id$v=19$m=19456,t=2,p=1$lC3x9Cg4TTFkudQYVWypvA$T0P+heWnyXr0RBOODY/Rm3GSHbVJQPrIYpXM1xj+oLQ', N'Ciudadano', N'Inactivo'),
(6, N'98000006', N'Demo Oficial', N'Perfil 6', N'oficial.6@vigia.example', N'$argon2id$v=19$m=19456,t=2,p=1$dNr+Swah2MXHq60v4CWjng$eewP5JSsBOO+y83cCTSBZ5hSbwFFJRY/oIhZFR0Ha6o', N'Oficial', N'Inactivo'),
(7, N'98000007', N'Demo Ciudadano', N'Perfil 7', N'ciudadano.7@vigia.example', N'$argon2id$v=19$m=19456,t=2,p=1$ViHWjKCfZkDRb3+Fl9h6gA$gozAYEqBKVMwtPDzf1rVnHYer4G7q2lUhnvBgMlJgS8', N'Ciudadano', N'Inactivo'),
(8, N'98000008', N'Demo Oficial', N'Perfil 8', N'oficial.8@vigia.example', N'$argon2id$v=19$m=19456,t=2,p=1$F7nAFHTXU2HY/VNuzNOWyw$6sniEJGYdSKlsiSfqS0yFAVpiWoiSe1FSlyruIpxQqo', N'Oficial', N'Inactivo'),
(9, N'98000009', N'Demo Ciudadano', N'Perfil 9', N'ciudadano.9@vigia.example', N'$argon2id$v=19$m=19456,t=2,p=1$aYguPGXq6R0yaP+L+ktTSg$CUftxbNKb/xLiT0QGEYywM9oYPAz/PccnPR/P9lC0xw', N'Ciudadano', N'Inactivo'),
(10, N'98000010', N'Demo Oficial', N'Perfil 10', N'oficial.10@vigia.example', N'$argon2id$v=19$m=19456,t=2,p=1$+UVUnrHLztLeNA3tZTgC3g$I3riwE9/DEvIXq275qNQN7hfqqa+tPLhQpGFsQtjWqg', N'Oficial', N'Inactivo'),
(11, N'98000011', N'Demo Ciudadano', N'Perfil 11', N'ciudadano.11@vigia.example', N'$argon2id$v=19$m=19456,t=2,p=1$5U58p7wbXfjSVIh4X9Tt9g$xfRnilZ573lxNBu4zdsShhh2TqcjcaQmr94upsiFeEE', N'Ciudadano', N'Inactivo'),
(12, N'98000012', N'Demo Oficial', N'Perfil 12', N'oficial.12@vigia.example', N'$argon2id$v=19$m=19456,t=2,p=1$DrlmBh/xVyjUg0CPB2tUGA$/AFBeAQWsRiEmbgsjqlRIWWcJfJ4ZO0uYt+3NfMatTM', N'Oficial', N'Inactivo'),
(13, N'98000013', N'Demo Ciudadano', N'Perfil 13', N'ciudadano.13@vigia.example', N'$argon2id$v=19$m=19456,t=2,p=1$+CmCqLtw4RaujURlp4/rFQ$3+VzGzfRS/L/7AsXVw5NpCPMurbBCvMy36hwzQov5xU', N'Ciudadano', N'Inactivo'),
(14, N'98000014', N'Demo Oficial', N'Perfil 14', N'oficial.14@vigia.example', N'$argon2id$v=19$m=19456,t=2,p=1$TsenpeOHwxhvT2CzdITp9g$svJYE3/DmKWBQisTGG9QPCbqV0sjYbL6BcWILYgobEQ', N'Oficial', N'Inactivo'),
(15, N'98000015', N'Demo Ciudadano', N'Perfil 15', N'ciudadano.15@vigia.example', N'$argon2id$v=19$m=19456,t=2,p=1$tH47nlMcvgf/iZFbgKZZ5w$Mz69S7BMRn8rDUvdnsDxj1dakd31msp59VzwtFS1HSc', N'Ciudadano', N'Inactivo'),
(16, N'98000016', N'Demo Oficial', N'Perfil 16', N'oficial.16@vigia.example', N'$argon2id$v=19$m=19456,t=2,p=1$qcq7Vg3Nz5rPS/ON1Hz0/g$jVp5akutfMaK0YVwNzjv9rRvx128mS72TXPhuFyvNCU', N'Oficial', N'Inactivo'),
(17, N'98000017', N'Demo Ciudadano', N'Perfil 17', N'ciudadano.17@vigia.example', N'$argon2id$v=19$m=19456,t=2,p=1$EVMQfspcFOvcdtp78UCR2w$+vHJdD13YuZLxscLyadWrgBlFMv8UxorJJqqw/AsSjk', N'Ciudadano', N'Inactivo'),
(18, N'98000018', N'Demo Oficial', N'Perfil 18', N'oficial.18@vigia.example', N'$argon2id$v=19$m=19456,t=2,p=1$hXCKce1fTUYcfYe5CunhdQ$RZPhkNJoHkEgAOuN1gqIvYUf5TcnGSJon6ajeoDpyHg', N'Oficial', N'Inactivo');
SET IDENTITY_INSERT dbo.Usuario OFF;
SET IDENTITY_INSERT dbo.Administrador ON;
INSERT INTO dbo.Administrador (id_administrador, id_usuario, nivel_permisos) VALUES
(1, 1, N'Total');
SET IDENTITY_INSERT dbo.Administrador OFF;
SET IDENTITY_INSERT dbo.Operador ON;
INSERT INTO dbo.Operador (id_operador, id_usuario, codigo_operador) VALUES
(1, 2, N'DEMO-OP01');
SET IDENTITY_INSERT dbo.Operador OFF;
SET IDENTITY_INSERT dbo.Configuracion_Sistema ON;
INSERT INTO dbo.Configuracion_Sistema (id_configuracion, id_administrador, clave_parametro, valor_parametro, fecha_ultima_modificacion) VALUES
(1, 1, N'lote_manual', N'67675e047a890ca7587aa953f6b0ed2080b02970a78bf94461a69f1069c02a90', N'2026-12-03T08:33:40');
SET IDENTITY_INSERT dbo.Configuracion_Sistema OFF;
SET IDENTITY_INSERT dbo.Ciudadano ON;
INSERT INTO dbo.Ciudadano (id_ciudadano, id_usuario, es_anonimo_por_defecto) VALUES
(1, 3, 1),
(2, 5, 1),
(3, 7, 1),
(4, 9, 1),
(5, 11, 1),
(6, 13, 1),
(7, 15, 1),
(8, 17, 1);
SET IDENTITY_INSERT dbo.Ciudadano OFF;
SET IDENTITY_INSERT dbo.Zona_Riesgo ON;
INSERT INTO dbo.Zona_Riesgo (id_zona, distrito, nombre_sector, nivel_peligrosidad, poligono_coordenadas) VALUES
(401, N'Alameda', N'Sector ficticio 01', N'Baja', N'{"type":"Polygon","coordinates":[[[-77.122,-12.12],[-77.109,-12.12],[-77.109,-12.107999999999999],[-77.122,-12.107999999999999],[-77.122,-12.12]]]}'),
(402, N'Mirador', N'Sector ficticio 02', N'Baja', N'{"type":"Polygon","coordinates":[[[-77.104,-12.12],[-77.091,-12.12],[-77.091,-12.107999999999999],[-77.104,-12.107999999999999],[-77.104,-12.12]]]}'),
(403, N'Estacion', N'Sector ficticio 03', N'Baja', N'{"type":"Polygon","coordinates":[[[-77.086,-12.12],[-77.073,-12.12],[-77.073,-12.107999999999999],[-77.086,-12.107999999999999],[-77.086,-12.12]]]}'),
(404, N'Ribera', N'Sector ficticio 04', N'Media', N'{"type":"Polygon","coordinates":[[[-77.14,-12.097],[-77.127,-12.097],[-77.127,-12.084999999999999],[-77.14,-12.084999999999999],[-77.14,-12.097]]]}'),
(405, N'Cantera', N'Sector ficticio 05', N'Media', N'{"type":"Polygon","coordinates":[[[-77.122,-12.097],[-77.109,-12.097],[-77.109,-12.084999999999999],[-77.122,-12.084999999999999],[-77.122,-12.097]]]}'),
(406, N'Parque', N'Sector ficticio 06', N'Alta', N'{"type":"Polygon","coordinates":[[[-77.104,-12.097],[-77.091,-12.097],[-77.091,-12.084999999999999],[-77.104,-12.084999999999999],[-77.104,-12.097]]]}'),
(407, N'Mercado', N'Sector ficticio 07', N'Alta', N'{"type":"Polygon","coordinates":[[[-77.086,-12.097],[-77.073,-12.097],[-77.073,-12.084999999999999],[-77.086,-12.084999999999999],[-77.086,-12.097]]]}'),
(408, N'Paseo', N'Sector ficticio 08', N'Alta', N'{"type":"Polygon","coordinates":[[[-77.14,-12.074],[-77.127,-12.074],[-77.127,-12.062],[-77.14,-12.062],[-77.14,-12.074]]]}');
SET IDENTITY_INSERT dbo.Zona_Riesgo OFF;
SET IDENTITY_INSERT dbo.Unidad_Serenazgo ON;
INSERT INTO dbo.Unidad_Serenazgo (id_unidad, codigo_vehiculo, placa, tipo_unidad, latitud_actual, longitud_actual) VALUES
(1, N'DEMO-U001', N'YXY501', N'Camioneta', -12.109965, -77.112187),
(2, N'DEMO-U002', N'YXY502', N'Camioneta', -12.119867, -77.10013),
(3, N'DEMO-U003', N'YXY503', N'Camioneta', -12.113473, -77.077318),
(4, N'DEMO-U004', N'YXY504', N'Camioneta', -12.086013, -77.128828),
(5, N'DEMO-U005', N'YXY505', N'Camioneta', -12.091331, -77.109738),
(6, N'DEMO-U006', N'YXY506', N'Camioneta', -12.094111, -77.102042),
(7, N'DEMO-U007', N'YXY507', N'Camioneta', -12.091117, -77.085214),
(8, N'DEMO-U008', N'YXY508', N'Camioneta', -12.073568, -77.131021);
SET IDENTITY_INSERT dbo.Unidad_Serenazgo OFF;
SET IDENTITY_INSERT dbo.Oficial_Serenazgo ON;
INSERT INTO dbo.Oficial_Serenazgo (id_oficial, id_usuario, id_unidad, numero_placa_efectivo) VALUES
(1, 4, 1, N'DEMO-S0001'),
(2, 6, 2, N'DEMO-S0002'),
(3, 8, 3, N'DEMO-S0003'),
(4, 10, 4, N'DEMO-S0004'),
(5, 12, 5, N'DEMO-S0005'),
(6, 14, 6, N'DEMO-S0006'),
(7, 16, 7, N'DEMO-S0007'),
(8, 18, 8, N'DEMO-S0008');
SET IDENTITY_INSERT dbo.Oficial_Serenazgo OFF;
SET IDENTITY_INSERT dbo.Camara_ALPR ON;
INSERT INTO dbo.Camara_ALPR (id_camara_alpr, id_zona, codigo_camara, latitud, longitud, ubicacion_referencia) VALUES
(1, 401, N'DEMO-C001', -12.116687, -77.117272, N'Ubicacion simulada dentro del distrito'),
(2, 402, N'DEMO-C002', -12.111318, -77.102853, N'Ubicacion simulada dentro del distrito'),
(3, 403, N'DEMO-C003', -12.108349, -77.077866, N'Ubicacion simulada dentro del distrito'),
(4, 404, N'DEMO-C004', -12.096591, -77.129987, N'Ubicacion simulada dentro del distrito'),
(5, 405, N'DEMO-C005', -12.08833, -77.115754, N'Ubicacion simulada dentro del distrito'),
(6, 406, N'DEMO-C006', -12.090043, -77.092374, N'Ubicacion simulada dentro del distrito'),
(7, 407, N'DEMO-C007', -12.092488, -77.073572, N'Ubicacion simulada dentro del distrito'),
(8, 408, N'DEMO-C008', -12.06278, -77.134994, N'Ubicacion simulada dentro del distrito');
SET IDENTITY_INSERT dbo.Camara_ALPR OFF;
SET IDENTITY_INSERT dbo.Vehiculo ON;
INSERT INTO dbo.Vehiculo (id_vehiculo, placa, estado_vehiculo, fecha_registro, en_vigilancia, fecha_inicio_vigilancia) VALUES
(1, N'ZXB901', N'SinRegistro', N'2026-10-19T08:33:40', 0, NULL),
(2, N'ZXC902', N'SinRegistro', N'2026-10-19T08:33:40', 0, NULL),
(3, N'ZXD903', N'SinRegistro', N'2026-10-19T08:33:40', 1, N'2026-11-23T08:33:40'),
(4, N'ZXE904', N'SinRegistro', N'2026-10-19T08:33:40', 0, NULL),
(5, N'ZXF905', N'SinRegistro', N'2026-10-19T08:33:40', 0, NULL),
(6, N'ZXG906', N'SinRegistro', N'2026-10-19T08:33:40', 1, N'2026-11-23T08:33:40'),
(7, N'ZXH907', N'SinRegistro', N'2026-10-19T08:33:40', 0, NULL),
(8, N'ZXI908', N'SinRegistro', N'2026-10-19T08:33:40', 0, NULL);
SET IDENTITY_INSERT dbo.Vehiculo OFF;
SET IDENTITY_INSERT dbo.Lectura_ALPR ON;
INSERT INTO dbo.Lectura_ALPR (id_lectura_alpr, id_camara_alpr, id_vehiculo, placa_ocr, nivel_confianza, estado_validacion, fecha_hora_lectura, id_operador_validador, fecha_hora_validacion) VALUES
(1, 1, 1, N'ZXB-901', 95.36, N'Validada', N'2026-12-03T06:33:40', 1, N'2026-12-03T06:35:40'),
(2, 2, 2, N'ZXC-902', 95.64, N'Validada', N'2026-12-03T06:33:40', 1, N'2026-12-03T06:35:40'),
(3, 3, 3, N'ZXD-903', 93.68, N'Validada', N'2026-12-03T06:33:40', 1, N'2026-12-03T06:35:40'),
(4, 4, 4, N'ZXE-904', 91.46, N'Validada', N'2026-12-03T06:33:40', 1, N'2026-12-03T06:35:40'),
(5, 5, 5, N'ZXF-905', 91.0, N'Validada', N'2026-12-03T06:33:40', 1, N'2026-12-03T06:35:40'),
(6, 6, 6, N'ZXG-906', 91.92, N'Validada', N'2026-12-03T06:33:40', 1, N'2026-12-03T06:35:40'),
(7, 7, 7, N'ZXH-907', 98.98, N'Validada', N'2026-12-03T06:33:40', 1, N'2026-12-03T06:35:40'),
(8, 8, 8, N'ZXI-908', 91.12, N'Validada', N'2026-12-03T06:33:40', 1, N'2026-12-03T06:35:40');
SET IDENTITY_INSERT dbo.Lectura_ALPR OFF;
SET IDENTITY_INSERT dbo.Incidente ON;
INSERT INTO dbo.Incidente (id_incidente, id_zona, id_operador_verificador, codigo_referencia, tipo_incidente, nivel_urgencia, latitud, longitud, descripcion, estado_incidente, esta_validado_oficial, fecha_hora_creacion, fecha_hora_cierre) VALUES
(11, 401, 1, N'DEMO-MAN-00011', N'Otro', N'Media', -12.117607, -77.109764, N'Caso simulado de otro para la práctica académica.', N'Confirmado', 1, N'2026-12-01T13:31:00', NULL),
(12, 401, 1, N'DEMO-MAN-00012', N'Otro', N'Media', -12.109201, -77.111979, N'Caso simulado de otro para la práctica académica.', N'Confirmado', 1, N'2026-11-30T13:43:00', NULL),
(13, 401, 1, N'DEMO-MAN-00013', N'Hurto', N'Media', -12.109709, -77.11457, N'Caso simulado de hurto para la práctica académica.', N'Confirmado', 1, N'2026-11-29T06:19:00', NULL),
(14, 401, 1, N'DEMO-MAN-00014', N'Hurto', N'Media', -12.112144, -77.118695, N'Caso simulado de hurto para la práctica académica.', N'En Atencion', 1, N'2026-11-28T05:57:00', NULL),
(15, 401, NULL, N'DEMO-MAN-00015', N'Otro', N'Media', -12.11386, -77.120017, N'Caso simulado de otro para la práctica académica.', N'Pendiente', 0, N'2026-11-27T13:37:00', NULL),
(16, 401, NULL, N'DEMO-MAN-00016', N'Robo', N'Media', -12.117495, -77.112053, N'Caso simulado de robo para la práctica académica.', N'Descartado', 0, N'2026-11-27T04:19:00', NULL),
(21, 402, 1, N'DEMO-MAN-00021', N'Hurto', N'Media', -12.11117, -77.097815, N'Caso simulado de hurto para la práctica académica.', N'Confirmado', 1, N'2026-12-01T06:07:00', NULL),
(22, 402, 1, N'DEMO-MAN-00022', N'Robo', N'Media', -12.112364, -77.091674, N'Caso simulado de robo para la práctica académica.', N'Confirmado', 1, N'2026-11-30T09:48:00', NULL),
(23, 402, 1, N'DEMO-MAN-00023', N'VehiculoRobado', N'Media', -12.118754, -77.099364, N'Caso simulado de vehiculorobado para la práctica académica.', N'Confirmado', 1, N'2026-11-29T23:57:00', NULL),
(24, 402, 1, N'DEMO-MAN-00024', N'Hurto', N'Media', -12.111713, -77.095046, N'Caso simulado de hurto para la práctica académica.', N'En Atencion', 1, N'2026-11-28T18:31:00', NULL),
(25, 402, NULL, N'DEMO-MAN-00025', N'Robo', N'Media', -12.108172, -77.095671, N'Caso simulado de robo para la práctica académica.', N'Pendiente', 0, N'2026-11-28T02:29:00', NULL),
(26, 402, NULL, N'DEMO-MAN-00026', N'Hurto', N'Media', -12.11361, -77.094676, N'Caso simulado de hurto para la práctica académica.', N'Descartado', 0, N'2026-11-26T05:37:00', NULL),
(31, 403, 1, N'DEMO-MAN-00031', N'VehiculoRobado', N'Media', -12.117165, -77.080703, N'Caso simulado de vehiculorobado para la práctica académica.', N'Confirmado', 1, N'2026-12-02T03:56:00', NULL),
(32, 403, 1, N'DEMO-MAN-00032', N'Hurto', N'Media', -12.115467, -77.074828, N'Caso simulado de hurto para la práctica académica.', N'Confirmado', 1, N'2026-11-30T06:19:00', NULL),
(33, 403, 1, N'DEMO-MAN-00033', N'Robo', N'Media', -12.108689, -77.078411, N'Caso simulado de robo para la práctica académica.', N'Confirmado', 1, N'2026-11-29T19:34:00', NULL),
(34, 403, 1, N'DEMO-MAN-00034', N'VehiculoRobado', N'Media', -12.108971, -77.084787, N'Caso simulado de vehiculorobado para la práctica académica.', N'En Atencion', 1, N'2026-11-29T03:23:00', NULL),
(35, 403, NULL, N'DEMO-MAN-00035', N'VehiculoRobado', N'Media', -12.11847, -77.076404, N'Caso simulado de vehiculorobado para la práctica académica.', N'Pendiente', 0, N'2026-11-27T14:57:00', NULL),
(36, 403, NULL, N'DEMO-MAN-00036', N'Otro', N'Media', -12.114597, -77.085208, N'Caso simulado de otro para la práctica académica.', N'Descartado', 0, N'2026-11-27T01:30:00', NULL),
(41, 404, 1, N'DEMO-MAN-00041', N'Otro', N'Media', -12.095369, -77.136317, N'Caso simulado de otro para la práctica académica.', N'Confirmado', 1, N'2026-12-01T08:20:00', NULL),
(42, 404, 1, N'DEMO-MAN-00042', N'Otro', N'Media', -12.093964, -77.13039, N'Caso simulado de otro para la práctica académica.', N'Confirmado', 1, N'2026-11-30T06:43:00', NULL),
(43, 404, 1, N'DEMO-MAN-00043', N'Robo', N'Media', -12.093382, -77.133017, N'Caso simulado de robo para la práctica académica.', N'Confirmado', 1, N'2026-11-29T15:06:00', NULL),
(44, 404, 1, N'DEMO-MAN-00044', N'Hurto', N'Media', -12.086718, -77.135051, N'Caso simulado de hurto para la práctica académica.', N'En Atencion', 1, N'2026-11-28T17:47:00', NULL),
(45, 404, NULL, N'DEMO-MAN-00045', N'Robo', N'Media', -12.095491, -77.139966, N'Caso simulado de robo para la práctica académica.', N'Pendiente', 0, N'2026-11-27T06:20:00', NULL),
(46, 404, NULL, N'DEMO-MAN-00046', N'Robo', N'Media', -12.093502, -77.137194, N'Caso simulado de robo para la práctica académica.', N'Descartado', 0, N'2026-11-26T17:08:00', NULL),
(51, 405, 1, N'DEMO-MAN-00051', N'Violencia', N'Media', -12.092106, -77.113964, N'Caso simulado de violencia para la práctica académica.', N'Confirmado', 1, N'2026-12-01T10:43:00', NULL),
(52, 405, 1, N'DEMO-MAN-00052', N'Hurto', N'Media', -12.089731, -77.113184, N'Caso simulado de hurto para la práctica académica.', N'Confirmado', 1, N'2026-11-30T05:43:00', NULL),
(53, 405, 1, N'DEMO-MAN-00053', N'Violencia', N'Media', -12.09427, -77.116163, N'Caso simulado de violencia para la práctica académica.', N'Confirmado', 1, N'2026-11-29T08:43:00', NULL),
(54, 405, 1, N'DEMO-MAN-00054', N'Hurto', N'Media', -12.086203, -77.11888, N'Caso simulado de hurto para la práctica académica.', N'En Atencion', 1, N'2026-11-29T02:43:00', NULL),
(55, 405, NULL, N'DEMO-MAN-00055', N'Violencia', N'Media', -12.085116, -77.119039, N'Caso simulado de violencia para la práctica académica.', N'Pendiente', 0, N'2026-11-28T02:46:00', NULL),
(56, 405, NULL, N'DEMO-MAN-00056', N'VehiculoRobado', N'Media', -12.096681, -77.11044, N'Caso simulado de vehiculorobado para la práctica académica.', N'Descartado', 0, N'2026-11-26T07:03:00', NULL),
(61, 406, 1, N'DEMO-MAN-00061', N'Violencia', N'Media', -12.094182, -77.094668, N'Caso simulado de violencia para la práctica académica.', N'Confirmado', 1, N'2026-12-02T03:24:00', NULL),
(62, 406, 1, N'DEMO-MAN-00062', N'Robo', N'Media', -12.091029, -77.095851, N'Caso simulado de robo para la práctica académica.', N'Confirmado', 1, N'2026-12-01T01:54:00', NULL),
(63, 406, 1, N'DEMO-MAN-00063', N'Violencia', N'Media', -12.089627, -77.102972, N'Caso simulado de violencia para la práctica académica.', N'Confirmado', 1, N'2026-11-29T12:06:00', NULL),
(64, 406, 1, N'DEMO-MAN-00064', N'Violencia', N'Media', -12.094817, -77.098003, N'Caso simulado de violencia para la práctica académica.', N'En Atencion', 1, N'2026-11-28T07:41:00', NULL),
(65, 406, NULL, N'DEMO-MAN-00065', N'Otro', N'Media', -12.096783, -77.09968, N'Caso simulado de otro para la práctica académica.', N'Pendiente', 0, N'2026-11-27T07:51:00', NULL),
(66, 406, NULL, N'DEMO-MAN-00066', N'Otro', N'Media', -12.095678, -77.102845, N'Caso simulado de otro para la práctica académica.', N'Descartado', 0, N'2026-11-27T03:22:00', NULL),
(71, 407, 1, N'DEMO-MAN-00071', N'Violencia', N'Media', -12.087782, -77.074963, N'Caso simulado de violencia para la práctica académica.', N'Confirmado', 1, N'2026-12-01T05:31:00', NULL),
(72, 407, 1, N'DEMO-MAN-00072', N'VehiculoRobado', N'Media', -12.091485, -77.083389, N'Caso simulado de vehiculorobado para la práctica académica.', N'Confirmado', 1, N'2026-11-30T07:28:00', NULL),
(73, 407, 1, N'DEMO-MAN-00073', N'Hurto', N'Media', -12.092175, -77.075168, N'Caso simulado de hurto para la práctica académica.', N'Confirmado', 1, N'2026-11-29T18:16:00', NULL),
(74, 407, 1, N'DEMO-MAN-00074', N'Robo', N'Media', -12.090888, -77.085533, N'Caso simulado de robo para la práctica académica.', N'En Atencion', 1, N'2026-11-28T23:39:00', NULL),
(75, 407, NULL, N'DEMO-MAN-00075', N'VehiculoRobado', N'Media', -12.088184, -77.082894, N'Caso simulado de vehiculorobado para la práctica académica.', N'Pendiente', 0, N'2026-11-27T06:31:00', NULL),
(76, 407, NULL, N'DEMO-MAN-00076', N'Otro', N'Media', -12.090201, -77.084157, N'Caso simulado de otro para la práctica académica.', N'Descartado', 0, N'2026-11-26T13:40:00', NULL),
(81, 408, 1, N'DEMO-MAN-00081', N'Robo', N'Media', -12.065898, -77.132079, N'Caso simulado de robo para la práctica académica.', N'Confirmado', 1, N'2026-12-01T14:47:00', NULL),
(82, 408, 1, N'DEMO-MAN-00082', N'VehiculoRobado', N'Media', -12.066015, -77.134359, N'Caso simulado de vehiculorobado para la práctica académica.', N'Confirmado', 1, N'2026-11-30T19:02:00', NULL),
(83, 408, 1, N'DEMO-MAN-00083', N'Violencia', N'Media', -12.066723, -77.133121, N'Caso simulado de violencia para la práctica académica.', N'Confirmado', 1, N'2026-11-30T04:28:00', NULL),
(84, 408, 1, N'DEMO-MAN-00084', N'Otro', N'Media', -12.073563, -77.128957, N'Caso simulado de otro para la práctica académica.', N'En Atencion', 1, N'2026-11-28T07:03:00', NULL),
(85, 408, NULL, N'DEMO-MAN-00085', N'Hurto', N'Media', -12.071433, -77.13495, N'Caso simulado de hurto para la práctica académica.', N'Pendiente', 0, N'2026-11-27T10:46:00', NULL),
(86, 408, NULL, N'DEMO-MAN-00086', N'VehiculoRobado', N'Media', -12.070851, -77.13829, N'Caso simulado de vehiculorobado para la práctica académica.', N'Descartado', 0, N'2026-11-27T01:56:00', NULL);
SET IDENTITY_INSERT dbo.Incidente OFF;
SET IDENTITY_INSERT dbo.Reporte ON;
INSERT INTO dbo.Reporte (id_reporte, id_ciudadano, id_incidente, es_anonimo, descripcion, latitud, longitud, fecha_hora_reporte) VALUES
(11, 1, 11, 1, N'Caso simulado de otro para la práctica académica.', -12.117607, -77.109764, N'2026-12-01T13:29:00'),
(12, 1, 12, 1, N'Caso simulado de otro para la práctica académica.', -12.109201, -77.111979, N'2026-11-30T13:41:00'),
(13, 1, 13, 1, N'Caso simulado de hurto para la práctica académica.', -12.109709, -77.11457, N'2026-11-29T06:17:00'),
(14, 1, 14, 1, N'Caso simulado de hurto para la práctica académica.', -12.112144, -77.118695, N'2026-11-28T05:55:00'),
(15, 1, 15, 1, N'Caso simulado de otro para la práctica académica.', -12.11386, -77.120017, N'2026-11-27T13:35:00'),
(16, 1, 16, 1, N'Caso simulado de robo para la práctica académica.', -12.117495, -77.112053, N'2026-11-27T04:17:00'),
(21, 2, 21, 1, N'Caso simulado de hurto para la práctica académica.', -12.11117, -77.097815, N'2026-12-01T06:05:00'),
(22, 2, 22, 1, N'Caso simulado de robo para la práctica académica.', -12.112364, -77.091674, N'2026-11-30T09:46:00'),
(23, 2, 23, 1, N'Caso simulado de vehiculorobado para la práctica académica.', -12.118754, -77.099364, N'2026-11-29T23:55:00'),
(24, 2, 24, 1, N'Caso simulado de hurto para la práctica académica.', -12.111713, -77.095046, N'2026-11-28T18:29:00'),
(25, 2, 25, 1, N'Caso simulado de robo para la práctica académica.', -12.108172, -77.095671, N'2026-11-28T02:27:00'),
(26, 2, 26, 1, N'Caso simulado de hurto para la práctica académica.', -12.11361, -77.094676, N'2026-11-26T05:35:00'),
(31, 3, 31, 1, N'Caso simulado de vehiculorobado para la práctica académica.', -12.117165, -77.080703, N'2026-12-02T03:54:00'),
(32, 3, 32, 1, N'Caso simulado de hurto para la práctica académica.', -12.115467, -77.074828, N'2026-11-30T06:17:00'),
(33, 3, 33, 1, N'Caso simulado de robo para la práctica académica.', -12.108689, -77.078411, N'2026-11-29T19:32:00'),
(34, 3, 34, 1, N'Caso simulado de vehiculorobado para la práctica académica.', -12.108971, -77.084787, N'2026-11-29T03:21:00'),
(35, 3, 35, 1, N'Caso simulado de vehiculorobado para la práctica académica.', -12.11847, -77.076404, N'2026-11-27T14:55:00'),
(36, 3, 36, 1, N'Caso simulado de otro para la práctica académica.', -12.114597, -77.085208, N'2026-11-27T01:28:00'),
(41, 4, 41, 1, N'Caso simulado de otro para la práctica académica.', -12.095369, -77.136317, N'2026-12-01T08:18:00'),
(42, 4, 42, 1, N'Caso simulado de otro para la práctica académica.', -12.093964, -77.13039, N'2026-11-30T06:41:00'),
(43, 4, 43, 1, N'Caso simulado de robo para la práctica académica.', -12.093382, -77.133017, N'2026-11-29T15:04:00'),
(44, 4, 44, 1, N'Caso simulado de hurto para la práctica académica.', -12.086718, -77.135051, N'2026-11-28T17:45:00'),
(45, 4, 45, 1, N'Caso simulado de robo para la práctica académica.', -12.095491, -77.139966, N'2026-11-27T06:18:00'),
(46, 4, 46, 1, N'Caso simulado de robo para la práctica académica.', -12.093502, -77.137194, N'2026-11-26T17:06:00'),
(51, 5, 51, 1, N'Caso simulado de violencia para la práctica académica.', -12.092106, -77.113964, N'2026-12-01T10:41:00'),
(52, 5, 52, 1, N'Caso simulado de hurto para la práctica académica.', -12.089731, -77.113184, N'2026-11-30T05:41:00'),
(53, 5, 53, 1, N'Caso simulado de violencia para la práctica académica.', -12.09427, -77.116163, N'2026-11-29T08:41:00'),
(54, 5, 54, 1, N'Caso simulado de hurto para la práctica académica.', -12.086203, -77.11888, N'2026-11-29T02:41:00'),
(55, 5, 55, 1, N'Caso simulado de violencia para la práctica académica.', -12.085116, -77.119039, N'2026-11-28T02:44:00'),
(56, 5, 56, 1, N'Caso simulado de vehiculorobado para la práctica académica.', -12.096681, -77.11044, N'2026-11-26T07:01:00'),
(61, 6, 61, 1, N'Caso simulado de violencia para la práctica académica.', -12.094182, -77.094668, N'2026-12-02T03:22:00'),
(62, 6, 62, 1, N'Caso simulado de robo para la práctica académica.', -12.091029, -77.095851, N'2026-12-01T01:52:00'),
(63, 6, 63, 1, N'Caso simulado de violencia para la práctica académica.', -12.089627, -77.102972, N'2026-11-29T12:04:00'),
(64, 6, 64, 1, N'Caso simulado de violencia para la práctica académica.', -12.094817, -77.098003, N'2026-11-28T07:39:00'),
(65, 6, 65, 1, N'Caso simulado de otro para la práctica académica.', -12.096783, -77.09968, N'2026-11-27T07:49:00'),
(66, 6, 66, 1, N'Caso simulado de otro para la práctica académica.', -12.095678, -77.102845, N'2026-11-27T03:20:00'),
(71, 7, 71, 1, N'Caso simulado de violencia para la práctica académica.', -12.087782, -77.074963, N'2026-12-01T05:29:00'),
(72, 7, 72, 1, N'Caso simulado de vehiculorobado para la práctica académica.', -12.091485, -77.083389, N'2026-11-30T07:26:00'),
(73, 7, 73, 1, N'Caso simulado de hurto para la práctica académica.', -12.092175, -77.075168, N'2026-11-29T18:14:00'),
(74, 7, 74, 1, N'Caso simulado de robo para la práctica académica.', -12.090888, -77.085533, N'2026-11-28T23:37:00'),
(75, 7, 75, 1, N'Caso simulado de vehiculorobado para la práctica académica.', -12.088184, -77.082894, N'2026-11-27T06:29:00'),
(76, 7, 76, 1, N'Caso simulado de otro para la práctica académica.', -12.090201, -77.084157, N'2026-11-26T13:38:00'),
(81, 8, 81, 1, N'Caso simulado de robo para la práctica académica.', -12.065898, -77.132079, N'2026-12-01T14:45:00'),
(82, 8, 82, 1, N'Caso simulado de vehiculorobado para la práctica académica.', -12.066015, -77.134359, N'2026-11-30T19:00:00'),
(83, 8, 83, 1, N'Caso simulado de violencia para la práctica académica.', -12.066723, -77.133121, N'2026-11-30T04:26:00'),
(84, 8, 84, 1, N'Caso simulado de otro para la práctica académica.', -12.073563, -77.128957, N'2026-11-28T07:01:00'),
(85, 8, 85, 1, N'Caso simulado de hurto para la práctica académica.', -12.071433, -77.13495, N'2026-11-27T10:44:00'),
(86, 8, 86, 1, N'Caso simulado de vehiculorobado para la práctica académica.', -12.070851, -77.13829, N'2026-11-27T01:54:00'),
(1001, 2, 11, 0, N'Caso simulado de otro para la práctica académica.', -12.117607, -77.109764, N'2026-12-01T13:29:00'),
(1002, 3, 21, 0, N'Caso simulado de hurto para la práctica académica.', -12.11117, -77.097815, N'2026-12-01T06:05:00'),
(1003, 4, 31, 0, N'Caso simulado de vehiculorobado para la práctica académica.', -12.117165, -77.080703, N'2026-12-02T03:54:00'),
(1004, 5, 41, 0, N'Caso simulado de otro para la práctica académica.', -12.095369, -77.136317, N'2026-12-01T08:18:00'),
(1005, 6, 51, 0, N'Caso simulado de violencia para la práctica académica.', -12.092106, -77.113964, N'2026-12-01T10:41:00'),
(1006, 7, 61, 0, N'Caso simulado de violencia para la práctica académica.', -12.094182, -77.094668, N'2026-12-02T03:22:00'),
(1007, 8, 71, 0, N'Caso simulado de violencia para la práctica académica.', -12.087782, -77.074963, N'2026-12-01T05:29:00'),
(1008, 1, 81, 0, N'Caso simulado de robo para la práctica académica.', -12.065898, -77.132079, N'2026-12-01T14:45:00');
SET IDENTITY_INSERT dbo.Reporte OFF;
SET IDENTITY_INSERT dbo.Asignacion ON;
INSERT INTO dbo.Asignacion (id_asignacion, id_incidente, id_unidad, id_operador, id_oficial, fecha_hora_asignacion, fecha_hora_llegada, fecha_hora_cierre, resultado_intervencion) VALUES
(11, 11, 1, 1, 1, N'2026-12-01T13:34:00', N'2026-12-01T13:43:00', NULL, NULL),
(12, 12, 1, 1, 1, N'2026-11-30T13:46:00', N'2026-11-30T13:55:00', NULL, NULL),
(13, 13, 1, 1, 1, N'2026-11-29T06:22:00', N'2026-11-29T06:31:00', NULL, NULL),
(14, 14, 1, 1, 1, N'2026-11-28T06:00:00', N'2026-11-28T06:09:00', NULL, NULL),
(21, 21, 2, 1, 2, N'2026-12-01T06:10:00', N'2026-12-01T06:19:00', NULL, NULL),
(22, 22, 2, 1, 2, N'2026-11-30T09:51:00', N'2026-11-30T10:00:00', NULL, NULL),
(23, 23, 2, 1, 2, N'2026-11-30T00:00:00', N'2026-11-30T00:09:00', NULL, NULL),
(24, 24, 2, 1, 2, N'2026-11-28T18:34:00', N'2026-11-28T18:43:00', NULL, NULL),
(31, 31, 3, 1, 3, N'2026-12-02T03:59:00', N'2026-12-02T04:08:00', NULL, NULL),
(32, 32, 3, 1, 3, N'2026-11-30T06:22:00', N'2026-11-30T06:31:00', NULL, NULL),
(33, 33, 3, 1, 3, N'2026-11-29T19:37:00', N'2026-11-29T19:46:00', NULL, NULL),
(34, 34, 3, 1, 3, N'2026-11-29T03:26:00', N'2026-11-29T03:35:00', NULL, NULL),
(41, 41, 4, 1, 4, N'2026-12-01T08:23:00', N'2026-12-01T08:32:00', NULL, NULL),
(42, 42, 4, 1, 4, N'2026-11-30T06:46:00', N'2026-11-30T06:55:00', NULL, NULL),
(43, 43, 4, 1, 4, N'2026-11-29T15:09:00', N'2026-11-29T15:18:00', NULL, NULL),
(44, 44, 4, 1, 4, N'2026-11-28T17:50:00', N'2026-11-28T17:59:00', NULL, NULL),
(51, 51, 5, 1, 5, N'2026-12-01T10:46:00', N'2026-12-01T10:55:00', NULL, NULL),
(52, 52, 5, 1, 5, N'2026-11-30T05:46:00', N'2026-11-30T05:55:00', NULL, NULL),
(53, 53, 5, 1, 5, N'2026-11-29T08:46:00', N'2026-11-29T08:55:00', NULL, NULL),
(54, 54, 5, 1, 5, N'2026-11-29T02:46:00', N'2026-11-29T02:55:00', NULL, NULL),
(61, 61, 6, 1, 6, N'2026-12-02T03:27:00', N'2026-12-02T03:36:00', NULL, NULL),
(62, 62, 6, 1, 6, N'2026-12-01T01:57:00', N'2026-12-01T02:06:00', NULL, NULL),
(63, 63, 6, 1, 6, N'2026-11-29T12:09:00', N'2026-11-29T12:18:00', NULL, NULL),
(64, 64, 6, 1, 6, N'2026-11-28T07:44:00', N'2026-11-28T07:53:00', NULL, NULL),
(71, 71, 7, 1, 7, N'2026-12-01T05:34:00', N'2026-12-01T05:43:00', NULL, NULL),
(72, 72, 7, 1, 7, N'2026-11-30T07:31:00', N'2026-11-30T07:40:00', NULL, NULL),
(73, 73, 7, 1, 7, N'2026-11-29T18:19:00', N'2026-11-29T18:28:00', NULL, NULL),
(74, 74, 7, 1, 7, N'2026-11-28T23:42:00', N'2026-11-28T23:51:00', NULL, NULL),
(81, 81, 8, 1, 8, N'2026-12-01T14:50:00', N'2026-12-01T14:59:00', NULL, NULL),
(82, 82, 8, 1, 8, N'2026-11-30T19:05:00', N'2026-11-30T19:14:00', NULL, NULL),
(83, 83, 8, 1, 8, N'2026-11-30T04:31:00', N'2026-11-30T04:40:00', NULL, NULL),
(84, 84, 8, 1, 8, N'2026-11-28T07:06:00', N'2026-11-28T07:15:00', NULL, NULL);
SET IDENTITY_INSERT dbo.Asignacion OFF;
INSERT INTO dbo.Incidente_Vehiculo (id_incidente, id_vehiculo) VALUES
(11, 1),
(21, 2),
(31, 3),
(41, 4),
(51, 5),
(61, 6),
(71, 7),
(81, 8);
SET IDENTITY_INSERT dbo.Solicitud_Refuerzo ON;
INSERT INTO dbo.Solicitud_Refuerzo (id_solicitud_refuerzo, id_asignacion_solicitante, dependencia_destino, latitud, longitud, fecha_hora_solicitud) VALUES
(1, 11, N'PNP - simulación', -12.117607, -77.109764, N'2026-12-01T13:46:00'),
(2, 21, N'PNP - simulación', -12.11117, -77.097815, N'2026-12-01T06:22:00'),
(3, 31, N'PNP - simulación', -12.117165, -77.080703, N'2026-12-02T04:11:00'),
(4, 41, N'PNP - simulación', -12.095369, -77.136317, N'2026-12-01T08:35:00'),
(5, 51, N'PNP - simulación', -12.092106, -77.113964, N'2026-12-01T10:58:00'),
(6, 61, N'PNP - simulación', -12.094182, -77.094668, N'2026-12-02T03:39:00'),
(7, 71, N'PNP - simulación', -12.087782, -77.074963, N'2026-12-01T05:46:00'),
(8, 81, N'PNP - simulación', -12.065898, -77.132079, N'2026-12-01T15:02:00');
SET IDENTITY_INSERT dbo.Solicitud_Refuerzo OFF;
SET IDENTITY_INSERT dbo.Evidencia ON;
INSERT INTO dbo.Evidencia (id_evidencia, id_incidente, tipo_archivo, url_archivo, fecha_hora_subida, estado_aprobacion, url_publica, id_operador_moderador, fecha_hora_moderacion) VALUES
(1, 11, N'Foto', N'https://vigia.example/demo/privado/1.png', N'2026-12-01T13:31:00', N'Aprobada', N'https://vigia.example/simulacion/publica/1.png', 1, N'2026-12-01T13:40:00'),
(2, 21, N'Foto', N'https://vigia.example/demo/privado/2.png', N'2026-12-01T06:07:00', N'Aprobada', N'https://vigia.example/simulacion/publica/2.png', 1, N'2026-12-01T06:16:00'),
(3, 31, N'Foto', N'https://vigia.example/demo/privado/3.png', N'2026-12-02T03:56:00', N'Aprobada', N'https://vigia.example/simulacion/publica/3.png', 1, N'2026-12-02T04:05:00'),
(4, 41, N'Foto', N'https://vigia.example/demo/privado/4.png', N'2026-12-01T08:20:00', N'Aprobada', N'https://vigia.example/simulacion/publica/4.png', 1, N'2026-12-01T08:29:00'),
(5, 51, N'Foto', N'https://vigia.example/demo/privado/5.png', N'2026-12-01T10:43:00', N'Aprobada', N'https://vigia.example/simulacion/publica/5.png', 1, N'2026-12-01T10:52:00'),
(6, 61, N'Foto', N'https://vigia.example/demo/privado/6.png', N'2026-12-02T03:24:00', N'Aprobada', N'https://vigia.example/simulacion/publica/6.png', 1, N'2026-12-02T03:33:00'),
(7, 71, N'Foto', N'https://vigia.example/demo/privado/7.png', N'2026-12-01T05:31:00', N'Aprobada', N'https://vigia.example/simulacion/publica/7.png', 1, N'2026-12-01T05:40:00'),
(8, 81, N'Foto', N'https://vigia.example/demo/privado/8.png', N'2026-12-01T14:47:00', N'Aprobada', N'https://vigia.example/simulacion/publica/8.png', 1, N'2026-12-01T14:56:00'),
(101, 11, N'Foto', N'https://vigia.example/simulacion/privada/101.png', N'2026-12-01T13:31:00', N'Pendiente', NULL, NULL, NULL),
(102, 21, N'Foto', N'https://vigia.example/simulacion/privada/102.png', N'2026-12-01T06:07:00', N'Pendiente', NULL, NULL, NULL),
(103, 31, N'Foto', N'https://vigia.example/simulacion/privada/103.png', N'2026-12-02T03:56:00', N'Pendiente', NULL, NULL, NULL),
(104, 41, N'Foto', N'https://vigia.example/simulacion/privada/104.png', N'2026-12-01T08:20:00', N'Pendiente', NULL, NULL, NULL),
(105, 51, N'Foto', N'https://vigia.example/simulacion/privada/105.png', N'2026-12-01T10:43:00', N'Pendiente', NULL, NULL, NULL),
(106, 61, N'Foto', N'https://vigia.example/simulacion/privada/106.png', N'2026-12-02T03:24:00', N'Pendiente', NULL, NULL, NULL),
(107, 71, N'Foto', N'https://vigia.example/simulacion/privada/107.png', N'2026-12-01T05:31:00', N'Pendiente', NULL, NULL, NULL),
(108, 81, N'Foto', N'https://vigia.example/simulacion/privada/108.png', N'2026-12-01T14:47:00', N'Pendiente', NULL, NULL, NULL);
SET IDENTITY_INSERT dbo.Evidencia OFF;
-- Cerrar primero las intervenciones, después de registrar sus solicitudes.
UPDATE dbo.Asignacion SET fecha_hora_cierre=N'2026-12-01T14:21:00', resultado_intervencion=N'Atendido' WHERE id_asignacion=11;
UPDATE dbo.Asignacion SET fecha_hora_cierre=N'2026-11-30T14:33:00', resultado_intervencion=N'Derivado a PNP' WHERE id_asignacion=12;
UPDATE dbo.Asignacion SET fecha_hora_cierre=N'2026-11-29T07:09:00', resultado_intervencion=N'Falsa Alarma' WHERE id_asignacion=13;
UPDATE dbo.Asignacion SET fecha_hora_cierre=N'2026-12-01T06:57:00', resultado_intervencion=N'Atendido' WHERE id_asignacion=21;
UPDATE dbo.Asignacion SET fecha_hora_cierre=N'2026-11-30T10:38:00', resultado_intervencion=N'Derivado a PNP' WHERE id_asignacion=22;
UPDATE dbo.Asignacion SET fecha_hora_cierre=N'2026-11-30T00:47:00', resultado_intervencion=N'Falsa Alarma' WHERE id_asignacion=23;
UPDATE dbo.Asignacion SET fecha_hora_cierre=N'2026-12-02T04:46:00', resultado_intervencion=N'Atendido' WHERE id_asignacion=31;
UPDATE dbo.Asignacion SET fecha_hora_cierre=N'2026-11-30T07:09:00', resultado_intervencion=N'Derivado a PNP' WHERE id_asignacion=32;
UPDATE dbo.Asignacion SET fecha_hora_cierre=N'2026-11-29T20:24:00', resultado_intervencion=N'Falsa Alarma' WHERE id_asignacion=33;
UPDATE dbo.Asignacion SET fecha_hora_cierre=N'2026-12-01T09:10:00', resultado_intervencion=N'Atendido' WHERE id_asignacion=41;
UPDATE dbo.Asignacion SET fecha_hora_cierre=N'2026-11-30T07:33:00', resultado_intervencion=N'Derivado a PNP' WHERE id_asignacion=42;
UPDATE dbo.Asignacion SET fecha_hora_cierre=N'2026-11-29T15:56:00', resultado_intervencion=N'Falsa Alarma' WHERE id_asignacion=43;
UPDATE dbo.Asignacion SET fecha_hora_cierre=N'2026-12-01T11:33:00', resultado_intervencion=N'Atendido' WHERE id_asignacion=51;
UPDATE dbo.Asignacion SET fecha_hora_cierre=N'2026-11-30T06:33:00', resultado_intervencion=N'Derivado a PNP' WHERE id_asignacion=52;
UPDATE dbo.Asignacion SET fecha_hora_cierre=N'2026-11-29T09:33:00', resultado_intervencion=N'Falsa Alarma' WHERE id_asignacion=53;
UPDATE dbo.Asignacion SET fecha_hora_cierre=N'2026-12-02T04:14:00', resultado_intervencion=N'Atendido' WHERE id_asignacion=61;
UPDATE dbo.Asignacion SET fecha_hora_cierre=N'2026-12-01T02:44:00', resultado_intervencion=N'Derivado a PNP' WHERE id_asignacion=62;
UPDATE dbo.Asignacion SET fecha_hora_cierre=N'2026-11-29T12:56:00', resultado_intervencion=N'Falsa Alarma' WHERE id_asignacion=63;
UPDATE dbo.Asignacion SET fecha_hora_cierre=N'2026-12-01T06:21:00', resultado_intervencion=N'Atendido' WHERE id_asignacion=71;
UPDATE dbo.Asignacion SET fecha_hora_cierre=N'2026-11-30T08:18:00', resultado_intervencion=N'Derivado a PNP' WHERE id_asignacion=72;
UPDATE dbo.Asignacion SET fecha_hora_cierre=N'2026-11-29T19:06:00', resultado_intervencion=N'Falsa Alarma' WHERE id_asignacion=73;
UPDATE dbo.Asignacion SET fecha_hora_cierre=N'2026-12-01T15:37:00', resultado_intervencion=N'Atendido' WHERE id_asignacion=81;
UPDATE dbo.Asignacion SET fecha_hora_cierre=N'2026-11-30T19:52:00', resultado_intervencion=N'Derivado a PNP' WHERE id_asignacion=82;
UPDATE dbo.Asignacion SET fecha_hora_cierre=N'2026-11-30T05:18:00', resultado_intervencion=N'Falsa Alarma' WHERE id_asignacion=83;
UPDATE dbo.Incidente SET estado_incidente='Cerrado', fecha_hora_cierre=N'2026-12-01T14:46:00' WHERE id_incidente=11;
UPDATE dbo.Incidente SET estado_incidente='Cerrado', fecha_hora_cierre=N'2026-11-30T14:58:00' WHERE id_incidente=12;
UPDATE dbo.Incidente SET estado_incidente='Cerrado', fecha_hora_cierre=N'2026-11-29T07:34:00' WHERE id_incidente=13;
UPDATE dbo.Incidente SET estado_incidente='Cerrado', fecha_hora_cierre=N'2026-12-01T07:22:00' WHERE id_incidente=21;
UPDATE dbo.Incidente SET estado_incidente='Cerrado', fecha_hora_cierre=N'2026-11-30T11:03:00' WHERE id_incidente=22;
UPDATE dbo.Incidente SET estado_incidente='Cerrado', fecha_hora_cierre=N'2026-11-30T01:12:00' WHERE id_incidente=23;
UPDATE dbo.Incidente SET estado_incidente='Cerrado', fecha_hora_cierre=N'2026-12-02T05:11:00' WHERE id_incidente=31;
UPDATE dbo.Incidente SET estado_incidente='Cerrado', fecha_hora_cierre=N'2026-11-30T07:34:00' WHERE id_incidente=32;
UPDATE dbo.Incidente SET estado_incidente='Cerrado', fecha_hora_cierre=N'2026-11-29T20:49:00' WHERE id_incidente=33;
UPDATE dbo.Incidente SET estado_incidente='Cerrado', fecha_hora_cierre=N'2026-12-01T09:35:00' WHERE id_incidente=41;
UPDATE dbo.Incidente SET estado_incidente='Cerrado', fecha_hora_cierre=N'2026-11-30T07:58:00' WHERE id_incidente=42;
UPDATE dbo.Incidente SET estado_incidente='Cerrado', fecha_hora_cierre=N'2026-11-29T16:21:00' WHERE id_incidente=43;
UPDATE dbo.Incidente SET estado_incidente='Cerrado', fecha_hora_cierre=N'2026-12-01T11:58:00' WHERE id_incidente=51;
UPDATE dbo.Incidente SET estado_incidente='Cerrado', fecha_hora_cierre=N'2026-11-30T06:58:00' WHERE id_incidente=52;
UPDATE dbo.Incidente SET estado_incidente='Cerrado', fecha_hora_cierre=N'2026-11-29T09:58:00' WHERE id_incidente=53;
UPDATE dbo.Incidente SET estado_incidente='Cerrado', fecha_hora_cierre=N'2026-12-02T04:39:00' WHERE id_incidente=61;
UPDATE dbo.Incidente SET estado_incidente='Cerrado', fecha_hora_cierre=N'2026-12-01T03:09:00' WHERE id_incidente=62;
UPDATE dbo.Incidente SET estado_incidente='Cerrado', fecha_hora_cierre=N'2026-11-29T13:21:00' WHERE id_incidente=63;
UPDATE dbo.Incidente SET estado_incidente='Cerrado', fecha_hora_cierre=N'2026-12-01T06:46:00' WHERE id_incidente=71;
UPDATE dbo.Incidente SET estado_incidente='Cerrado', fecha_hora_cierre=N'2026-11-30T08:43:00' WHERE id_incidente=72;
UPDATE dbo.Incidente SET estado_incidente='Cerrado', fecha_hora_cierre=N'2026-11-29T19:31:00' WHERE id_incidente=73;
UPDATE dbo.Incidente SET estado_incidente='Cerrado', fecha_hora_cierre=N'2026-12-01T16:02:00' WHERE id_incidente=81;
UPDATE dbo.Incidente SET estado_incidente='Cerrado', fecha_hora_cierre=N'2026-11-30T20:17:00' WHERE id_incidente=82;
UPDATE dbo.Incidente SET estado_incidente='Cerrado', fecha_hora_cierre=N'2026-11-30T05:43:00' WHERE id_incidente=83;
-- La carga histórica documental toma esta misma ventana en hora de Lima.
IF (SELECT COALESCE(SUM(total_incidentes), 0)
    FROM dbo.VW_Dataset_Entrenamiento
    WHERE fecha >= '20261128' AND fecha < '20261202') <> 32
    THROW 51104, 'El conteo histórico no coincide con el lote de MongoDB.', 1;
COMMIT;
GO
