# B4 · Diccionario de Datos del Modelo Lógico Relacional

**Proyecto:** Plataforma E-Commerce de Café de Especialidad del Huila — CoffeeCol / Tantico Café (`coffeecol`)  
**Autor (GitHub):** `@estiben08` · **Ficha:** 3413974  
**RAP asociado:** 593101 (02) · Crea el diccionario de datos de acuerdo con el modelo lógico (Criterio 4).

---

## 1. Estándar de Nombrado Declarado

- **Nombres de tablas:** Sustantivos en singular y formato `snake_case` en minúsculas (`sede_tostaduria`, `usuario`, `telefono_usuario`, `categoria_cafe`, `producto_cafe`, `usuario_favorito`, `pedido`, `pedido_item`, `puntos_historial`, `alerta_inventario`, `auditoria_seguridad`).
- **Llaves primarias (`PK`):** Prefijo `id_<entidad>` (o llave compuesta `(id_producto, id_cliente)` en `usuario_favorito`).
- **Llaves foráneas (`FK`):** Prefijo `id_<entidad_referenciada_o_rol>` con restricción explícita `fk_<tabla>_<destino>`.
- **Restricciones de unicidad y dominio:** Prefijos `uk_<tabla>_<columna>` y `ck_<tabla>_<regla>`.
- **Consistencia 1:1:** Los nombres de las 11 tablas, las 76 columnas, sus tipos de datos, tamaños y restricciones coinciden **exactamente** con el modelo lógico [`B2-modelo-logico-relacional.md`](./B2-modelo-logico-relacional.md) y el script ejecutable [`B5-script-creacion.sql`](./B5-script-creacion.sql).

---

## 2. Diccionario Completo de las 11 Tablas (100 % de Tablas y Columnas)

### Tabla 1: `sede_tostaduria`
Almacena las sedes o centros regionales del SENA donde operan los ambientes y las fichas.

| Tabla | Columna | Tipo | Tamaño | Restricciones | Dominio / Regla de Negocio |
|---|---|---|---|---|---|
| `sede_tostaduria` | `id_sede` | `INTEGER` | n/a | `PRIMARY KEY`, autoincremental | Entero positivo identificador único del centro |
| `sede_tostaduria` | `codigo_sede` | `VARCHAR` | `15` | `NOT NULL`, `UNIQUE` (`uk_sede_codigo`) | Código institucional SENA del centro (ej. `'9527'`) |
| `sede_tostaduria` | `nombre_sede` | `VARCHAR` | `120` | `NOT NULL` | Denominación oficial de la sede o tostaduría de CoffeeCol (Neiva / Pitalito) |
| `sede_tostaduria` | `regional` | `VARCHAR` | `60` | `NOT NULL` | Regional SENA a la que pertenece (ej. `'41 - REGIONAL HUILA'`) |
| `sede_tostaduria` | `ciudad_sede` | `VARCHAR` | `60` | `NOT NULL` | Municipio sede del centro (ej. `'NEIVA'`) |
| `sede_tostaduria` | `estado_sede` | `VARCHAR` | `15` | `NOT NULL`, `DEFAULT 'ACTIVO'`, `CHECK (estado_sede IN ('ACTIVO', 'INACTIVO'))` | Estado operativo del centro |

### Tabla 2: `usuario`
Almacena las personas vinculadas al sistema (`ADMIN`, `GESTOR`, `CLIENTE`) con soporte de relación recursiva de cliente embajador referente.

| Tabla | Columna | Tipo | Tamaño | Restricciones | Dominio / Regla de Negocio |
|---|---|---|---|---|---|
| `usuario` | `id_usuario` | `INTEGER` | n/a | `PRIMARY KEY`, autoincremental | Entero positivo identificador único del usuario |
| `usuario` | `id_sede` | `INTEGER` | n/a | `NOT NULL`, `FK → sede_tostaduria(id_sede) ON DELETE RESTRICT` | Sede principal de CoffeeCol a la que está asociado el usuario |
| `usuario` | `tipo_documento` | `VARCHAR` | `5` | `NOT NULL`, `CHECK (tipo_documento IN ('CC', 'TI', 'CE', 'PEP'))` | Tipo de documento de identidad válido en Colombia |
| `usuario` | `numero_documento` | `VARCHAR` | `20` | `NOT NULL`, `UNIQUE` (`uk_usuario_documento`) | Número de documento sin espacios ni puntos |
| `usuario` | `nombre_completo` | `VARCHAR` | `120` | `NOT NULL` | Nombres y apellidos completos de la persona |
| `usuario` | `correo_institucional` | `VARCHAR` | `120` | `NOT NULL`, `UNIQUE` (`uk_usuario_correo`) | Correo institucional o registrado para notificaciones |
| `usuario` | `password_hash` | `VARCHAR` | `255` | `NOT NULL` | Hash criptográfico con sal (`bcrypt` / `Argon2id`); nunca texto plano |
| `usuario` | `rol_sistema` | `VARCHAR` | `15` | `NOT NULL`, `CHECK (rol_sistema IN ('ADMIN', 'GESTOR', 'CLIENTE'))` | Rol principal de autorización en el sistema |
| `usuario` | `area_comercial` | `VARCHAR` | `80` | `NULL` | Área técnica del gestor comercial o programa del cliente |
| `usuario` | `es_embajador` | `INTEGER` | `1` | `NOT NULL`, `DEFAULT 0`, `CHECK (es_embajador IN (0, 1))` | Indicador booleano (`1` = embajador de ficha, `0` = no) |
| `usuario` | `id_cliente_referente` | `INTEGER` | n/a | `NULL`, `FK → usuario(id_usuario) ON DELETE SET NULL` | Relación recursiva hacia el cliente embajador que lo orienta |
| `usuario` | `estado_usuario` | `VARCHAR` | `15` | `NOT NULL`, `DEFAULT 'ACTIVO'`, `CHECK (estado_usuario IN ('ACTIVO', 'INACTIVO', 'SUSPENDIDO'))` | Estado de habilitación de la cuenta (`RF-01`) |

### Tabla 3: `telefono_usuario`
Resuelve en 1FN el atributo multivaluado de teléfonos de contacto de un usuario.

| Tabla | Columna | Tipo | Tamaño | Restricciones | Dominio / Regla de Negocio |
|---|---|---|---|---|---|
| `telefono_usuario` | `id_telefono` | `INTEGER` | n/a | `PRIMARY KEY`, autoincremental | Identificador único del teléfono registrado |
| `telefono_usuario` | `id_usuario` | `INTEGER` | n/a | `NOT NULL`, `FK → usuario(id_usuario) ON DELETE CASCADE` | Usuario titular de la línea telefónica |
| `telefono_usuario` | `numero_telefono` | `VARCHAR` | `20` | `NOT NULL`, `UNIQUE (id_usuario, numero_telefono)` | Número telefónico de contacto (solo dígitos/prefijo) |
| `telefono_usuario` | `tipo_telefono` | `VARCHAR` | `15` | `NOT NULL`, `DEFAULT 'MOVIL'`, `CHECK (tipo_telefono IN ('MOVIL', 'FIJO', 'EMERGENCIA'))` | Clasificación del número de contacto |
| `telefono_usuario` | `es_principal` | `INTEGER` | `1` | `NOT NULL`, `DEFAULT 1`, `CHECK (es_principal IN (0, 1))` | `1` si es el número principal, `0` si es secundario |

### Tabla 4: `categoria_cafe`
Almacena las tienda CoffeeCols o laboratorios físicos y su rango de tarifa y precios en servidor local autorizada para validación Transaccional Antifraude (`RF-08`).

| Tabla | Columna | Tipo | Tamaño | Restricciones | Dominio / Regla de Negocio |
|---|---|---|---|---|---|
| `categoria_cafe` | `id_categoria` | `INTEGER` | n/a | `PRIMARY KEY`, autoincremental | Identificador único del categoría de café de especialidad |
| `categoria_cafe` | `id_sede` | `INTEGER` | n/a | `NOT NULL`, `FK → sede_tostaduria(id_sede) ON DELETE RESTRICT` | Sede de tostaduría que administra y despacha la categoría de café |
| `categoria_cafe` | `codigo_categoria` | `VARCHAR` | `20` | `NOT NULL`, `UNIQUE` (`uk_categoria_codigo`) | Código identificador único de la categoría de café (ej. 'CAT-ORIGEN-HUILA') (ej. `'CAT-ORIGEN-HUILA'`) |
| `categoria_cafe` | `nombre_categoria` | `VARCHAR` | `100` | `NOT NULL` | Nombre comercial de la categoría de café en la tienda |
| `categoria_cafe` | `meta_unidades_mes` | `INTEGER` | n/a | `NOT NULL`, `CHECK (meta_unidades_mes > 0 AND meta_unidades_mes <= 120)` | Meta o capacidad mensual de unidades en vitrina para la categoría |
| `categoria_cafe` | `codigo_slug_categoria` | `VARCHAR` | `32` | `NOT NULL` | Slug de enrutamiento y política de envío aplicable a la categoría (ej. `'ENVIO_NACIONAL_HUILA'`) |
| `categoria_cafe` | `estado_ambiente` | `VARCHAR` | `15` | `NOT NULL`, `DEFAULT 'DISPONIBLE'`, `CHECK (estado_ambiente IN ('DISPONIBLE', 'MANTENIMIENTO', 'INACTIVO'))` | Disponibilidad operativa del ambiente |

### Tabla 5: `producto_cafe`
Almacena el catálogo de cafés colombianos de especialidad con su categoría, tipo de tueste, presentación y estado (`RF-02`).

| Tabla | Columna | Tipo | Tamaño | Restricciones | Dominio / Regla de Negocio |
|---|---|---|---|---|---|
| `producto_cafe` | `id_producto` | `INTEGER` | n/a | `PRIMARY KEY`, autoincremental | Identificador interno de la ficha |
| `producto_cafe` | `id_sede` | `INTEGER` | n/a | `NOT NULL`, `FK → sede_tostaduria(id_sede) ON DELETE RESTRICT` | Sede de tostaduría donde se procesa y almacena el lote de café |
| `producto_cafe` | `id_gestor_lider` | `INTEGER` | n/a | `NOT NULL`, `FK → usuario(id_usuario) ON DELETE RESTRICT` | GestorComercial líder o embajador técnico asignado a la ficha |
| `producto_cafe` | `codigo_sku_cafe` | `VARCHAR` | `15` | `NOT NULL`, `UNIQUE` (`uk_producto_sku`) | Código SKU único del producto de café en el catálogo |
| `producto_cafe` | `nombre_cafe_especial` | `VARCHAR` | `140` | `NOT NULL` | Nombre comercial del café de especialidad (ej. `'GEISHA HUILA WASHED 250G'`) |
| `producto_cafe` | `tipo_tueste_grano` | `VARCHAR` | `30` | `NOT NULL`, `CHECK (tipo_tueste_grano IN ('ORIGEN_ESPECIAL', 'TECNICO', 'OPERARIO', 'COMPLEMENTARIA'))` | Clasificación de tueste o formato (`CLARO`, `MEDIO`, `OSCURO`, `CAPSULAS`, `ORIGEN_ESPECIAL`) |
| `producto_cafe` | `jornada` | `VARCHAR` | `20` | `NOT NULL`, `CHECK (jornada IN ('250G', 'TARDE', 'NOCHE', 'MIXTA', 'FINES_SEMANA'))` | Presentación comercial en gramos o unidades (`100G`, `250G`, `500G`, `CAJA_X10`) |
| `producto_cafe` | `fecha_inicio` | `DATE` | n/a | `NOT NULL` | Fecha de inicio de la etapa comercial (`AAAA-MM-DD`) |
| `producto_cafe` | `fecha_fin` | `DATE` | n/a | `NOT NULL`, `CHECK (fecha_fin >= fecha_inicio)` | Fecha de finalización prevista de la ficha |
| `producto_cafe` | `estado_producto` | `VARCHAR` | `15` | `NOT NULL`, `DEFAULT 'DISPONIBLE'`, `CHECK (estado_producto IN ('DISPONIBLE', 'FINALIZADA', 'CANCELADA'))` | Estado comercial del producto en catálogo (`DISPONIBLE`, `AGOTADO`, `DESCONTINUADO`) |

### Tabla 6: `usuario_favorito`
Tabla intermedia asociativa que resuelve la relación `N:M` entre `producto_cafe` y `usuario` (cliente registrado) (`RF-03`).

| Tabla | Columna | Tipo | Tamaño | Restricciones | Dominio / Regla de Negocio |
|---|---|---|---|---|---|
| `usuario_favorito` | `id_producto` | `INTEGER` | n/a | `PRIMARY KEY (compuesta)`, `NOT NULL`, `FK → producto_cafe(id_producto) ON DELETE RESTRICT` | Ficha en la que se inscribe el cliente registrado |
| `usuario_favorito` | `id_cliente` | `INTEGER` | n/a | `PRIMARY KEY (compuesta)`, `NOT NULL`, `FK → usuario(id_usuario) ON DELETE RESTRICT` | Cliente inscrito en la ficha |
| `usuario_favorito` | `fecha_vinculacion` | `DATE` | n/a | `NOT NULL` | Fecha oficial de lista de favoritos del cliente en la ficha |
| `usuario_favorito` | `nivel_preferencia` | `VARCHAR` | `20` | `NOT NULL`, `DEFAULT 'FAVORITO_ACTIVO'`, `CHECK (nivel_preferencia IN ('FAVORITO_ACTIVO', 'ARCHIVADO', 'CANCELADO', 'TRASLADADO'))` | Estado académico del cliente dentro de la ficha |
| `usuario_favorito` | `nota_preferencia` | `VARCHAR` | `200` | `NULL` | Nota opcional sobre traslado o novedad de lista de favoritos |

### Tabla 7: `pedido`
Representa cada jornada de compra y fidelización de café de especialidad abierta por un gestor comercial en un ambiente para una ficha (`RF-04`, `RF-11`).

| Tabla | Columna | Tipo | Tamaño | Restricciones | Dominio / Regla de Negocio |
|---|---|---|---|---|---|
| `pedido` | `id_pedido` | `INTEGER` | n/a | `PRIMARY KEY`, autoincremental | Identificador único de la sesión de compra y fidelización |
| `pedido` | `id_producto` | `INTEGER` | n/a | `NOT NULL`, `FK → producto_cafe(id_producto) ON DELETE RESTRICT` | Producto de café principal asociado a la orden de compra |
| `pedido` | `id_gestor` | `INTEGER` | n/a | `NOT NULL`, `FK → usuario(id_usuario) ON DELETE RESTRICT` | GestorComercial que apertura y dirige la sesión |
| `pedido` | `id_categoria` | `INTEGER` | n/a | `NOT NULL`, `FK → categoria_cafe(id_categoria) ON DELETE RESTRICT` | Ambiente físico donde se desarrolla la clase |
| `pedido` | `fecha_pedido` | `DATE` | n/a | `NOT NULL` | Fecha calendario de la sesión (`AAAA-MM-DD`) |
| `pedido` | `hora_creacion` | `TIME` | n/a | `NOT NULL` | Hora exacta en que el gestor comercial activa la sesión (`HH:MM:SS`) |
| `pedido` | `hora_despacho` | `TIME` | n/a | `NULL`, `CHECK (hora_despacho IS NULL OR hora_despacho >= hora_creacion)` | Hora de cierre de la ventana de compra y fidelización |
| `pedido` | `metodo_envio_ciudad` | `VARCHAR` | `32` | `NOT NULL` | Prefijo o tarifa y precios en servidor capturada al abrir la sesión (`RN-01`) |
| `pedido` | `estado_pedido` | `VARCHAR` | `15` | `NOT NULL`, `DEFAULT 'ACTIVA'`, `CHECK (estado_pedido IN ('ACTIVA', 'CERRADA', 'EXPIRADA'))` | Estado operativo de la ventana de compra y fidelización (`RN-03`) |

### Tabla 8: `pedido_item`
Almacena las secuencias de pedidos en línea con recálculo de precios en servidor y puntos firmados con `HMAC-SHA256` que registran cada línea de café con su precio real verificado durante una sesión (`RF-05`, `RF-06`).

| Tabla | Columna | Tipo | Tamaño | Restricciones | Dominio / Regla de Negocio |
|---|---|---|---|---|---|
| `pedido_item` | `id_pedido_item` | `INTEGER` | n/a | `PRIMARY KEY`, autoincremental | Identificador técnico del registro de ítem de pedido y token JWT |
| `pedido_item` | `id_pedido` | `INTEGER` | n/a | `NOT NULL`, `FK → pedido(id_pedido) ON DELETE CASCADE` | Sesión propietaria del token (dependencia de entidad débil) |
| `pedido_item` | `numero_linea` | `INTEGER` | n/a | `NOT NULL`, `CHECK (numero_linea >= 1)`, `UNIQUE (id_pedido, numero_linea)` | Número consecutivo de línea o ítem dentro del pedido (`1, 2, 3...`) |
| `pedido_item` | `codigo_item_sku` | `VARCHAR` | `160` | `NOT NULL`, `UNIQUE` (`uk_codigo_item_sku`) | Cadena codificada en el Checkout/JWT (`sesion + secuencia + timestamp`) |
| `pedido_item` | `hash_verificacion_precio` | `VARCHAR` | `64` | `NOT NULL` | Firma hexadecimal de 64 caracteres `HMAC-SHA256` (`RNF-02`) |
| `pedido_item` | `fecha_hora_emision` | `DATETIME` | n/a | `NOT NULL` | Marca temporal exacta de generación del pedido en checkout |
| `pedido_item` | `fecha_hora_expiracion` | `DATETIME` | n/a | `NOT NULL`, `CHECK (fecha_hora_expiracion > fecha_hora_emision)` | Marca temporal de validación de reserva de inventario del ítem |
| `pedido_item` | `vigente` | `INTEGER` | `1` | `NOT NULL`, `DEFAULT 1`, `CHECK (vigente IN (0, 1))` | `1` si la línea del pedido está activa y confirmada; `0` si fue anulada |

### Tabla 9: `puntos_historial`
Almacena la compra y fidelización individual de cada cliente registrado por sesión, impidiendo duplicados (`RF-07`, `RF-08`, `RF-09`, `RF-10`, `RF-11`).

| Tabla | Columna | Tipo | Tamaño | Restricciones | Dominio / Regla de Negocio |
|---|---|---|---|---|---|
| `puntos_historial` | `id_movimiento` | `INTEGER` | n/a | `PRIMARY KEY`, autoincremental | Identificador único del asiento de compra y fidelización |
| `puntos_historial` | `id_pedido` | `INTEGER` | n/a | `NOT NULL`, `FK → pedido(id_pedido) ON DELETE RESTRICT`, `UNIQUE (id_pedido, id_cliente)` | Sesión de compra y fidelización a la que corresponde el registro |
| `puntos_historial` | `id_cliente` | `INTEGER` | n/a | `NOT NULL`, `FK → usuario(id_usuario) ON DELETE RESTRICT`, `UNIQUE (id_pedido, id_cliente)` | Cliente evaluado (`RN-02`: máximo 1 registro por sesión) |
| `puntos_historial` | `fecha_hora_movimiento` | `DATETIME` | n/a | `NOT NULL` | Fecha y hora exacta de marcación o consolidación |
| `puntos_historial` | `tipo_movimiento` | `VARCHAR` | `20` | `NOT NULL`, `CHECK (tipo_movimiento IN ('ACUMULADO', 'CANJEADO', 'BONIFICADO', 'EXPIRADO'))` | Estado final de compra y fidelización en la jornada |
| `puntos_historial` | `modalidad_registro` | `VARCHAR` | `20` | `NOT NULL`, `CHECK (modalidad_registro IN ('COMPRA_WEB', 'CANJE_PUNTOS', 'BONO_CUMPLEANOS'))` | Canal por el que se generó el registro |
| `puntos_historial` | `ip_origen_cliente` | `VARCHAR` | `45` | `NOT NULL` | Dirección IP desde la cual se realizó la marcación |
| `puntos_historial` | `observacion_movimiento` | `VARCHAR` | `200` | `NULL` | Justificación obligatoria cuando `modalidad_registro = 'CANJE_PUNTOS'` (`RN-05`) |

### Tabla 10: `alerta_inventario`
Almacena las alertas tempranas de riesgo de quiebre de stock / abandono de compra generadas al acumular 3 o más unidades críticas de inventario / alertas (`RF-13`, `RN-06`).

| Tabla | Columna | Tipo | Tamaño | Restricciones | Dominio / Regla de Negocio |
|---|---|---|---|---|---|
| `alerta_inventario` | `id_alerta` | `INTEGER` | n/a | `PRIMARY KEY`, autoincremental | Identificador único de la alerta temprana |
| `alerta_inventario` | `id_producto` | `INTEGER` | n/a | `NOT NULL`, `FK → producto_cafe(id_producto) ON DELETE RESTRICT` | Ficha en la que se acumularon las unidades críticas de inventario / alertas |
| `alerta_inventario` | `id_cliente` | `INTEGER` | n/a | `NOT NULL`, `FK → usuario(id_usuario) ON DELETE RESTRICT` | Cliente en riesgo de quiebre de stock / abandono de compra |
| `alerta_inventario` | `fecha_generacion` | `DATE` | n/a | `NOT NULL` | Fecha en que se alcanzó o superó el umbral |
| `alerta_inventario` | `stock_minimo_alerta` | `INTEGER` | n/a | `NOT NULL`, `CHECK (stock_minimo_alerta >= 3)` | Conteo de alertas de stock acumuladas que disparó la alerta (`RN-06`) |
| `alerta_inventario` | `nivel_riesgo` | `VARCHAR` | `20` | `NOT NULL`, `CHECK (nivel_riesgo IN ('PREVENTIVO', 'ALTO', 'CRITICO'))` | Severidad de la alerta para Tostaduría y Abastecimiento CoffeeCol |
| `alerta_inventario` | `observacion_seguimiento` | `VARCHAR` | `200` | `NOT NULL` | Detalle del hallazgo y acción de seguimiento recomendada |
| `alerta_inventario` | `estado_alerta` | `VARCHAR` | `15` | `NOT NULL`, `DEFAULT 'ABIERTA'`, `CHECK (estado_alerta IN ('ABIERTA', 'EN_GESTION', 'CERRADA'))` | Estado de gestión de la alerta |

### Tabla 11: `auditoria_seguridad`
Registra de manera inmutable los eventos de seguridad, intentos de procesamiento de checkout rechazados (por IP externa, Checkout/JWT expirado o duplicado) y ajustes manuales (`RF-08`, `RF-09`, `RF-10`, `RNF-02`).

| Tabla | Columna | Tipo | Tamaño | Restricciones | Dominio / Regla de Negocio |
|---|---|---|---|---|---|
| `auditoria_seguridad` | `id_auditoria` | `INTEGER` | n/a | `PRIMARY KEY`, autoincremental | Identificador secuencial del evento de auditoría |
| `auditoria_seguridad` | `id_usuario` | `INTEGER` | n/a | `NULL`, `FK → usuario(id_usuario) ON DELETE SET NULL` | Usuario involucrado (nulo si el intento fue anónimo/fallido) |
| `auditoria_seguridad` | `id_pedido` | `INTEGER` | n/a | `NULL`, `FK → pedido(id_pedido) ON DELETE SET NULL` | Sesión asociada al evento (si aplica) |
| `auditoria_seguridad` | `fecha_hora_evento` | `DATETIME` | n/a | `NOT NULL` | Marca de tiempo exacta del evento |
| `auditoria_seguridad` | `tipo_evento` | `VARCHAR` | `40` | `NOT NULL` | Categoría (`'LOGIN_OK'`, `'RECHAZO_PRECIO_ALTERADO'`, `'RECHAZO_JWT_EXPIRADO'`, `'CANJE_PUNTOS_FIDELIZACION'`) |
| `auditoria_seguridad` | `ip_origen` | `VARCHAR` | `45` | `NOT NULL` | Dirección IPv4/IPv6 de origen de la petición |
| `auditoria_seguridad` | `detalle_evento` | `VARCHAR` | `250` | `NOT NULL` | Descripción técnica o causal del evento registrado |
| `auditoria_seguridad` | `resultado_operacion` | `VARCHAR` | `15` | `NOT NULL`, `CHECK (resultado_operacion IN ('EXITOSO', 'RECHAZADO', 'ALERTA'))` | Resultado de control del evento |
