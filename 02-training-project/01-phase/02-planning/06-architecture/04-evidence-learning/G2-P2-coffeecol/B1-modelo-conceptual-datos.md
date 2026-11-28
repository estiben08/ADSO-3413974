# B1 · Modelo Conceptual de Datos Ajustado a Base de Datos Relacional

**Proyecto:** Plataforma E-Commerce de Café de Especialidad del Huila — CoffeeCol / Tantico Café (`coffeecol`)  
**Autor (GitHub):** `@estiben08` · **Ficha:** 3413974  
**RAP asociado:** 593101 (02) · Genera el modelo conceptual de acuerdo con el tipo de base de datos seleccionada y las especificaciones del análisis (Criterio 1).

---

## 1. Archivos del Modelo Conceptual

- **Fuente editable Draw.io:** [`B1-modelo-conceptual.drawio`](./B1-modelo-conceptual.drawio)
- **Imagen vectorial SVG:** [`B1-modelo-conceptual.svg`](./B1-modelo-conceptual.svg)
- **Imagen PNG:** [`B1-modelo-conceptual.png`](./B1-modelo-conceptual.png)

![Modelo Conceptual de Datos B1](./B1-modelo-conceptual.svg)

---

## 2. Ajuste respecto al Análisis (Guía 1) y Justificación del Tipo de Base de Datos

De acuerdo con la sección 1.1 de `Rubricas_G2.md`, el modelo conceptual elaborado en la Guía 1 se reutiliza y ajusta aquí a las especificaciones del diseño relacional:
1. **Incorporación de las entidades de configuración institucional y auditoría (`SEDE_TOSTADURIA` y `AUDITORIA_SEGURIDAD`):** En la fase de diseño se separó `SEDE_TOSTADURIA` (que en `SRS_CoffeeCol_TanticoCafe.docx` y `coffeecol.sql` aparecía como un atributo de texto `centro` repetido en cada usuario) para eliminar redundancia transitiva (3FN), y se formalizó `AUDITORIA_SEGURIDAD` para soportar la trazabilidad inmutable de rechazos de IP/HMAC (`RF-08`, `RF-09`) y ajustes manuales (`RF-10`).
2. **Identificación explícita de atributo multivaluado (`telefonos_contacto` en `USUARIO`):** Se marca explícitamente como atributo multivaluado en el modelo conceptual para su transformación formal a la tabla `telefono_usuario` en el modelo lógico (`B2`).
3. **Justificación del motor relacional (MySQL 8.0 / SQL ANSI):** El dominio exige atomicidad y consistencia inmediata al validar 35 checkouts de pedidos simultáneos en una ventana de tiempo real, integridad referencial estricta entre sesiones, ítems de pedido y tokens JWT y compras y movimientos de puntos, y unicidad compuesta `(sesion, cliente registrado)` garantizada por el motor.

---

## 3. Catálogo de Entidades Conceptuales, Cardinalidades `(mín, máx)`, Verbos y Trazabilidad

Se modelan **9 entidades conceptuales** (superando el mínimo exigible de 6), con notación consistente **Pata de Gallo (*Crow's Foot*) + `(mín, máx)`**:

| # | Entidad Conceptual | Identificador Conceptual | Atributos Principales | Relaciones, Verbos y Cardinalidades `(mín, máx)` | Requisito(s) que Soporta |
|---|---|---|---|---|---|
| 1 | **`SEDE_TOSTADURIA`** | `codigo_sede` | `nombre_sede`, `regional`, `ciudad_sede` | - `agrupa` → `USUARIO` `(1,1)` a `(1,N)`<br>- `posee` → `CATEGORIA_CAFE` `(1,1)` a `(1,N)`<br>- `oferta` → `PRODUCTO_CAFE` `(1,1)` a `(1,N)` | `RF-02` |
| 2 | **`USUARIO`** | `numero_documento` | `tipo_documento`, `nombre_completo`, `correo_institucional`, `password_hash`, `rol_sistema`, `{telefonos_contacto}` *(multivaluado)*, `estado_usuario` | - **`orienta_a` (Recursiva):** `Embajador (0,1)` ↔ `(0,N) Cliente`<br>- **`marca_favorito_en` (`N:M`):** `USUARIO (0,N)` ↔ `(1,N) PRODUCTO_CAFE`<br>- `lidera` → `PRODUCTO_CAFE` `(1,1)` a `(0,N)` | `RF-01`, `RF-02`, `RF-03`, `RNF-02` |
| 3 | **`CATEGORIA_CAFE`** | `codigo_categoria` | `nombre_categoria`, `meta_unidades_mes`, `codigo_slug_categoria`, `estado_ambiente` | - `aloja` → `PEDIDO` `(1,1)` a `(0,N)` | `RF-02`, `RF-04`, `RF-08` |
| 4 | **`PRODUCTO_CAFE`** | `codigo_sku_cafe` | `nombre_cafe_especial`, `tipo_tueste_grano`, `jornada`, `fecha_inicio`, `fecha_fin`, `estado_producto` | - **`vincula` (`N:M` con `USUARIO`)** con atributos del vínculo (`fecha_vinculacion`, `nivel_preferencia`)<br>- `programa` → `PEDIDO` `(1,1)` a `(0,N)` | `RF-02`, `RF-03`, `RF-04`, `RF-12` |
| 5 | **`PEDIDO`** | `id_pedido` | `fecha_pedido`, `hora_creacion`, `hora_despacho`, `metodo_envio_ciudad`, `estado_pedido` | - `genera` → `PEDIDO_ITEM` *(Entidad Débil)* `(1,1)` a `(1,N)`<br>- `consolida` → `PUNTOS_HISTORIAL` `(1,1)` a `(0,N)` | `RF-04`, `RF-06`, `RF-11` |
| 6 | **`PEDIDO_ITEM`** *(Entidad Débil)* | `(id_pedido, numero_linea)` | `codigo_item_sku`, `hash_verificacion_precio`, `fecha_hora_emision`, `fecha_hora_expiracion`, `vigente` | - `depende_de` → `PEDIDO` `(1,1)` a `(1,N)` | `RF-05`, `RF-06`, `RF-08`, `RNF-02` |
| 7 | **`PUNTOS_HISTORIAL`** | `id_movimiento` | `fecha_hora_movimiento`, `tipo_movimiento`, `modalidad_registro`, `ip_origen_cliente`, `observacion_movimiento` | - `pertenece_a` `PEDIDO` `(1,1)`<br>- `corresponde_a` `USUARIO` `(1,1)` | `RF-07`, `RF-08`, `RF-09`, `RF-10`, `RF-11`, `RF-12` |
| 8 | **`ALERTA_INVENTARIO`** | `id_alerta` | `fecha_generacion`, `stock_minimo_alerta`, `nivel_riesgo`, `observacion_seguimiento`, `estado_alerta` | - `alerta_sobre` `USUARIO` `(1,1)` a `(0,N)`<br>- `en_ficha` `PRODUCTO_CAFE` `(1,1)` a `(0,N)` | `RF-13` |
| 9 | **`AUDITORIA_SEGURIDAD`** | `id_auditoria` | `fecha_hora_evento`, `tipo_evento`, `ip_origen`, `detalle_evento`, `resultado_operacion` | - `registra_actor` `USUARIO` `(0,1)` a `(0,N)`<br>- `en_sesion` `PEDIDO` `(0,1)` a `(0,N)` | `RF-08`, `RF-09`, `RF-10`, `RNF-02` |
