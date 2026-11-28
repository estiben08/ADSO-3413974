# B3 · Evidencia de Normalización Paso a Paso (0FN → 1FN → 2FN → 3FN)

**Proyecto:** Plataforma E-Commerce de Café de Especialidad del Huila — CoffeeCol / Tantico Café (`coffeecol`)  
**Autor (GitHub):** `@estiben08` · **Ficha:** 3413974  
**RAP asociado:** 593101 (02) · Normaliza el modelo lógico de acuerdo con el tipo de base de datos (Criterio 3).

---

## 1. Alcance de la Evidencia

Cumpliendo el nivel 100 de la rúbrica (`Rubricas_G2.md` §3.2 Criterio 3) y el formato de la sección 8 de `Plantillas_G2.md`, se normalizan paso a paso (`0FN → 1FN → 2FN → 3FN`) **dos estructuras desnormalizadas reales tomadas de las órdenes manuales e insumos iniciales del proyecto**:
- **Caso de Normalización 1 (con Llave Compuesta y Dependencia Funcional Parcial en 2FN + Transitiva en 3FN):** `sabana_pedido_0fn` con llave primaria compuesta `(id_pedido, id_cliente)`.
- **Caso de Normalización 2 (con Llave Simple y Dependencias Funcionales Transitivas encadenadas en 3FN):** `producto_categoria_sede_0fn` con llave primaria `id_producto`.

---

## 2. Caso de Normalización 1 · Tabla con Llave Compuesta (`sabana_pedido_0fn`)

### 2.1 Estado de partida en 0FN (Forma No Normalizada)
En el levantamiento inicial de las sábanas de pedidos y ventas (`CoffeeCol_Normativa.docx` y `SRS_CoffeeCol_TanticoCafe.docx` y `coffeecol.sql`), un registro consolidado por sesión y cliente registrado almacenaba en una sola fila:

```text
sabana_pedido_0fn (
  id_pedido,                 -- Parte 1 de la llave compuesta
  id_cliente,               -- Parte 2 de la llave compuesta
  numero_documento_cliente,
  nombre_cliente,
  correo_cliente,
  telefonos_cliente,        -- ¡VIOLACIÓN 1FN! Varios teléfonos en una celda: "3105550101, 3158880202"
  id_producto,
  codigo_sku_cafe,
  nombre_cafe_especial,
  presentacion_gramos,
  fecha_pedido,
  hora_creacion_pedido,
  metodo_envio_ciudad,
  fecha_hora_movimiento,
  tipo_movimiento,
  modalidad_registro,
  ip_origen_cliente
)
Llave primaria candidata compuesta: PK = (id_pedido, id_cliente)
```

Muestra de datos en `0FN` que evidencia anomalías de repetición y grupos multivaluados:

| `id_pedido` | `id_cliente` | `nombre_cliente` | `telefonos_cliente` *(No atómico)* | `id_producto` | `codigo_sku_cafe` | `nombre_cafe_especial` | `fecha_pedido` | `tipo_movimiento` |
|---|---|---|---|---|---|---|---|---|
| 101 | 501 | Cliente Uno | `3105550101, 3158880202` | 10 | `3413974` | `ADSO` | `2026-11-27` | `ACUMULADO` |
| 101 | 502 | Cliente Dos | `3204440303` | 10 | `3413974` | `ADSO` | `2026-11-27` | `ACUMULADO` |

---

### 2.2 Dependencias Funcionales (`DF`) Identificadas en el Caso 1

1. **`DF-1 (Dependencia total sobre la llave compuesta)`:**
   `(id_pedido, id_cliente) → fecha_hora_movimiento, tipo_movimiento, modalidad_registro, ip_origen_cliente`
2. **`DF-2 (Dependencia parcial respecto a id_cliente — Viola 2FN)`:**
   `id_cliente → numero_documento_cliente, nombre_cliente, correo_cliente`
3. **`DF-3 (Dependencia parcial respecto a id_pedido — Viola 2FN)`:**
   `id_pedido → fecha_pedido, hora_creacion_pedido, metodo_envio_ciudad, id_producto, codigo_sku_cafe, nombre_cafe_especial, presentacion_gramos`
4. **`DF-4 (Dependencia transitiva dentro de los datos de la sesión — Viola 3FN)`:**
   `id_pedido → id_producto` y `id_producto → codigo_sku_cafe, nombre_cafe_especial, presentacion_gramos` (donde `id_producto` no es superllave de `pedido`).

---

### 2.3 Tabla Resumen Paso a Paso (`0FN → 1FN → 2FN → 3FN`) del Caso 1

| Paso | Violación Detectada | Dependencias Funcionales (`DF`) Escritas | Resultado de la Transformación (Esquema Antes y Después) |
|---|---|---|---|
| **Paso a 1FN** *(Atomicidad)* | La columna `telefonos_cliente` no es atómica: almacena múltiples números separados por comas en una sola celda. | Relación multivaluada: `id_cliente ->> numero_telefono` | **Se extrae el atributo multivaluado a una tabla independiente:**<br>1. `telefono_usuario(id_telefono PK, id_usuario FK, numero_telefono, tipo_telefono, es_principal)`<br>2. `sabana_pedido_1fn(id_pedido PK, id_cliente PK, numero_documento_cliente, nombre_cliente, correo_cliente, id_producto, codigo_sku_cafe, nombre_cafe_especial, presentacion_gramos, fecha_pedido, hora_creacion_pedido, metodo_envio_ciudad, fecha_hora_movimiento, tipo_movimiento, modalidad_registro, ip_origen_cliente)` |
| **Paso a 2FN** *(Eliminación de dependencias parciales sobre la llave compuesta)* | En `sabana_pedido_1fn`, la llave primaria es compuesta `(id_pedido, id_cliente)`, pero los atributos del cliente dependen **solo de `id_cliente`** (`DF-2`) y los atributos de la sesión y ficha dependen **solo de `id_pedido`** (`DF-3`). | - **Parcial 1:** `id_cliente → numero_documento_cliente, nombre_cliente, correo_cliente`<br>- **Parcial 2:** `id_pedido → fecha_pedido, hora_creacion_pedido, metodo_envio_ciudad, id_producto, codigo_sku_cafe, nombre_cafe_especial, presentacion_gramos`<br>- **Total:** `(id_pedido, id_cliente) → fecha_hora_movimiento, tipo_movimiento, modalidad_registro, ip_origen_cliente` | **Se descompone en 3 tablas donde todo atributo no clave depende por completo de su llave:**<br>1. `usuario(id_usuario PK, numero_documento, nombre_completo, correo_institucional, ...)`<br>2. `pedido_producto_2fn(id_pedido PK, fecha_pedido, hora_creacion, metodo_envio_ciudad, id_producto, codigo_sku_cafe, nombre_cafe_especial, presentacion_gramos)`<br>3. `puntos_historial(id_movimiento PK, id_pedido FK, id_cliente FK, fecha_hora_movimiento, tipo_movimiento, modalidad_registro, ip_origen_cliente)` con `UNIQUE (id_pedido, id_cliente)` |
| **Paso a 3FN** *(Eliminación de dependencias transitivas)* | En `pedido_producto_2fn`, los atributos `codigo_sku_cafe`, `nombre_cafe_especial` y `presentacion_gramos` dependen de `id_producto`, el cual depende de `id_pedido` (`id_pedido → id_producto → codigo_sku_cafe, nombre_cafe_especial, presentacion_gramos`). | **Transitiva:** `id_pedido → id_producto` y `id_producto → codigo_sku_cafe, nombre_cafe_especial, presentacion_gramos` | **Se separa la entidad determinante no clave en su propia tabla en 3FN:**<br>1. `producto_cafe(id_producto PK, codigo_sku_cafe UK, nombre_cafe_especial, jornada, ...)`<br>2. `pedido(id_pedido PK, id_producto FK, id_gestor FK, id_categoria FK, fecha_pedido, hora_creacion, hora_despacho, metodo_envio_ciudad, estado_pedido)` |

---

## 3. Caso de Normalización 2 · Tabla con Dependencias Transitivas Encadenadas (`producto_categoria_sede_0fn`)

### 3.1 Estado de partida en 0FN (Forma No Normalizada)
En el catálogo administrativo inicial (`SRS_CoffeeCol_TanticoCafe.docx` y `coffeecol.sql` §34), los datos de la ficha, su categoría de café de especialidad asignado y el centro regional se concentraban en una sola estructura:

```text
producto_categoria_sede_0fn (
  id_producto,                  -- Llave primaria simple
  codigo_sku_cafe,
  nombre_cafe_especial,
  tipo_tueste_grano,
  etiquetas_competencias,    -- ¡VIOLACIÓN 1FN! Lista repetida: "220501093, 220501095, 220501094"
  id_categoria_principal,
  codigo_categoria,
  nombre_categoria,
  meta_unidades_categoria,
  codigo_slug_categoria,
  id_sede,
  codigo_sede,
  nombre_sede,
  regional_centro,
  ciudad_sede_centro
)
Llave primaria: PK = id_producto
```

---

### 3.2 Dependencias Funcionales (`DF`) Identificadas en el Caso 2

1. **`DF-A (Dependencia directa de la ficha)`:**
   `id_producto → codigo_sku_cafe, nombre_cafe_especial, tipo_tueste_grano, id_categoria_principal`
2. **`DF-B (Primera dependencia transitiva: Ficha → Ambiente — Viola 3FN)`:**
   `id_categoria_principal → codigo_categoria, nombre_categoria, meta_unidades_categoria, codigo_slug_categoria, id_sede`
3. **`DF-C (Segunda dependencia transitiva: Ambiente/Ficha → Centro — Viola 3FN)`:**
   `id_sede → codigo_sede, nombre_sede, regional_centro, ciudad_sede_centro`

---

### 3.3 Tabla Resumen Paso a Paso (`0FN → 1FN → 2FN → 3FN`) del Caso 2

| Paso | Violación Detectada | Dependencias Funcionales (`DF`) Escritas | Resultado de la Transformación (Esquema Antes y Después) |
|---|---|---|---|
| **Paso a 1FN** *(Atomicidad)* | La columna `etiquetas_competencias` contiene una lista de valores separados por coma en una misma celda, impidiendo integridad atómica. | Atributo no atómico eliminado del catálogo maestro de ficha; cada columna conserva un único valor escalar por fila. | `ficha_ambiente_centro_1fn(id_producto PK, codigo_sku_cafe, nombre_cafe_especial, tipo_tueste_grano, id_categoria_principal, codigo_categoria, nombre_categoria, meta_unidades_categoria, codigo_slug_categoria, id_sede, codigo_sede, nombre_sede, regional_centro, ciudad_sede_centro)` |
| **Paso a 2FN** *(Verificación de llave simple)* | La tabla `ficha_ambiente_centro_1fn` tiene **llave primaria simple (`id_producto`)** (de una sola columna). Por definición de la teoría relacional, toda tabla en 1FN cuya llave primaria es simple carece de dependencias parciales y **ya se encuentra en 2FN**. | `id_producto → {todos los atributos no clave de la tabla}` | El esquema en 2FN coincide con `ficha_ambiente_centro_1fn`, quedando listo para el análisis de dependencias transitivas hacia 3FN. |
| **Paso a 3FN** *(Eliminación de dependencias transitivas)* | Existen dos cadenas de dependencia transitiva:<br>1. `id_producto → id_categoria_principal → codigo_categoria, nombre_categoria, meta_unidades_categoria, codigo_slug_categoria, id_sede` (`DF-B`).<br>2. `id_categoria_principal → id_sede → codigo_sede, nombre_sede, regional_centro, ciudad_sede_centro` (`DF-C`).<br>Esto generaba anomalías de actualización (cambiar la red segura de sede de un ambiente obligaba a actualizar todas las fichas) y de eliminación. | - `id_producto → codigo_sku_cafe, nombre_cafe_especial, tipo_tueste_grano, id_sede, id_gestor_lider`<br>- `id_categoria → codigo_categoria, nombre_categoria, meta_unidades_mes, codigo_slug_categoria, id_sede`<br>- `id_sede → codigo_sede, nombre_sede, regional, ciudad_sede` | **Se descompone en 3 tablas independientes en Tercera Forma Normal (3FN):**<br>1. `sede_tostaduria(id_sede PK, codigo_sede UK, nombre_sede, regional, ciudad_sede, estado_sede)`<br>2. `categoria_cafe(id_categoria PK, id_sede FK, codigo_categoria UK, nombre_categoria, meta_unidades_mes, codigo_slug_categoria, estado_ambiente)`<br>3. `producto_cafe(id_producto PK, id_sede FK, id_gestor_lider FK, codigo_sku_cafe UK, nombre_cafe_especial, tipo_tueste_grano, jornada, fecha_inicio, fecha_fin, estado_producto)` |

---

## 4. Declaración sobre el Modelo Final (100 % en 3FN)

El modelo lógico final de **11 tablas** ([`B2-modelo-logico-relacional.md`](./B2-modelo-logico-relacional.md)) queda libre de grupos repetitivos (cumple **1FN**), libre de dependencias funcionales parciales sobre llaves compuestas (cumple **2FN**) y libre de dependencias funcionales transitivas entre atributos no clave (cumple **3FN**). No se introduce ninguna desnormalización oculta; el atributo `stock_minimo_alerta` en `alerta_inventario` registra la fotografía histórica (*snapshot* de auditoría) del conteo exacto en la fecha en que se disparó la alerta (`RF-13`).
