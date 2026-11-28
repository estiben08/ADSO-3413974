# 01 · Diagramas de Actividades UML de Casos de Uso Críticos

**Proyecto:** Plataforma E-Commerce de Café de Especialidad del Huila — CoffeeCol / Tantico Café (`coffeecol`)  
**Autor (GitHub):** `@estiben08`  
**RAP asociado:** 592373 · Realiza diagramas de actividades exponiendo detalles de los casos de uso (Criterio C1).

---

## 1. Archivos Entregados

Se entregan **3 diagramas de actividades UML** (superando el mínimo exigible de 2) correspondientes a los casos de uso críticos del negocio (`CU-03`, `CU-05` y `CU-08`), cada uno con nodo de inicio, nodo de fin, calles (*swimlanes*) por actor/sistema, decisiones con guardas entre corchetes (`[...]`) que cubren todas las salidas, barra de bifurcación y unión (*fork / join*) para acciones concurrentes, y correspondencia 1 a 1 con las ramas de las plantillas extendidas (`02-plantillas-casos-uso-extendidos.md`):

1. **Diagrama de Actividades 1 (`CU-03 Gestionar carrito y preliquidar pedido` + `CU-04`):**
   - Fuente editable Draw.io: [`01-actividad-cu03-carrito-envio.drawio`](./01-actividad-cu03-carrito-envio.drawio)
   - Imagen SVG: [`01-actividad-cu03-carrito-envio.svg`](./01-actividad-cu03-carrito-envio.svg)
   - Imagen PNG: [`01-actividad-cu03-carrito-envio.png`](./01-actividad-cu03-carrito-envio.png)
2. **Diagrama de Actividades 2 (`CU-05 Confirmar pedido en checkout` + `CU-06`):**
   - Fuente editable Draw.io: [`01-actividad-cu05-checkout-pedido.drawio`](./01-actividad-cu05-checkout-pedido.drawio)
   - Imagen SVG: [`01-actividad-cu05-checkout-pedido.svg`](./01-actividad-cu05-checkout-pedido.svg)
   - Imagen PNG: [`01-actividad-cu05-checkout-pedido.png`](./01-actividad-cu05-checkout-pedido.png)
3. **Diagrama de Actividades 3 (`CU-08 Gestionar ciclo de pedidos y fidelización` + `CU-07` y `CU-10`):**
   - Imagen SVG: [`01-actividad-cu08-gestion-pedidos.svg`](./01-actividad-cu08-gestion-pedidos.svg)
   - Imagen PNG: [`01-actividad-cu08-gestion-pedidos.png`](./01-actividad-cu08-gestion-pedidos.png)

---

## 2. Diagrama de Actividades 1: `CU-03 Gestionar carrito y preliquidar pedido` (incluye `CU-04`)

![Diagrama de Actividades CU-03](./01-actividad-cu03-carrito-envio.svg)

```mermaid
flowchart TD
  subgraph Calle_GestorComercial["Calle: Cliente / Gestor Comercial CoffeeCol"]
    INI((● Inicio)) --> A1["1. Solicitar apertura de sesión de compra y fidelización"]
    A1 --> A2["2. Seleccionar ficha asignada y categoría de café de especialidad"]
    A6["6. Proyectar carrito persistente y checkout validado con JWT en pantalla de la plataforma CoffeeCol"] --> FIN((◉ Fin))
    ALT_REABRIR["3a.1 Confirmar reapertura o visualización de sesión existente"] --> A6
    EXC_RED["4b.1 Recibir aviso de red no institucional y corregir conexión"] --> FIN_EXC((◉ Fin sin apertura))
  end

  subgraph Calle_Sistema["Calle: Plataforma E-Commerce CoffeeCol / Tantico Café"]
    A2 --> D1{"¿Existe sesión previa de la ficha hoy?"}
    D1 -- "[no existe sesión hoy]" --> D2{"¿Red de la plataforma CoffeeCol identificable y válida?"}
    D1 -- "[sesión activa hoy -> Flujo Alterno 3a]" --> ALT_REABRIR
    D1 -- "[sesión ya cerrada hoy -> Excepción 3b]" --> EXC_CERRADA["3b.1 Informar que la jornada de la ficha ya fue cerrada hoy"]
    EXC_CERRADA --> FIN_EXC
    D2 -- "[red institucional válida]" --> FORK1["=== Barra de Bifurcación (Fork) ==="]
    D2 -- "[red inválida o sin IP local -> Excepción 4b]" --> EXC_RED
    FORK1 --> A3["4.1 Registrar sesión en estado Activa con red segura de sede de la plataforma CoffeeCol"]
    FORK1 --> A4["4.2 Generar primer pedido en checkout firmado con vigencia de 30 s (CU-04)"]
    A3 --> JOIN1["=== Barra de Unión (Join) ==="]
    A4 --> JOIN1
    JOIN1 --> A5["5. Activar temporizador de rotación cada 30 segundos"]
    A5 --> A6
  end
```

### Coherencia con la Plantilla Extendida `CU-03` y Justificación de Concurrencia:
- **Calles (*Swimlanes*):** `GestorComercial` y `Plataforma E-Commerce CoffeeCol / Tantico Café`.
- **Decisiones y guardas completas:**
  - Decisión 1 (`¿Existe sesión previa de la ficha hoy?`): `[no existe sesión hoy]` (flujo principal), `[sesión activa hoy]` (corresponde al **Flujo Alterno 3a** de la plantilla `CU-03`) y `[sesión ya cerrada hoy]` (corresponde a la **Excepción 3b** de la plantilla `CU-03`).
  - Decisión 2 (`¿Red de la plataforma CoffeeCol identificable y válida?`): `[red institucional válida]` (continúa al paso 4) y `[red inválida o sin IP local]` (corresponde a la **Excepción 4b** de la plantilla `CU-03`).
- **Concurrencia (`Fork / Join`):** Una vez validada la red de la plataforma CoffeeCol, el sistema ejecuta en paralelo (mediante bifurcación y unión) la creación del registro de sesión activa con la red segura de sede de la plataforma CoffeeCol y la generación criptográfica del primer pedido en checkout temporal (`CU-04`), uniendo ambos flujos antes de proyectar el Checkout/JWT en pantalla.

---

## 3. Diagrama de Actividades 2: `CU-05 Confirmar pedido en checkout` (incluye `CU-06`)

![Diagrama de Actividades CU-05](./01-actividad-cu05-checkout-pedido.svg)

```mermaid
flowchart TD
  subgraph Calle_Cliente["Calle: Cliente Registrado CoffeeCol"]
    INI2((● Inicio)) --> B1["1. Escanear pedido en checkout proyectado en la tienda virtual CoffeeCol"]
    B1 --> B2["2. Enviar solicitud de registro de compra y fidelización con su identidad"]
    ALT_RENOVAR["4a.1 Escanear nuevo pedido en checkout recién rotado en pantalla"] --> B2
    B8["7. Visualizar comprobante de compra y fidelización registrada"] --> FIN2((◉ Fin Exitoso))
    B_RECHAZO["Visualizar motivo de rechazo en pantalla móvil"] --> FIN2_ERR((◉ Fin Rechazado))
  end

  subgraph Calle_Sistema2["Calle: Plataforma E-Commerce CoffeeCol / Tantico Café (Validación CU-06)"]
    B2 --> B3["3. Verificar estado de la sesión y firma del pedido en checkout"]
    B3 --> D2_1{"¿Sesión activa y pedido en checkout vigente?"}
    D2_1 -- "[código rotó hace < 5 s -> Flujo Alterno 4a]" --> ALT_AVISO["4a. Solicitar reescaneo del nuevo código en pantalla"]
    ALT_AVISO --> ALT_RENOVAR
    D2_1 -- "[sesión cerrada o firma alterada -> Excepción 4b]" --> EXC2_1["4b. Rechazar por código inválido o sesión cerrada y auditar"]
    EXC2_1 --> B_RECHAZO
    D2_1 -- "[sesión activa y firma válida]" --> D2_2{"¿Misma tabla oficial de precios del catálogo en servidor?"}
    D2_2 -- "[red segura de sede diferente -> Excepción 5b]" --> EXC2_2["5b. Rechazar por ubicación fuera de la red de la plataforma CoffeeCol y auditar"]
    EXC2_2 --> B_RECHAZO
    D2_2 -- "[red segura de sede de la plataforma CoffeeCol coincide]" --> D2_3{"¿Tiene compra y fidelización previa en la sesión?"}
    D2_3 -- "[ya tenía compra y fidelización -> Flujo Alterno 6a]" --> ALT_DUP["6a. Informar que su compra y fidelización ya estaba confirmada sin duplicar"]
    ALT_DUP --> B8
    D2_3 -- "[sin registro previo]" --> FORK2["=== Barra de Bifurcación (Fork) ==="]
    FORK2 --> B5["6.1 Asentar compra y fidelización como Presente con hora exacta"]
    FORK2 --> B6["6.2 Actualizar contador en vivo del panel del gestor comercial"]
    B5 --> JOIN2["=== Barra de Unión (Join) ==="]
    B6 --> JOIN2
    JOIN2 --> B8
  end
```

### Coherencia con la Plantilla Extendida `CU-05` y Justificación de Concurrencia:
- **Calles (*Swimlanes*):** `ClienteRegistrado` y `Plataforma E-Commerce CoffeeCol / Tantico Café`.
- **Decisiones y guardas completas:**
  - Decisión 1 (`¿Sesión activa y pedido en checkout vigente?`): `[sesión activa y firma válida]`, `[código rotó hace < 5 s]` (**Flujo Alterno 4a**: el aprendiz reescanea el código recién actualizado y logra el objetivo) y `[sesión cerrada o firma alterada]` (**Excepción 4b**).
  - Decisión 2 (`¿Misma tabla oficial de precios del catálogo en servidor?`): `[red segura de sede de la plataforma CoffeeCol coincide]` y `[red segura de sede diferente]` (**Excepción 5b**).
  - Decisión 3 (`¿Tiene compra y fidelización previa en la sesión?`): `[sin registro previo]` y `[ya tenía compra y fidelización]` (**Flujo Alterno 6a**: el sistema le muestra su comprobante existente de forma idempotente sin crear duplicado).
- **Concurrencia (`Fork / Join`):** Al aprobar las tres validaciones, el sistema bifurca la confirmación para asentar la presencia del cliente con marca de tiempo y actualizar concurrentemente el tablero en vivo del gestor comercial.

---

## 4. Diagrama de Actividades 3: `CU-08 Gestionar ciclo de pedidos y fidelización` (con `CU-07` y `CU-10`)

![Diagrama de Actividades CU-08](./01-actividad-cu08-gestion-pedidos.svg)

```mermaid
flowchart TD
  subgraph Calle_Inst3["Calle: Cliente / Gestor Comercial CoffeeCol"]
    INI3((● Inicio)) --> C1["1. Consultar panel de monitoreo de la sesión activa"]
    C2["3. Revisar clientes compradores presentes, pendientes y rechazos"] --> D3_1{"¿Cliente en línea sin celular?"}
    D3_1 -- "[sí: canje de puntos en línea -> Flujo Alterno 3a / CU-07]" --> C_MAN["3a.1 Registrar compra y fidelización manual indicando motivo de canje de puntos"]
    C_MAN --> C3["4. Solicitar cierre formal de la sesión de compra y fidelización"]
    D3_1 -- "[no: todos escanearon]" --> C3
    C8["8. Visualizar resumen final de la sesión y alertas emitidas"] --> FIN3((◉ Fin))
  end

  subgraph Calle_Sis3["Calle: Plataforma E-Commerce CoffeeCol / Tantico Café"]
    C1 --> C1_S["2. Presentar listado en tiempo real de la ficha"]
    C1_S --> C2
    C3 --> D3_2{"¿Sesión sigue abierta al confirmar cierre?"}
    D3_2 -- "[sesión ya expirada por tiempo -> Flujo Alterno 5a]" --> C_EXP["5a. Consolidar cierre por expiración de jornada"]
    D3_2 -- "[error de comunicación al cerrar -> Excepción 5b]" --> C_ERR["5b. Conservar sesión activa e informar reintento al gestor comercial"]
    C_ERR --> C2
    D3_2 -- "[sesión abierta]" --> C4["5. Invalidar pedido en checkout y cambiar estado de sesión a Cerrada"]
    C_EXP --> C5["6. Marcar como Productos en Stock Crítico a los clientes compradores registrados en el Club Tantico sin registro"]
    C4 --> C5
    C5 --> D3_3{"¿Algún producto en stock crítico acumula >= 3 fallas?"}
    D3_3 -- "[acumula >= 3 unidades críticas de inventario / alertas -> CU-10]" --> C6["7a. Generar alerta temprana de quiebre de stock / abandono de compra para seguimiento"]
    D3_3 -- "[menos de 3 unidades críticas de inventario / alertas]" --> C7["7. Consolidar totales de compra y fidelización de la jornada"]
    C6 --> C7
    C7 --> C8
  end
```
