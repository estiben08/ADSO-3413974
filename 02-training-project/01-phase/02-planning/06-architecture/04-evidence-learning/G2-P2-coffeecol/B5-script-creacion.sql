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
    codigo_sede   VARCHAR(15)  NOT NULL,
    nombre_sede   VARCHAR(120) NOT NULL,
    regional        VARCHAR(60)  NOT NULL,
    ciudad_sede     VARCHAR(60)  NOT NULL,
    estado_sede   VARCHAR(15)  NOT NULL DEFAULT 'ACTIVO',
    CONSTRAINT uk_sede_codigo UNIQUE (codigo_sede),
    CONSTRAINT ck_sede_estado CHECK (estado_sede IN ('ACTIVO', 'INACTIVO'))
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
    area_comercial  VARCHAR(80)  NULL,
    es_embajador             INTEGER      NOT NULL DEFAULT 0,
    id_cliente_referente  INTEGER      NULL,
    estado_usuario        VARCHAR(15)  NOT NULL DEFAULT 'ACTIVO',
    CONSTRAINT uk_usuario_documento UNIQUE (numero_documento),
    CONSTRAINT uk_usuario_correo UNIQUE (correo_institucional),
    CONSTRAINT fk_usuario_sede FOREIGN KEY (id_sede)
        REFERENCES sede_tostaduria (id_sede) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_usuario_embajador FOREIGN KEY (id_cliente_referente)
        REFERENCES usuario (id_usuario) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT ck_usuario_tipo_doc CHECK (tipo_documento IN ('CC', 'TI', 'CE', 'PEP')),
    CONSTRAINT ck_usuario_rol CHECK (rol_sistema IN ('ADMIN', 'GESTOR', 'CLIENTE')),
    CONSTRAINT ck_usuario_embajador CHECK (es_embajador IN (0, 1)),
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
    codigo_categoria  VARCHAR(20)  NOT NULL,
    nombre_categoria  VARCHAR(100) NOT NULL,
    meta_unidades_mes  INTEGER      NOT NULL,
    codigo_slug_categoria VARCHAR(32)  NOT NULL,
    estado_ambiente  VARCHAR(15)  NOT NULL DEFAULT 'DISPONIBLE',
    CONSTRAINT uk_categoria_codigo UNIQUE (codigo_categoria),
    CONSTRAINT fk_categoria_sede FOREIGN KEY (id_sede)
        REFERENCES sede_tostaduria (id_sede) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT ck_categoria_meta CHECK (meta_unidades_mes > 0 AND meta_unidades_mes <= 120),
    CONSTRAINT ck_categoria_estado CHECK (estado_ambiente IN ('DISPONIBLE', 'MANTENIMIENTO', 'INACTIVO'))
);

-- 5. Tabla: producto_cafe
CREATE TABLE producto_cafe (
    id_producto             INTEGER      PRIMARY KEY,
    id_sede            INTEGER      NOT NULL,
    id_gestor_lider  INTEGER      NOT NULL,
    codigo_sku_cafe         VARCHAR(15)  NOT NULL,
    nombre_cafe_especial      VARCHAR(140) NOT NULL,
    tipo_tueste_grano      VARCHAR(30)  NOT NULL,
    presentacion_gramos  VARCHAR(20)  NOT NULL,
    fecha_inicio         DATE         NOT NULL,
    fecha_fin            DATE         NOT NULL,
    estado_producto      VARCHAR(15)  NOT NULL DEFAULT 'DISPONIBLE',
    CONSTRAINT uk_producto_sku UNIQUE (codigo_sku_cafe),
    CONSTRAINT fk_producto_sede FOREIGN KEY (id_sede)
        REFERENCES sede_tostaduria (id_sede) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_producto_gestor FOREIGN KEY (id_gestor_lider)
        REFERENCES usuario (id_usuario) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT ck_producto_tueste CHECK (tipo_tueste_grano IN ('CLARO', 'MEDIO', 'OSCURO', 'CAPSULAS', 'ORIGEN_ESPECIAL')),
    CONSTRAINT ck_producto_presentacion CHECK (presentacion_gramos IN ('100G', '150G', '200G', '250G', '500G', '1000G', 'CAJA_X10')),
    CONSTRAINT ck_ficha_fechas CHECK (fecha_fin >= fecha_inicio),
    CONSTRAINT ck_producto_estado CHECK (estado_producto IN ('DISPONIBLE', 'AGOTADO', 'DESCONTINUADO'))
);

-- 6. Tabla: usuario_favorito (Tabla intermedia N:M con llave primaria compuesta)
CREATE TABLE usuario_favorito (
    id_producto               INTEGER      NOT NULL,
    id_cliente            INTEGER      NOT NULL,
    fecha_vinculacion      DATE         NOT NULL,
    nivel_preferencia       VARCHAR(20)  NOT NULL DEFAULT 'FAVORITO_ACTIVO',
    nota_preferencia  VARCHAR(200) NULL,
    CONSTRAINT pk_usuario_favorito PRIMARY KEY (id_producto, id_cliente),
    CONSTRAINT fk_usuario_favorito FOREIGN KEY (id_producto)
        REFERENCES producto_cafe (id_producto) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_favorito_cliente FOREIGN KEY (id_cliente)
        REFERENCES usuario (id_usuario) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT ck_favorito_estado CHECK (nivel_preferencia IN ('FAVORITO_ACTIVO', 'ARCHIVADO', 'CANCELADO', 'TRASLADADO'))
);

-- 7. Tabla: pedido
CREATE TABLE pedido (
    id_pedido       INTEGER     PRIMARY KEY,
    id_producto        INTEGER     NOT NULL,
    id_gestor   INTEGER     NOT NULL,
    id_categoria     INTEGER     NOT NULL,
    fecha_pedido    DATE        NOT NULL,
    hora_creacion   TIME        NOT NULL,
    hora_despacho     TIME        NULL,
    metodo_envio_ciudad  VARCHAR(32) NOT NULL,
    estado_pedido   VARCHAR(15) NOT NULL DEFAULT 'ACTIVA',
    CONSTRAINT fk_sesion_ficha FOREIGN KEY (id_producto)
        REFERENCES producto_cafe (id_producto) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_pedido_gestor FOREIGN KEY (id_gestor)
        REFERENCES usuario (id_usuario) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_sesion_ambiente FOREIGN KEY (id_categoria)
        REFERENCES categoria_cafe (id_categoria) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT ck_sesion_horas CHECK (hora_despacho IS NULL OR hora_despacho >= hora_creacion),
    CONSTRAINT ck_sesion_estado CHECK (estado_pedido IN ('ACTIVA', 'CERRADA', 'EXPIRADA'))
);

-- 8. Tabla: pedido_item (Entidad débil dependiente de pedido)
CREATE TABLE pedido_item (
    id_pedido_item            INTEGER      PRIMARY KEY,
    id_pedido              INTEGER      NOT NULL,
    numero_linea       INTEGER      NOT NULL,
    codigo_item_sku          VARCHAR(160) NOT NULL,
    hash_verificacion_precio      VARCHAR(64)  NOT NULL,
    fecha_hora_emision     DATETIME     NOT NULL,
    fecha_hora_expiracion  DATETIME     NOT NULL,
    vigente                INTEGER      NOT NULL DEFAULT 1,
    CONSTRAINT uk_codigo_item_sku UNIQUE (codigo_item_sku),
    CONSTRAINT uk_token_sesion_secuencia UNIQUE (id_pedido, numero_linea),
    CONSTRAINT fk_token_sesion FOREIGN KEY (id_pedido)
        REFERENCES pedido (id_pedido) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT ck_token_secuencia CHECK (numero_linea >= 1),
    CONSTRAINT ck_token_expiracion CHECK (fecha_hora_expiracion > fecha_hora_emision),
    CONSTRAINT ck_token_vigente CHECK (vigente IN (0, 1))
);

-- 9. Tabla: puntos_historial
CREATE TABLE puntos_historial (
    id_movimiento           INTEGER      PRIMARY KEY,
    id_pedido             INTEGER      NOT NULL,
    id_cliente           INTEGER      NOT NULL,
    fecha_hora_movimiento  DATETIME     NOT NULL,
    tipo_movimiento     VARCHAR(20)  NOT NULL,
    modalidad_registro    VARCHAR(20)  NOT NULL,
    ip_origen_cliente    VARCHAR(45)  NOT NULL,
    observacion_movimiento   VARCHAR(200) NULL,
    CONSTRAINT uk_puntos_pedido_cliente UNIQUE (id_pedido, id_cliente),
    CONSTRAINT fk_registro_sesion FOREIGN KEY (id_pedido)
        REFERENCES pedido (id_pedido) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_puntos_cliente FOREIGN KEY (id_cliente)
        REFERENCES usuario (id_usuario) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT ck_registro_estado CHECK (tipo_movimiento IN ('ACUMULADO', 'CANJEADO', 'BONIFICADO', 'EXPIRADO')),
    CONSTRAINT ck_registro_modalidad CHECK (modalidad_registro IN ('COMPRA_WEB', 'CANJE_PUNTOS', 'BONO_CUMPLEANOS'))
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
CREATE INDEX idx_pedido_producto_fecha ON pedido (id_producto, fecha_pedido);
CREATE INDEX idx_token_sesion_vigente ON pedido_item (id_pedido, vigente);
CREATE INDEX idx_puntos_cliente ON puntos_historial (id_cliente, tipo_movimiento);

-- ============================================================================
-- INSERCIÓN DE DATOS DE VERIFICACIÓN (PRUEBA FUNCIONAL DE LAS 11 TABLAS)
-- ============================================================================

INSERT INTO sede_tostaduria VALUES (1, '9527', 'SEDE PRINCIPAL TOSTADURIA Y TIENDA TANTICO CAFE NEIVA', '41 - REGIONAL HUILA', 'NEIVA', 'ACTIVO');

INSERT INTO usuario VALUES
(1, 1, 'CC', '10000001', 'Administrador General CoffeeCol', 'admin@tanticocafe.co', '$2b$12$SalHashSeguraAdmin952700000000000000000000000000', 'ADMIN', 'Administracion Educativa', 0, NULL, 'ACTIVO'),
(2, 1, 'CC', '10000002', 'Gestor Comercial Tantico Cafe', 'gestor@tanticocafe.co', '$2b$12$SalHashSeguraInst9527000000000000000000000000000', 'GESTOR', 'Ingenieria de Software', 0, NULL, 'ACTIVO'),
(3, 1, 'TI', '10000003', 'Cliente Embajador Nivel Oro', 'embajador@tanticocafe.co', '$2b$12$SalHashSeguraApr19527000000000000000000000000000', 'CLIENTE', 'ADSO', 1, NULL, 'ACTIVO'),
(4, 1, 'CC', '10000004', 'Cliente Registrado Nivel Plata', 'cliente2@tanticocafe.co', '$2b$12$SalHashSeguraApr29527000000000000000000000000000', 'CLIENTE', 'ADSO', 0, 3, 'ACTIVO');

INSERT INTO telefono_usuario VALUES
(1, 3, '3105550101', 'MOVIL', 1),
(2, 3, '6088750101', 'FIJO', 0),
(3, 4, '3158880202', 'MOVIL', 1);

INSERT INTO categoria_cafe VALUES
(1, 1, 'CAT-ORIGEN-HUILA', 'Categoría Café de Origen Especial del Huila', 35, 'ENVIO_NACIONAL_HUILA', 'DISPONIBLE');

INSERT INTO producto_cafe VALUES
(1, 1, 2, '3413974', 'GEISHA HUILA WASHED 250G - TANTICO CAFE', 'ORIGEN_ESPECIAL', '250G', '2026-02-09', '2028-05-08', 'DISPONIBLE');

INSERT INTO usuario_favorito VALUES
(1, 3, '2026-02-09', 'FAVORITO_ACTIVO', 'Cliente embajador nivel Oro de CoffeeCol'),
(1, 4, '2026-02-09', 'FAVORITO_ACTIVO', 'Referido por cliente embajador id_usuario=3');

INSERT INTO pedido VALUES
(1, 1, 2, 1, '2026-11-27', '07:05:00', '09:00:00', 'ENVIO_NACIONAL_HUILA', 'CERRADA');

INSERT INTO pedido_item VALUES
(1, 1, 1, 'ITEM-PED1-GEISHA-250G', 'a8f5f167f44f4964e6c998dee827110c8b7f4b2a9d1e0c3f5a6b7c8d9e0f1a2b', '2026-11-27 07:05:00', '2026-11-27 07:05:30', 0);

INSERT INTO puntos_historial VALUES
(1, 1, 3, '2026-11-27 07:05:14', 'ACUMULADO', 'COMPRA_WEB', '181.54.22.10', NULL),
(2, 1, 4, '2026-11-27 07:08:10', 'CANJEADO', 'CANJE_PUNTOS', '181.54.22.15', 'Canje de 300 puntos por 10% descuento en pedido');

INSERT INTO alerta_inventario VALUES
(1, 1, 4, '2026-11-27', 3, 'PREVENTIVO', 'Acumula 3 unidades críticas de inventario / alertas en el trimestre; citacion preventiva', 'ABIERTA');

INSERT INTO auditoria_seguridad VALUES
(1, 3, 1, '2026-11-27 07:05:14', 'CHECKOUT_PEDIDO_EXITOSO', '181.54.22.10', 'Precios reales en servidor y token JWT verificados', 'EXITOSO'),
(2, 2, 1, '2026-11-27 07:08:10', 'CANJE_PUNTOS_FIDELIZACION', '181.54.22.15', 'Canje de puntos aplicado en pedido confirmado', 'ALERTA');
