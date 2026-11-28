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
    INI((● Inicio)) --> A1["1. Explorar catálogo de cafés especiales del Huila"]
    A1 --> A2["2. Seleccionar café, gramaje y cantidad para el carrito"]
    A6["6. Visualizar carrito lateral con subtotal, envío y puntos en COP"] --> FIN((◉ Fin))
    ALT_REABRIR["3a.1 Incrementar unidades del café ya existente en carrito"] --> A6
    EXC_RED["4b.1 Aplicar tarifa estándar de envío nacional ($12.000 COP)"] --> A6
  end

  subgraph Calle_Sistema["Calle: Plataforma E-Commerce CoffeeCol / Tantico Café"]
    A2 --> D1{"¿Lote del café activo y con stock disponible?"}
    D1 -- "[producto nuevo en carrito y con stock]" --> D2{"¿Subtotal acumulado >= $150.000 COP?"}
    D1 -- "[producto ya estaba en carrito -> Flujo Alterno 3a]" --> ALT_REABRIR
    D1 -- "[lote agotado en tostaduría -> Excepción 3b]" --> EXC_CERRADA["3b.1 Informar que el lote está agotado y sugerir café similar"]
    EXC_CERRADA --> FIN_EXC
    D2 -- "[subtotal >= $150.000 -> Envío Gratis $0]" --> FORK1["=== Barra de Bifurcación (Fork) ==="]
    D2 -- "[subtotal < $150.000 -> Envío $12.000 (Alterno 4a)]" --> EXC_RED
    FORK1 --> A3["4.1 Persistir estado del carrito en almacenamiento local y sesión"]
    FORK1 --> A4["4.2 Calcular subtotal, tarifa de envío y puntos estimados (CU-04)"]
    A3 --> JOIN1["=== Barra de Unión (Join) ==="]
    A4 --> JOIN1
    JOIN1 --> A5["5. Actualizar contador flotante (FAB) y resumen de compra"]
    A5 --> A6
  end
```

### Coherencia con la Plantilla Extendida `CU-03` y Justificación de Concurrencia:
- **Calles (*Swimlanes*):** `GestorComercial` y `Plataforma E-Commerce CoffeeCol / Tantico Café`.
- **Decisiones y guardas completas:**
  - Decisión 1 (`¿Existe sesión previa de la ficha hoy?`): `[no existe sesión hoy]` (flujo principal), `[sesión activa hoy]` (corresponde al **Flujo Alterno 3a** de la plantilla `CU-03`) y `[sesión ya cerrada hoy]` (corresponde a la **Excepción 3b** de la plantilla `CU-03`).
  - Decisión 2 (`¿Red de la plataforma CoffeeCol identificable y válida?`): `[red institucional válida]` (continúa al paso 4) y `[red inválida o sin IP local]` (corresponde a la **Excepción 4b** de la plantilla `CU-03`).
- **Concurrencia (`Fork / Join`):** Una vez validada la red de la plataforma CoffeeCol, el sistema ejecuta en paralelo (mediante bifurcación y unión) la creación del registro de sesión activa con la red segura de sede de la plataforma CoffeeCol y la generación criptográfica del primer pedido en checkout temporal (`CU-04`), uniendo ambos flujos antes de mostrar el Checkout/JWT en pantalla.

---

## 3. Diagrama de Actividades 2: `CU-05 Confirmar pedido en checkout` (incluye `CU-06`)

![Diagrama de Actividades CU-05](./01-actividad-cu05-checkout-pedido.svg)

```mermaid
flowchart TD
  subgraph Calle_Cliente["Calle: Cliente Registrado CoffeeCol"]
    INI2((● Inicio)) --> B1["1. Abrir formulario de checkout y confirmar dirección de entrega"]
    B1 --> B2["2. Enviar orden de compra de café especial con token de sesión"]
    ALT_RENOVAR["4a.1 Corregir datos de teléfono o dirección en el formulario"] --> B2
    B8["7. Visualizar comprobante de pedido #PED-2026 y puntos acreditados"] --> FIN2((◉ Fin Exitoso))
    B_RECHAZO["Visualizar motivo de rechazo en pantalla móvil"] --> FIN2_ERR((◉ Fin Rechazado))
  end

  subgraph Calle_Sistema2["Calle: Plataforma E-Commerce CoffeeCol / Tantico Café (Validación CU-06)"]
    B2 --> B3["3. Verificar estado de la sesión y firma del pedido en checkout"]
    B3 --> D2_1{"¿Sesión activa y campos de envío válidos?"}
    D2_1 -- "[datos de envío incompletos -> Flujo Alterno 4a]" --> ALT_AVISO["4a. Resaltar campos pendientes en formulario de checkout"]
    ALT_AVISO --> ALT_RENOVAR
    D2_1 -- "[token JWT/Firebase expirado -> Excepción 4b]" --> EXC2_1["4b. Rechazar operación por sesión expirada y solicitar login"]
    EXC2_1 --> B_RECHAZO
    D2_1 -- "[sesión activa y firma válida]" --> D2_2{"¿Precios reales en servidor y stock disponible OK?"}
    D2_2 -- "[red segura de sede diferente -> Excepción 5b]" --> EXC2_2["5b. Rechazar por ubicación fuera de la red de la plataforma CoffeeCol y auditar"]
    EXC2_2 --> B_RECHAZO
    D2_2 -- "[precios recalculados y stock verificado]" --> D2_3{"¿Cliente aplica canje de puntos (CU-07)?"}
    D2_3 -- "[con canje de recompensa activo -> Flujo Alterno 6a]" --> ALT_DUP["6a. Descontar puntos canjeados y aplicar beneficio al pedido"]
    ALT_DUP --> B8
    D2_3 -- "[sin registro previo]" --> FORK2["=== Barra de Bifurcación (Fork) ==="]
    FORK2 --> B5["6.1 Asentar compra y fidelización como Presente con hora exacta"]
    FORK2 --> B6["6.2 Acreditar puntos ganados en historial y actualizar nivel Club"]
    B5 --> JOIN2["=== Barra de Unión (Join) ==="]
    B6 --> JOIN2
    JOIN2 --> B8
  end
```

### Coherencia con la Plantilla Extendida `CU-05` y Justificación de Concurrencia:
- **Calles (*Swimlanes*):** `ClienteRegistrado` y `Plataforma E-Commerce CoffeeCol / Tantico Café`.
- **Decisiones y guardas completas:**
  - Decisión 1 (`¿Sesión activa y pedido en checkout vigente?`): `[sesión activa y firma válida]`, `[datos de envío incompletos]` (**Flujo Alterno 4a**: el cliente registrado reescanea el código recién actualizado y logra el objetivo) y `[sesión cerrada o firma alterada]` (**Excepción 4b**).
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
    D3_1 -- "[sí: cumple condición de puntos/cumpleaños -> CU-07]" --> C_MAN["3a.1 Aplicar canje de recompensa o bono de 100 pts con traza"]
    C_MAN --> C3["4. Seleccionar nuevo estado del pedido (Procesando/Enviado/Entregado)"]
    D3_1 -- "[no: flujo estándar de despacho]" --> C3
    C8["8. Visualizar resumen final de la sesión y alertas emitidas"] --> FIN3((◉ Fin))
  end

  subgraph Calle_Sis3["Calle: Plataforma E-Commerce CoffeeCol / Tantico Café"]
    C1 --> C1_S["2. Presentar listado en tiempo real de la ficha"]
    C1_S --> C2
    C3 --> D3_2{"¿Transición de estado del pedido es válida?"}
    D3_2 -- "[solicitud de cancelación válida -> Flujo Alterno 5a]" --> C_EXP["5a. Cambiar estado a Cancelado y reintegrar stock al lote"]
    D3_2 -- "[error de comunicación al cerrar -> Excepción 5b]" --> C_ERR["5b. Conservar sesión activa e informar reintento al gestor comercial"]
    C_ERR --> C2
    D3_2 -- "[sesión abierta]" --> C4["5. Actualizar estado del pedido, registrar guía y auditar cambio"]
    C_EXP --> C5["6. Recalcular puntos acumulados y nivel del cliente (Espresso/Plata/Oro)"]
    C4 --> C5
    C5 --> D3_3{"¿Stock restante del café queda <= 5 unidades?"}
    D3_3 -- "[acumula >= 3 unidades críticas de inventario / alertas -> CU-10]" --> C6["7a. Generar alerta temprana de quiebre de stock / abandono de compra para seguimiento"]
    D3_3 -- "[stock > 5 unidades]" --> C7["7. Actualizar indicadores KPI de ventas del dashboard"]
    C6 --> C7
    C7 --> C8
  end
```
