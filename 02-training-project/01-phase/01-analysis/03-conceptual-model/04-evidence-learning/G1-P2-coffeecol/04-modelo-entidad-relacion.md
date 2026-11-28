# 04 · Modelo Entidad-Relación (MER)

**Proyecto:** Plataforma E-Commerce de Café de Especialidad del Huila — CoffeeCol / Tantico Café (`coffeecol`)  
**Autor (GitHub):** `@estiben08`  
**RAP asociado:** 592373 · Elabora el modelo entidad relación de acuerdo con los requisitos del software (Criterio C4).

---

## 1. Declaración Explícita de Notación

- **Notación utilizada:** **Pata de Gallo (*Crow's Foot*) con indicación explícita de cardinalidad mínima y máxima `(mín, máx)` y participación total (obligatoria, `1`) o parcial (opcional, `0`)** en ambos extremos de cada relación.
- **Archivos entregados:**
  - Fuente editable Draw.io: [`04-modelo-entidad-relacion.drawio`](./04-modelo-entidad-relacion.drawio)
  - Imagen vectorial SVG: [`04-modelo-entidad-relacion.svg`](./04-modelo-entidad-relacion.svg)
  - Imagen PNG: [`04-modelo-entidad-relacion.png`](./04-modelo-entidad-relacion.png)

![Modelo Entidad-Relación MER](./04-modelo-entidad-relacion.svg)

---

## 2. Cumplimiento de Todos los Elementos Exigidos por la Rúbrica (`Rubricas_G1.md` §5.1.d)

1. **Al menos 6 entidades con identificadores, cardinalidad y participación:** Se modelan **8 entidades** (`USUARIO`, `PRODUCTO_CAFE`, `MATRICULA_PRODUCTO_CAFE`, `CATEGORIA_CAFE`, `PEDIDO`, `PEDIDO_ITEM`, `PUNTOS_HISTORIAL`, `ALERTA_INVENTARIO`), cada una con su identificador primario (`PK`) y atributos que soportan el 100 % de los requisitos de datos.
2. **Al menos 1 relación `N:M` resuelta con entidad asociativa y atributos propios:** La relación muchos-a-muchos entre `USUARIO` (en rol aprendiz) y `PRODUCTO_CAFE` se resuelve mediante la **entidad asociativa `MATRICULA_PRODUCTO_CAFE`**, que posee llave primaria compuesta `(id_producto, id_cliente)` y **atributos propios del vínculo**: `fecha_vinculacion`, `nivel_preferencia`, `frecuencia_compra` y `observacion_academica`.
3. **Al menos 1 entidad débil:** **`PEDIDO_ITEM`** es una **entidad débil por dependencia de existencia e identificación** respecto de la entidad fuerte `PEDIDO`: ningún pedido en checkout rotativo puede existir sin una sesión de compra y fidelización activa, y se identifica mediante su discriminador `numero_linea_item` combinado con `id_pedido`.
4. **Al menos 1 relación recursiva:** La entidad **`USUARIO`** posee la relación recursiva unaria **`refiere_como_embajador` (`id_cliente_referente`)**, con cardinalidad `(0,1)` a `(0,N)` (participación parcial en ambos extremos): un cliente con condición de embajador de ficha puede acompañar/orientar a cero o muchos clientes compradores de su ficha, y un cliente puede tener asignado cero o un cliente embajador referente.

---

## 3. Diagrama Entidad-Relación en Mermaid (`erDiagram`)

```mermaid
erDiagram
  USUARIO ||--o{ USUARIO : "refiere_como_embajador (0,1 a 0,N recursiva)"
  USUARIO ||--o{ PRODUCTO_CAFE : "lidera_como_instructor (1,1 a 0,N)"
  USUARIO ||--o{ MATRICULA_PRODUCTO_CAFE : "se_inscribe (1,1 a 0,N)"
  PRODUCTO_CAFE ||--|{ MATRICULA_PRODUCTO_CAFE : "vincula_clientes compradores (1,1 a 1,N)"
  CATEGORIA_CAFE ||--o{ PEDIDO : "aloja (1,1 a 0,N)"
  PRODUCTO_CAFE ||--o{ PEDIDO : "programa (1,1 a 0,N)"
  USUARIO ||--o{ PEDIDO : "apertura (1,1 a 0,N)"
  PEDIDO ||--|{ PEDIDO_ITEM : "genera_entidad_debil (1,1 a 1,N)"
  PEDIDO ||--o{ PUNTOS_HISTORIAL : "recibe (1,1 a 0,N)"
  USUARIO ||--o{ PUNTOS_HISTORIAL : "marca (1,1 a 0,N)"
  PRODUCTO_CAFE ||--o{ ALERTA_INVENTARIO : "reporta (1,1 a 0,N)"
  USUARIO ||--o{ ALERTA_INVENTARIO : "acumula (1,1 a 0,N)"

  USUARIO {
    int id_usuario PK
    varchar tipo_documento
    varchar numero_documento UK
    varchar nombre_completo
    varchar correo_institucional UK
    varchar password_hash
    varchar rol_sistema
    int id_cliente_referente FK "Recursiva opcional (0,1)"
    varchar estado_usuario
  }

  PRODUCTO_CAFE {
    int id_producto PK
    varchar codigo_sku_cafe UK
    varchar nombre_cafe_especial
    varchar jornada
    date fecha_inicio
    date fecha_fin
    int id_gestor_lider FK
    varchar estado_ficha
  }

  MATRICULA_PRODUCTO_CAFE {
    int id_producto PK,FK "Entidad asociativa N:M"
    int id_cliente PK,FK "Entidad asociativa N:M"
    date fecha_vinculacion "Atributo propio"
    varchar nivel_preferencia "Atributo propio"
    varchar frecuencia_compra "Atributo propio"
  }

  CATEGORIA_CAFE {
    int id_categoria PK
    varchar codigo_categoria UK
    varchar nombre_categoria
    varchar sede_centro
    int meta_unidades_mes
    varchar codigo_slug_categoria
  }

  PEDIDO {
    int id_pedido PK
    int id_producto FK
    int id_gestor FK
    int id_categoria FK
    date fecha_pedido
    time hora_creacion
    time hora_despacho
    varchar metodo_envio_ciudad
    varchar estado_pedido
  }

  PEDIDO_ITEM {
    int id_pedido PK,FK "Entidad débil dependiente de SESION"
    int numero_linea_item PK "Discriminador débil"
    varchar codigo_item_sku
    varchar hash_verificacion_precio
    datetime fecha_hora_emision
    datetime fecha_hora_expiracion
    boolean vigente
  }

  PUNTOS_HISTORIAL {
    int id_movimiento PK
    int id_pedido FK
    int id_cliente FK
    datetime fecha_hora_movimiento
    varchar tipo_movimiento
    varchar modalidad_registro
    varchar ip_origen_cliente
    varchar observacion_movimiento
  }

  ALERTA_INVENTARIO {
    int id_alerta PK
    int id_producto FK
    int id_cliente FK
    date fecha_generacion
    int stock_minimo_alerta
    varchar nivel_riesgo
    varchar observacion_seguimiento
    varchar estado_alerta
  }
```

---

## 4. Especificación de Relaciones, Cardinalidades y Participación

| # | Entidad A | Relación (Verbo) | Entidad B | Cardinalidad Máxima | Cardinalidad `(mín, máx)` en A → B | Participación en A y B |
|---|---|---|---|---|---|---|
| 1 | `USUARIO` (Cliente) | `se_matricula_en` → resuelta por **`MATRICULA_PRODUCTO_CAFE`** | `PRODUCTO_CAFE` | **`N:M` resuelta en dos `1:N`** | `USUARIO (1,1)` — `(0,N) MATRICULA_PRODUCTO_CAFE (1,N)` — `(1,1) PRODUCTO_CAFE` | Total en `MATRICULA_PRODUCTO_CAFE`; toda ficha activa tiene al menos 1 lista de favoritos `(1,N)`. |
| 2 | `PEDIDO` (Fuerte) | `genera` (Relación identificadora) | **`PEDIDO_ITEM` (Entidad Débil)** | **`1:N` identificadora** | `PEDIDO (1,1)` — `(1,N) PEDIDO_ITEM` | **Participación Total** en ambos lados: todo ítem de pedido y token JWT depende de una sesión `(1,1)` y toda sesión abierta genera al menos un ítem de pedido y token JWT `(1,N)`. |
| 3 | `USUARIO` (Embajador) | **`refiere_como_embajador` (Recursiva)** | `USUARIO` (Cliente) | **`1:N` unaria recursiva** | `Embajador (0,1)` — `(0,N) Cliente orientado` | **Participación Parcial** en ambos roles: no todo usuario es embajador y un cliente puede tener 0 o 1 embajador. |
| 4 | `PRODUCTO_CAFE` | `programa` | `PEDIDO` | `1:N` | `PRODUCTO_CAFE (1,1)` — `(0,N) PEDIDO` | Total en `PEDIDO` (toda sesión pertenece a una ficha); parcial en `PRODUCTO_CAFE` (una ficha recién creada puede tener 0 sesiones). |
| 5 | `CATEGORIA_CAFE` | `aloja` | `PEDIDO` | `1:N` | `CATEGORIA_CAFE (1,1)` — `(0,N) PEDIDO` | Total en `PEDIDO`; parcial en `CATEGORIA_CAFE`. |
| 6 | `PEDIDO` | `registra` | `PUNTOS_HISTORIAL` | `1:N` | `PEDIDO (1,1)` — `(0,N) PUNTOS_HISTORIAL` | Total en `PUNTOS_HISTORIAL`; restricción de unicidad `(id_pedido, id_cliente)` para impedir doble compra y fidelización (`RF-09`). |
| 7 | `USUARIO` (Cliente) | `acumula` | `ALERTA_INVENTARIO` | `1:N` | `USUARIO (1,1)` — `(0,N) ALERTA_INVENTARIO` | Total en `ALERTA_INVENTARIO`; parcial en `USUARIO` (solo quienes acumulan ≥ 3 fallas tienen alerta). |
