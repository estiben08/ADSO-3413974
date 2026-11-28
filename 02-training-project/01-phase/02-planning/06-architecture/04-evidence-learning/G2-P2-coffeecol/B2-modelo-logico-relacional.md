# B2 · Modelo Lógico Relacional y Cuadro de Reglas de Transformación

**Proyecto:** Plataforma E-Commerce de Café de Especialidad del Huila — CoffeeCol / Tantico Café (`coffeecol`)  
**Autor (GitHub):** `@estiben08` · **Ficha:** 3413974  
**RAP asociado:** 593101 (02) · Genera el modelo lógico de acuerdo con la técnica seleccionada (Criterio 2).

---

## 1. Archivos del Modelo Lógico Relacional

- **Fuente editable Draw.io:** [`B2-modelo-logico.drawio`](./B2-modelo-logico.drawio)
- **Imagen vectorial SVG:** [`B2-modelo-logico.svg`](./B2-modelo-logico.svg)
- **Imagen PNG:** [`B2-modelo-logico.png`](./B2-modelo-logico.png)

![Modelo Lógico Relacional B2](./B2-modelo-logico.svg)

---

## 2. Cuadro de Reglas de Transformación Aplicadas (Conceptual → Lógico Relacional)

Siguiendo el formato de la sección 7 de `Plantillas_G2.md`, se documentan todas las reglas de transformación aplicadas para pasar de las 9 entidades conceptuales (`B1`) a las **11 tablas relacionales en 3FN**:

| # | Regla de Transformación Relacional | Caso en el Dominio `coffeecol` | Resultado Exacto en el Modelo Lógico Relacional |
|---|---|---|---|
| **1** | **Relación `N:M` se resuelve con tabla intermedia (asociativa)** | Un cliente registrado (`usuario`) puede cursar una o varias fichas a lo largo de su formación y una `producto_cafe` tiene múltiples clientes compradores registrados en el Club Tantico. | Se crea la tabla intermedia **`usuario_favorito`** con **llave primaria compuesta `PRIMARY KEY (id_producto, id_cliente)`**, llaves foráneas `id_producto -> producto_cafe(id_producto)` e `id_cliente -> usuario(id_usuario)`, y atributos propios (`fecha_vinculacion`, `nivel_preferencia`, `nota_preferencia`). |
| **2** | **Relación `1:N`: la llave foránea (`FK`) se ubica en el lado «muchos» (`N`)** | - Un centro tiene muchos usuarios, ambientes y fichas.<br>- Un gestor comercial lidera muchas fichas y abre muchas sesiones.<br>- Una ficha y un ambiente alojan muchas sesiones.<br>- Una sesión consolida muchos registros de compra y fidelización. | - `usuario.id_sede FK`, `categoria_cafe.id_sede FK`, `producto_cafe.id_sede FK`.<br>- `producto_cafe.id_gestor_lider FK`.<br>- `pedido.id_producto FK`, `id_gestor FK`, `id_categoria FK`.<br>- `puntos_historial.id_pedido FK`, `id_cliente FK` (con `UNIQUE (id_pedido, id_cliente)`). |
| **3** | **Entidad débil (`1:N` identificadora) pasa a tabla con `FK` hacia la entidad fuerte y clave única compuesta** | `PEDIDO_ITEM` depende en existencia e identificación de `PEDIDO` (en tiempo real se emite una nueva secuencia). | Tabla **`pedido_item`** con `id_pedido_item PK`, `id_pedido FK NOT NULL ON DELETE CASCADE` hacia `pedido(id_pedido)` y restricción de clave candidata compuesta **`UNIQUE (id_pedido, numero_linea)`**. |
| **4** | **Atributo multivaluado se transforma en una tabla aparte (`1:N`)** | Un `usuario` (gestor comercial o cliente registrado) puede registrar uno o varios números telefónicos de contacto (`{telefonos_contacto}`). | El atributo sale de la tabla `usuario` (cumpliendo 1FN) y se crea la tabla **`telefono_usuario(id_telefono PK, id_usuario FK, numero_telefono, tipo_telefono, es_principal)`** con `UNIQUE (id_usuario, numero_telefono)`. |
| **5** | **Relación recursiva unaria (`1:N`) se transforma en auto-referencia (`FK` hacia la misma tabla)** | Un cliente registrado con condición de embajador orienta a otros clientes compradores de la ficha (`refiere_como_embajador`, cardinalidad `0..1` a `0..N`). | Columna **`usuario.id_cliente_referente INTEGER NULL`** como llave foránea recursiva `FOREIGN KEY (id_cliente_referente) REFERENCES usuario(id_usuario) ON DELETE SET NULL`. |
| **6** | **Generalización / Herencia (`Usuario` → `Administrador`, `GestorComercial`, `ClienteRegistrado`)** | Los tres roles comparten el 90 % de los atributos de identidad y autenticación (`numero_documento`, `nombre_completo`, `correo_institucional`, `password_hash`) y una misma persona puede actuar en sesiones del sistema. | **Tabla única por jerarquía (`Single Table Inheritance`) en `usuario`** con columna discriminadora `rol_sistema CHECK (rol_sistema IN ('ADMIN', 'GESTOR', 'CLIENTE'))` y atributos específicos (`area_comercial`, `es_embajador`), justificada para evitar `JOIN`s innecesarios en cada login (`RF-01`, `RNF-01`) y garantizar unicidad global de `numero_documento` y `correo_institucional`. |

---

## 3. Esquema Relacional de las 11 Tablas del Modelo Lógico (con PK, FK y UK)

1. **`sede_tostaduria`** (`id_sede` **PK**, `codigo_sede` **UK**, `nombre_sede`, `regional`, `ciudad_sede`, `estado_sede`)
2. **`usuario`** (`id_usuario` **PK**, `id_sede` **FK**, `tipo_documento`, `numero_documento` **UK**, `nombre_completo`, `correo_institucional` **UK**, `password_hash`, `rol_sistema`, `area_comercial`, `es_embajador`, `id_cliente_referente` **FK recursiva**, `estado_usuario`)
3. **`telefono_usuario`** (`id_telefono` **PK**, `id_usuario` **FK**, `numero_telefono`, `tipo_telefono`, `es_principal` · **UK** `(id_usuario, numero_telefono)`)
4. **`categoria_cafe`** (`id_categoria` **PK**, `id_sede` **FK**, `codigo_categoria` **UK**, `nombre_categoria`, `meta_unidades_mes`, `codigo_slug_categoria`, `estado_ambiente`)
5. **`producto_cafe`** (`id_producto` **PK**, `id_sede` **FK**, `id_gestor_lider` **FK**, `codigo_sku_cafe` **UK**, `nombre_cafe_especial`, `tipo_tueste_grano`, `jornada`, `fecha_inicio`, `fecha_fin`, `estado_producto`)
6. **`usuario_favorito`** (`id_producto` **PK, FK**, `id_cliente` **PK, FK**, `fecha_vinculacion`, `nivel_preferencia`, `nota_preferencia`)
7. **`pedido`** (`id_pedido` **PK**, `id_producto` **FK**, `id_gestor` **FK**, `id_categoria` **FK**, `fecha_pedido`, `hora_creacion`, `hora_despacho`, `metodo_envio_ciudad`, `estado_pedido`)
8. **`pedido_item`** (`id_pedido_item` **PK**, `id_pedido` **FK**, `numero_linea`, `codigo_item_sku` **UK**, `hash_verificacion_precio`, `fecha_hora_emision`, `fecha_hora_expiracion`, `vigente` · **UK** `(id_pedido, numero_linea)`)
9. **`puntos_historial`** (`id_movimiento` **PK**, `id_pedido` **FK**, `id_cliente` **FK**, `fecha_hora_movimiento`, `tipo_movimiento`, `modalidad_registro`, `ip_origen_cliente`, `observacion_movimiento` · **UK** `(id_pedido, id_cliente)`)
10. **`alerta_inventario`** (`id_alerta` **PK**, `id_producto` **FK**, `id_cliente` **FK**, `fecha_generacion`, `stock_minimo_alerta`, `nivel_riesgo`, `observacion_seguimiento`, `estado_alerta`)
11. **`auditoria_seguridad`** (`id_auditoria` **PK**, `id_usuario` **FK**, `id_pedido` **FK**, `fecha_hora_evento`, `tipo_evento`, `ip_origen`, `detalle_evento`, `resultado_operacion`)
