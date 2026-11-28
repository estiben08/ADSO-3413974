-- ============================================================================
-- B5 · SCRIPT SQL DE CREACIÓN Y VALIDACIÓN DEL MODELO DE DATOS (3FN)
-- Proyecto: Plataforma E-Commerce de Café de Especialidad del Huila — CoffeeCol / Tantico Café (coffeecol)
-- Autor (GitHub): @estiben08 · Ficha: 3413974 · SENA CIES
-- Estándar: SQL ANSI compatible con SQLite 3 y MySQL 8.0
-- Tablas: 11 (100% del Diccionario de Datos B4 y Modelo Lógico B2)
-- ============================================================================

PRAGMA foreign_keys = ON;

-- 1. Tabla: sede_tostaduria
CREATE TABLE sede_tostaduria (
    id_sede       INTEGER      PRIMARY KEY,
    codigo_centro   VARCHAR(15)  NOT NULL,
    nombre_centro   VARCHAR(120) NOT NULL,
    regional        VARCHAR(60)  NOT NULL,
    ciudad_sede     VARCHAR(60)  NOT NULL,
    estado_centro   VARCHAR(15)  NOT NULL DEFAULT 'ACTIVO',
    CONSTRAINT uk_centro_codigo UNIQUE (codigo_centro),
    CONSTRAINT ck_centro_estado CHECK (estado_centro IN ('ACTIVO', 'INACTIVO'))
);

-- 2. Tabla: usuario (Incluye relación recursiva id_cliente_referente)
CREATE TABLE usuario (
    id_usuario            INTEGER      PRIMARY KEY,
    id_sede             INTEGER      NOT NULL,
    tipo_documento        VARCHAR(5)   NOT NULL,
    numero_documento      VARCHAR(20)  NOT NULL,
    nombre_completo       VARCHAR(120) NOT NULL,
    correo_institucional  VARCHAR(120) NOT NULL,
    password_hash         VARCHAR(255) NOT NULL,
    rol_sistema           VARCHAR(15)  NOT NULL,
    especialidad_tecnica  VARCHAR(80)  NULL,
    es_embajador             INTEGER      NOT NULL DEFAULT 0,
    id_cliente_referente  INTEGER      NULL,
    estado_usuario        VARCHAR(15)  NOT NULL DEFAULT 'ACTIVO',
    CONSTRAINT uk_usuario_documento UNIQUE (numero_documento),
    CONSTRAINT uk_usuario_correo UNIQUE (correo_institucional),
    CONSTRAINT fk_usuario_centro FOREIGN KEY (id_sede)
        REFERENCES sede_tostaduria (id_sede) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_usuario_vocero FOREIGN KEY (id_cliente_referente)
        REFERENCES usuario (id_usuario) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT ck_usuario_tipo_doc CHECK (tipo_documento IN ('CC', 'TI', 'CE', 'PEP')),
    CONSTRAINT ck_usuario_rol CHECK (rol_sistema IN ('ADMIN', 'INSTRUCTOR', 'APRENDIZ')),
    CONSTRAINT ck_usuario_vocero CHECK (es_embajador IN (0, 1)),
    CONSTRAINT ck_usuario_estado CHECK (estado_usuario IN ('ACTIVO', 'INACTIVO', 'SUSPENDIDO'))
);

-- 3. Tabla: telefono_usuario (Resuelve atributo multivaluado en 1FN)
CREATE TABLE telefono_usuario (
    id_telefono      INTEGER     PRIMARY KEY,
    id_usuario       INTEGER     NOT NULL,
    numero_telefono  VARCHAR(20) NOT NULL,
    tipo_telefono    VARCHAR(15) NOT NULL DEFAULT 'MOVIL',
    es_principal     INTEGER     NOT NULL DEFAULT 1,
    CONSTRAINT uk_telefono_usuario_num UNIQUE (id_usuario, numero_telefono),
    CONSTRAINT fk_telefono_usuario FOREIGN KEY (id_usuario)
        REFERENCES usuario (id_usuario) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT ck_telefono_tipo CHECK (tipo_telefono IN ('MOVIL', 'FIJO', 'EMERGENCIA')),
    CONSTRAINT ck_telefono_principal CHECK (es_principal IN (0, 1))
);

-- 4. Tabla: categoria_cafe
CREATE TABLE categoria_cafe (
    id_categoria      INTEGER      PRIMARY KEY,
    id_sede        INTEGER      NOT NULL,
    codigo_ambiente  VARCHAR(20)  NOT NULL,
    nombre_ambiente  VARCHAR(100) NOT NULL,
    capacidad_cupos  INTEGER      NOT NULL,
    subred_cidr_aula VARCHAR(32)  NOT NULL,
    estado_ambiente  VARCHAR(15)  NOT NULL DEFAULT 'DISPONIBLE',
    CONSTRAINT uk_ambiente_codigo UNIQUE (codigo_ambiente),
    CONSTRAINT fk_ambiente_centro FOREIGN KEY (id_sede)
        REFERENCES sede_tostaduria (id_sede) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT ck_ambiente_capacidad CHECK (capacidad_cupos > 0 AND capacidad_cupos <= 120),
    CONSTRAINT ck_ambiente_estado CHECK (estado_ambiente IN ('DISPONIBLE', 'MANTENIMIENTO', 'INACTIVO'))
);

-- 5. Tabla: producto_cafe
CREATE TABLE producto_cafe (
    id_producto             INTEGER      PRIMARY KEY,
    id_sede            INTEGER      NOT NULL,
    id_gestor_lider  INTEGER      NOT NULL,
    numero_ficha         VARCHAR(15)  NOT NULL,
    nombre_programa      VARCHAR(140) NOT NULL,
    nivel_formacion      VARCHAR(30)  NOT NULL,
    jornada              VARCHAR(20)  NOT NULL,
    fecha_inicio         DATE         NOT NULL,
    fecha_fin            DATE         NOT NULL,
    estado_ficha         VARCHAR(15)  NOT NULL DEFAULT 'EN_EJECUCION',
    CONSTRAINT uk_ficha_numero UNIQUE (numero_ficha),
    CONSTRAINT fk_ficha_centro FOREIGN KEY (id_sede)
        REFERENCES sede_tostaduria (id_sede) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_producto_gestor FOREIGN KEY (id_gestor_lider)
        REFERENCES usuario (id_usuario) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT ck_ficha_nivel CHECK (nivel_formacion IN ('TECNOLOGO', 'TECNICO', 'OPERARIO', 'COMPLEMENTARIA')),
    CONSTRAINT ck_ficha_jornada CHECK (jornada IN ('MANANA', 'TARDE', 'NOCHE', 'MIXTA', 'FINES_SEMANA')),
    CONSTRAINT ck_ficha_fechas CHECK (fecha_fin >= fecha_inicio),
    CONSTRAINT ck_ficha_estado CHECK (estado_ficha IN ('EN_EJECUCION', 'FINALIZADA', 'CANCELADA'))
);

-- 6. Tabla: usuario_favorito (Tabla intermedia N:M con llave primaria compuesta)
CREATE TABLE usuario_favorito (
    id_producto               INTEGER      NOT NULL,
    id_cliente            INTEGER      NOT NULL,
    fecha_vinculacion      DATE         NOT NULL,
    estado_matricula       VARCHAR(20)  NOT NULL DEFAULT 'EN_FORMACION',
    observacion_academica  VARCHAR(200) NULL,
    CONSTRAINT pk_usuario_favorito PRIMARY KEY (id_producto, id_cliente),
    CONSTRAINT fk_usuario_favorito FOREIGN KEY (id_producto)
        REFERENCES producto_cafe (id_producto) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_favorito_cliente FOREIGN KEY (id_cliente)
        REFERENCES usuario (id_usuario) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT ck_matricula_estado CHECK (estado_matricula IN ('EN_FORMACION', 'RETIRO_VOLUNTARIO', 'CANCELADO', 'TRASLADADO'))
);

-- 7. Tabla: pedido
CREATE TABLE pedido (
    id_pedido       INTEGER     PRIMARY KEY,
    id_producto        INTEGER     NOT NULL,
    id_gestor   INTEGER     NOT NULL,
    id_categoria     INTEGER     NOT NULL,
    fecha_sesion    DATE        NOT NULL,
    hora_apertura   TIME        NOT NULL,
    hora_cierre     TIME        NULL,
    ip_subred_aula  VARCHAR(32) NOT NULL,
    estado_sesion   VARCHAR(15) NOT NULL DEFAULT 'ACTIVA',
    CONSTRAINT fk_sesion_ficha FOREIGN KEY (id_producto)
        REFERENCES producto_cafe (id_producto) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_pedido_gestor FOREIGN KEY (id_gestor)
        REFERENCES usuario (id_usuario) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_sesion_ambiente FOREIGN KEY (id_categoria)
        REFERENCES categoria_cafe (id_categoria) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT ck_sesion_horas CHECK (hora_cierre IS NULL OR hora_cierre >= hora_apertura),
    CONSTRAINT ck_sesion_estado CHECK (estado_sesion IN ('ACTIVA', 'CERRADA', 'EXPIRADA'))
);

-- 8. Tabla: pedido_item (Entidad débil dependiente de pedido)
CREATE TABLE pedido_item (
    id_pedido_item            INTEGER      PRIMARY KEY,
    id_pedido              INTEGER      NOT NULL,
    numero_secuencia       INTEGER      NOT NULL,
    token_payload          VARCHAR(160) NOT NULL,
    firma_hmac_sha256      VARCHAR(64)  NOT NULL,
    fecha_hora_emision     DATETIME     NOT NULL,
    fecha_hora_expiracion  DATETIME     NOT NULL,
    vigente                INTEGER      NOT NULL DEFAULT 1,
    CONSTRAINT uk_token_payload UNIQUE (token_payload),
    CONSTRAINT uk_token_sesion_secuencia UNIQUE (id_pedido, numero_secuencia),
    CONSTRAINT fk_token_sesion FOREIGN KEY (id_pedido)
        REFERENCES pedido (id_pedido) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT ck_token_secuencia CHECK (numero_secuencia >= 1),
    CONSTRAINT ck_token_expiracion CHECK (fecha_hora_expiracion > fecha_hora_emision),
    CONSTRAINT ck_token_vigente CHECK (vigente IN (0, 1))
);

-- 9. Tabla: puntos_historial
CREATE TABLE puntos_historial (
    id_movimiento           INTEGER      PRIMARY KEY,
    id_pedido             INTEGER      NOT NULL,
    id_cliente           INTEGER      NOT NULL,
    fecha_hora_marcacion  DATETIME     NOT NULL,
    tipo_movimiento     VARCHAR(20)  NOT NULL,
    modalidad_registro    VARCHAR(20)  NOT NULL,
    ip_origen_cliente    VARCHAR(45)  NOT NULL,
    motivo_contingencia   VARCHAR(200) NULL,
    CONSTRAINT uk_puntos_pedido_cliente UNIQUE (id_pedido, id_cliente),
    CONSTRAINT fk_registro_sesion FOREIGN KEY (id_pedido)
        REFERENCES pedido (id_pedido) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_puntos_cliente FOREIGN KEY (id_cliente)
        REFERENCES usuario (id_usuario) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT ck_registro_estado CHECK (tipo_movimiento IN ('PRESENTE', 'CONTINGENCIA', 'EXCUSA', 'INASISTENTE')),
    CONSTRAINT ck_registro_modalidad CHECK (modalidad_registro IN ('QR_MOVIL', 'MANUAL_INSTRUCTOR', 'CIERRE_AUTOMATICO'))
);

-- 10. Tabla: alerta_inventario
CREATE TABLE alerta_inventario (
    id_alerta                INTEGER      PRIMARY KEY,
    id_producto                 INTEGER      NOT NULL,
    id_cliente              INTEGER      NOT NULL,
    fecha_generacion         DATE         NOT NULL,
    stock_minimo_alerta      INTEGER      NOT NULL,
    nivel_riesgo             VARCHAR(20)  NOT NULL,
    observacion_seguimiento  VARCHAR(200) NOT NULL,
    estado_alerta            VARCHAR(15)  NOT NULL DEFAULT 'ABIERTA',
    CONSTRAINT fk_alerta_ficha FOREIGN KEY (id_producto)
        REFERENCES producto_cafe (id_producto) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_alerta_cliente FOREIGN KEY (id_cliente)
        REFERENCES usuario (id_usuario) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT ck_alerta_umbral CHECK (stock_minimo_alerta >= 3),
    CONSTRAINT ck_alerta_riesgo CHECK (nivel_riesgo IN ('PREVENTIVO', 'ALTO', 'CRITICO')),
    CONSTRAINT ck_alerta_estado CHECK (estado_alerta IN ('ABIERTA', 'EN_GESTION', 'CERRADA'))
);

-- 11. Tabla: auditoria_seguridad
CREATE TABLE auditoria_seguridad (
    id_auditoria         INTEGER      PRIMARY KEY,
    id_usuario           INTEGER      NULL,
    id_pedido            INTEGER      NULL,
    fecha_hora_evento    DATETIME     NOT NULL,
    tipo_evento          VARCHAR(40)  NOT NULL,
    ip_origen            VARCHAR(45)  NOT NULL,
    detalle_evento       VARCHAR(250) NOT NULL,
    resultado_operacion  VARCHAR(15)  NOT NULL,
    CONSTRAINT fk_auditoria_usuario FOREIGN KEY (id_usuario)
        REFERENCES usuario (id_usuario) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_auditoria_sesion FOREIGN KEY (id_pedido)
        REFERENCES pedido (id_pedido) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT ck_auditoria_resultado CHECK (resultado_operacion IN ('EXITOSO', 'RECHAZADO', 'ALERTA'))
);

-- Índices de rendimiento para RNF-01 (p95 <= 1,5 s con 35 clientes compradores simultáneos)
CREATE INDEX idx_sesion_ficha_fecha ON pedido (id_producto, fecha_sesion);
CREATE INDEX idx_token_sesion_vigente ON pedido_item (id_pedido, vigente);
CREATE INDEX idx_puntos_cliente ON puntos_historial (id_cliente, tipo_movimiento);

-- ============================================================================
-- INSERCIÓN DE DATOS DE VERIFICACIÓN (PRUEBA FUNCIONAL DE LAS 11 TABLAS)
-- ============================================================================

INSERT INTO sede_tostaduria VALUES (1, '9527', 'CENTRO DE LA INDUSTRIA, LA EMPRESA Y LOS SERVICIOS - CIES', '41 - REGIONAL HUILA', 'NEIVA', 'ACTIVO');

INSERT INTO usuario VALUES
(1, 1, 'CC', '10000001', 'Coordinador Academico CIES', 'admin@tanticocafe.co', '$2b$12$SalHashSeguraAdmin952700000000000000000000000000', 'ADMIN', 'Administracion Educativa', 0, NULL, 'ACTIVO'),
(2, 1, 'CC', '10000002', 'GestorComercial Lider ADSO', 'gestor@tanticocafe.co', '$2b$12$SalHashSeguraInst9527000000000000000000000000000', 'INSTRUCTOR', 'Ingenieria de Software', 0, NULL, 'ACTIVO'),
(3, 1, 'TI', '10000003', 'Cliente Vocero Ficha', 'embajador@tanticocafe.co', '$2b$12$SalHashSeguraApr19527000000000000000000000000000', 'APRENDIZ', 'ADSO', 1, NULL, 'ACTIVO'),
(4, 1, 'CC', '10000004', 'Cliente Integrante Dos', 'cliente2@tanticocafe.co', '$2b$12$SalHashSeguraApr29527000000000000000000000000000', 'APRENDIZ', 'ADSO', 0, 3, 'ACTIVO');

INSERT INTO telefono_usuario VALUES
(1, 3, '3105550101', 'MOVIL', 1),
(2, 3, '6088750101', 'FIJO', 0),
(3, 4, '3158880202', 'MOVIL', 1);

INSERT INTO categoria_cafe VALUES
(1, 1, 'AMB-302', 'Laboratorio de Desarrollo de Software 302', 35, '192.168.10.0/24', 'DISPONIBLE');

INSERT INTO producto_cafe VALUES
(1, 1, 2, '3413974', 'ANALISIS Y DESARROLLO DE SOFTWARE', 'TECNOLOGO', 'MANANA', '2026-02-09', '2028-05-08', 'EN_EJECUCION');

INSERT INTO usuario_favorito VALUES
(1, 3, '2026-02-09', 'EN_FORMACION', 'Vocero principal de la ficha'),
(1, 4, '2026-02-09', 'EN_FORMACION', 'Orientado por vocero id_usuario=3');

INSERT INTO pedido VALUES
(1, 1, 2, 1, '2026-11-27', '07:05:00', '09:00:00', '192.168.10.0/24', 'CERRADA');

INSERT INTO pedido_item VALUES
(1, 1, 1, 'SES1-SEQ1-1764245100', 'a8f5f167f44f4964e6c998dee827110c8b7f4b2a9d1e0c3f5a6b7c8d9e0f1a2b', '2026-11-27 07:05:00', '2026-11-27 07:05:30', 0);

INSERT INTO puntos_historial VALUES
(1, 1, 3, '2026-11-27 07:05:14', 'PRESENTE', 'QR_MOVIL', '192.168.10.45', NULL),
(2, 1, 4, '2026-11-27 07:08:10', 'CONTINGENCIA', 'MANUAL_INSTRUCTOR', '192.168.10.10', 'Cliente en aula con bateria agotada');

INSERT INTO alerta_inventario VALUES
(1, 1, 4, '2026-11-27', 3, 'PREVENTIVO', 'Acumula 3 unidades críticas de inventario / alertas en el trimestre; citacion preventiva', 'ABIERTA');

INSERT INTO auditoria_seguridad VALUES
(1, 3, 1, '2026-11-27 07:05:14', 'MARCACION_QR_EXITOSA', '192.168.10.45', 'Firma HMAC y subred 192.168.10.0/24 verificadas', 'EXITOSO'),
(2, 2, 1, '2026-11-27 07:08:10', 'AJUSTE_CONTINGENCIA', '192.168.10.10', 'Registro manual autorizado por instructor id=2', 'ALERTA');
