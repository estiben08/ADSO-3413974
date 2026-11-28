# 03 · Modelo de Dominio Conceptual

**Proyecto:** Plataforma E-Commerce de Café de Especialidad del Huila — CoffeeCol / Tantico Café (`coffeecol`)  
**Autor (GitHub):** `@estiben08`  
**RAP asociado:** 592373 · Representa el negocio en término de clases abstractas generando un modelo de dominio consistente (Criterio C3).

---

## 1. Archivos del Modelo de Dominio

- **Fuente editable Draw.io:** [`03-modelo-dominio.drawio`](./03-modelo-dominio.drawio)
- **Imagen vectorial SVG:** [`03-modelo-dominio.svg`](./03-modelo-dominio.svg)
- **Imagen PNG:** [`03-modelo-dominio.png`](./03-modelo-dominio.png)

![Modelo de Dominio Conceptual](./03-modelo-dominio.svg)

---

## 2. Cumplimiento de Reglas de Modelado Conceptual (`Rubricas_G1.md` §5.1.c y Regla de Arbitraje #5 y #10)

1. **Cantidad de clases conceptuales:** **10 clases conceptuales del negocio** (superando el mínimo de 8): `Persona`, `GestorComercial`, `ClienteRegistrado`, `Administrador`, `ProductoFavorito`, `ProductoCafe`, `DireccionEnvio`, `Pedido`, `ItemPedido`, `MovimientoPuntos` y `AlertaInventario` (11 conceptos en total).
2. **Atributos de negocio (mínimo 2 por clase en al menos 5 clases):** Las **11 clases** poseen entre **3 y 5 atributos propios del negocio** expresados en lenguaje conceptual.
3. **Cero métodos y cero llaves foráneas (Regla #5 y #10):** Ninguna clase del modelo de dominio incluye operaciones/métodos `()` ni atributos técnicos de base de datos como `id_producto_fk` o tipos SQL (`VARCHAR`, `INT`). Las relaciones entre conceptos se expresan exclusivamente mediante **asociaciones rotuladas con multiplicidades**.
4. **Generalización e interfaz conceptual:** `Persona` es la superclase conceptual generalizada de `GestorComercial`, `ClienteRegistrado` y `Administrador` (relación «es un»).
5. **Clase de asociación:** `ProductoFavorito` modela los atributos propios del vínculo conceptual muchos-a-muchos (`0..*` a `1..*`) entre `ClienteRegistrado` y `ProductoCafe` (`fechaInscripcion`, `estadoVinculacion`, `jornadaAsignada`).

---

## 3.Diagrama en Notación Mermaid

```mermaid
classDiagram
  class Persona {
    tipoDocumento
    numeroDocumento
    nombreCompleto
    correoInstitucional
    estadoCuenta
  }
  class GestorComercial {
    areaComercialCargo
    tipoVinculacion
    sedeTostaduria
  }
  class Cliente {
    nivelFidelizacion
    telefonoContacto
    condicionEmbajador
  }
  class Administrador {
    cargoCoordinacion
    dependenciaCentro
    nivelAutorizacion
  }
  class ProductoCafe {
    codigoSkuCafe
    nombreCafeEspecial
    tipoTuesteGrano
    jornada
    fechaCosechaLote
    fechaVencimientoLote
  }
  class ProductoFavorito {
    fechaInscripcion
    nivelPreferencia
    notaPreferencia
  }
  class DireccionEnvio {
    codigoCategoria
    nombreCategoria
    sedeCentro
    capacidadClientes Compradores
    metodoTuesteCategoria
  }
  class Pedido {
    fechaPedido
    horaCreacion
    horaDespacho
    ciudadDestinoEnvio
    estadoPedido
  }
  class ItemPedido {
    cadenaToken
    sello Criptografico
    instanteGeneracion
    instanteExpiracion
    estadoVigencia
  }
  class MovimientoPuntos {
    horaMovimiento
    tipoMovimiento
    modalidadRegistro
    red segura de sedeOrigenCliente
    observacionMovimiento
  }
  class AlertaInventario {
    fechaGeneracion
    unidadesStockRestante
    nivelCriticidadStock
    observacionSeguimiento
    estadoAlerta
  }

  Persona <|-- GestorComercial : Generalización
  Persona <|-- Cliente : Generalización
  Persona <|-- Administrador : Generalización

  GestorComercial "1" --> "1..*" ProductoCafe : lidera / orienta
  Cliente "1..*" -- "0..*" ProductoCafe : cursa en
  (Cliente, ProductoCafe) .. ProductoFavorito : Clase de asociación

  ProductoCafe "1" --> "0..*" Pedido : desarrolla
  GestorComercial "1" --> "0..*" Pedido : apertura y cierra
  DireccionEnvio "1" --> "0..*" Pedido : aloja

  Pedido "1" *-- "1..*" ItemPedido : contiene líneas de detalle
  Pedido "1" *-- "0..*" MovimientoPuntos : consolida
  Cliente "1" --> "0..*" MovimientoPuntos : realiza

  Cliente "1" --> "0..*" AlertaInventario : presenta
  ProductoCafe "1" --> "0..*" AlertaInventario : registra
```

---

## 4. Diccionario Conceptual de Clases del Dominio y Coherencia con Plantillas Extendidas

| # | Clase Conceptual | Concepto del Negocio que Representa | Atributos de Negocio (Sin FK ni tipos técnicos) | Plantillas donde Aparece (`CU`) |
|---|---|---|---|---|
| 1 | **`Persona`** *(Superclase)* | Persona vinculada a la plataforma CoffeeCol / Tantico Café (cliente comprador, gestor comercial o administrador) con identidad verificada. | `tipoDocumento`, `numeroDocumento`, `nombreCompleto`, `correoInstitucional`, `estadoCuenta` | `CU-01`, `CU-03`, `CU-05`, `CU-08`, `CU-09` |
| 2 | **`GestorComercial`** *(Subclase)* | Encargado comercial de Tantico Café responsable de supervisar pedidos, coordinar despachos desde tostaduría y gestionar fidelización. | `areaComercialCargo`, `tipoVinculacion`, `sedeTostaduria` | `CU-03`, `CU-08`, `CU-09` |
| 3 | **`ClienteRegistrado`** *(Subclase)* | Comprador registrado en CoffeeCol que adquiere café de especialidad, guarda favoritos/direcciones y acumula puntos en el Club Tantico. | `nivelFidelizacion`, `telefonoContacto`, `condicionEmbajador` | `CU-05`, `CU-08`, `CU-09` |
| 4 | **`Administrador`** *(Subclase)* | Funcionario o coordinador responsable de administrar usuarios, ambientes, fichas y listas de cafés favoritos. | `cargoCoordinacion`, `dependenciaCentro`, `nivelAutorizacion` | `CU-02`, `CU-09` |
| 5 | **`ProductoCafe`** | Producto de café colombiano de especialidad ofertado en el catálogo (ej. Geisha Huila Washed, Tabi Anaerobic, Aurora Claro). | `codigoSkuCafe`, `nombreCafeEspecial`, `tipoTuesteGrano`, `jornada`, `fechaCosechaLote`, `fechaVencimientoLote` | `CU-03`, `CU-05`, `CU-08`, `CU-09` |
| 6 | **`ProductoFavorito`** *(Clase de asociación)* | Vínculo comercial muchos-a-muchos que registra la selección de un café de especialidad en la lista de favoritos (wishlist) de un cliente. | `fechaInscripcion`, `nivelPreferencia`, `notaPreferencia` | `CU-03`, `CU-05`, `CU-08` |
| 7 | **`DireccionEnvio`** | Categoría comercial de clasificación del café (Tueste Claro, Tueste Medio, Tueste Oscuro, Cápsulas, Origen Especial) y dirección de despacho. | `codigoCategoria`, `nombreCategoria`, `sedeCentro`, `capacidadClientes Compradores`, `metodoTuesteCategoria` | `CU-03`, `CU-05` |
| 8 | **`Pedido`** | Orden de compra confirmada por un cliente registrado en una fecha y hora determinadas con subtotal, costo de envío, total en COP y estado. | `fechaPedido`, `horaCreacion`, `horaDespacho`, `ciudadDestinoEnvio`, `estadoPedido` | `CU-03`, `CU-05`, `CU-08`, `CU-09` |
| 9 | **`ItemPedido`** | Línea individual de detalle dentro de un pedido que registra el café comprado, la cantidad solicitada y el precio unitario real verificado. | `cadenaToken`, `selloCriptografico`, `instanteGeneracion`, `instanteExpiracion`, `estadoVigencia` | `CU-03`, `CU-05`, `CU-08` |
| 10 | **`MovimientoPuntos`** | Asiento individual que certifica la presencia, canje de puntos, bono de puntos o alerta operativa de pedido/stock de un cliente en una sesión. | `horaMovimiento`, `tipoMovimiento`, `modalidadRegistro`, `red segura de sedeOrigenCliente`, `observacionMovimiento` | `CU-05`, `CU-08`, `CU-09` |
| 11 | **`AlertaInventario`** | Aviso preventivo generado cuando un cliente alcanza tres o más unidades críticas de inventario / alertas acumuladas en una ficha. | `fechaGeneracion`, `unidadesStockRestante`, `nivelCriticidadStock`, `observacionSeguimiento`, `estadoAlerta` | `CU-08`, `CU-09` |
