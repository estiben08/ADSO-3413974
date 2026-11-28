# 04 · Especificación del Diagrama de Casos de Uso UML y Justificación de Relaciones

**Proyecto:** Plataforma E-Commerce de Café de Especialidad del Huila — CoffeeCol / Tantico Café (`coffeecol`)  
**Autor (GitHub):** `@estiben08`  
**RAP asociado:** 592373 · Elabora diagramas de casos de uso de acuerdo con los estándares actuales mediante UML (Criterio C4).

---

## 1. Archivos del Diagrama Entregados en esta Carpeta

- **Fuente editable Draw.io:** [`04-diagrama-casos-uso.drawio`](./04-diagrama-casos-uso.drawio)
- **Fuente editable Mermaid:** [`04-diagrama-casos-uso.mmd`](./04-diagrama-casos-uso.mmd)
- **Imagen vectorial SVG:** [`04-diagrama-casos-uso.svg`](./04-diagrama-casos-uso.svg)
- **Imagen PNG de alta resolución:** [`04-diagrama-casos-uso.png`](./04-diagrama-casos-uso.png)

![Diagrama de Casos de Uso UML](./04-diagrama-casos-uso.svg)

---

## 2. Actores Identificados (Fuera de la Frontera del Sistema)

| Actor | Tipo de Actor | Rol en el Dominio | Casos de Uso que Inicia o con los que Interactúa |
|---|---|---|---|
| **GestorComercial** | Primario | Encargado comercial de Tantico Café responsable de procesar los pedidos recibidos, actualizar su estado (pendiente, procesando, enviado, entregado), validar canjes de puntos y consultar reportes de ventas. | `CU-01`, `CU-03`, `CU-07`, `CU-08`, `CU-09` |
| **Cliente** | Primario | Comprador de café de especialidad que navega el catálogo y el mapa del Huila, agrega productos al carrito, confirma sus pedidos en el checkout, guarda favoritos/direcciones y acumula puntos en el Club Tantico. | `CU-01`, `CU-05` |
| **Administrador** | Primario | Administrador general de la plataforma CoffeeCol encargado de gestionar el catálogo de 25 cafés y 5 categorías, sedes de tostaduría, clientes, estados de pedidos y exportación de reportes analíticos con KPIs. | `CU-01`, `CU-02`, `CU-09` |
| **Servicio Firebase Auth / Motor Puntos (Reloj)** | Secundario / Iniciador de eventos automáticos | Servicio externo e interno que valida la autenticación Google/Magic Link de clientes, liquida los puntos por cada compra confirmada, otorga el bono anual de 100 puntos de cumpleaños y alerta stock crítico. | `CU-04` (actualización periódica), `CU-08` (expiración de ventana) |

---

## 3. Catálogo de Casos de Uso (10 Casos · Nombres en formato Verbo + Objeto)

> **Cumplimiento de la Regla de Arbitraje #1 (CRUD como casos de uso):** Las operaciones de creación, consulta, actualización e inactivación de usuarios, fichas, ambientes y listas de cafés favoritos comparten el mismo actor (`Administrador`) y el mismo objetivo de negocio (mantener actualizado el catálogo maestro académico), por lo que se agrupan en un único caso de uso `CU-02 Gestionar catálogo de cafés, categorías y usuarios`, evitando fragmentar CRUD sin justificación.

| Código | Nombre del Caso de Uso (Verbo + Objeto) | Actor Iniciador | Objetivo de Negocio | Requisitos que Atiende |
|---|---|---|---|---|
| **CU-01** | **Autenticar usuario** | `GestorComercial`, `ClienteRegistrado`, `Administrador` | Verificar la identidad y el estado activo del usuario mediante sus credenciales para habilitar las funciones propias de su perfil. | `RF-01` |
| **CU-02** | **Gestionar catálogo de cafés, categorías y usuarios** | `Administrador` | Administrar el ciclo de vida del catálogo de cafés de especialidad (creación, precios, stock e imágenes en 5 categorías), sedes de tostaduría y cuentas de usuarios/clientes. | `RF-02`, `RF-03` |
| **CU-03** | **Gestionar carrito y preliquidar pedido** | `GestorComercial` | Iniciar formalmente la compra y fidelización de café de especialidad de una ficha en un ambiente y fecha determinados, registrando la tarifa de envío y precios reales en servidor y habilitando la ventana de procesamiento de checkout. | `RF-04` |
| **CU-04** | **Calcular subtotal, tarifa de envío y puntos** | Caso base `CU-03` (`«include»`) / `Temporizador` | Calcular automáticamente el subtotal del carrito, el costo de envío ($12.000 COP o gratuito para compras >= $150.000 COP), el total en COP y los puntos de fidelización a otorgar. | `RF-05`, `RF-06` |
| **CU-05** | **Confirmar pedido en checkout** | `ClienteRegistrado` | Capturar los datos y dirección de entrega del comprador y registrar en firme el pedido de café en el sistema generando un número de orden único rastreable. | `RF-07` |
| **CU-06** | **Validar precios en servidor, stock y token JWT** | Caso base `CU-05` (`«include»`) | Comprobar obligatoriamente que el pedido en checkout sea auténtico y vigente, que el cliente registrado esté conectado a la misma tabla oficial de precios del catálogo en servidor y que no tenga un registro previo en la misma sesión. | `RF-08`, `RF-09` |
| **CU-07** | **Canjear recompensa o bono de puntos** | `GestorComercial` (extiende a `CU-08`) | Permitir aplicar en el pedido o perfil del cliente el canje de puntos acumulados (10% descuento por 300 pts, café gratis por 500 pts, kit premium por 1000 pts) o el bono anual de 100 puntos por cumpleaños. | `RF-10` |
| **CU-08** | **Gestionar ciclo de pedidos y fidelización** | `GestorComercial` | Supervisar en el panel administrativo los pedidos entrantes, gestionar sus transiciones de estado (pendiente → procesando → enviado → entregado / cancelado) y actualizar el nivel de fidelización del cliente. | `RF-11` |
| **CU-09** | **Exportar reporte analítico de ventas y KPIs** | `GestorComercial`, `Administrador` | Consultar el consolidado de compras y movimientos de puntos e unidades críticas de inventario / alertas filtrando por ficha, cliente registrado o rango de fechas y descargarlo en archivo tabular compatible con hojas de cálculo. | `RF-12` |
| **CU-10** | **Generar alerta temprana de alerta operativa de pedido/stock** | Extiende a `CU-08` (`«extend»`) | Emitir automáticamente una alerta de seguimiento de quiebre de stock / abandono de compra cuando, al cerrar la sesión, un cliente alcanza o supera el umbral de 3 unidades críticas de inventario / alertas acumuladas en la ficha. | `RF-13` |

---

## 4. Justificación de Relaciones `«include»`, `«extend»` y Generalización (Regla de Arbitraje #2)

Cada relación incluida en el diagrama sigue estrictamente la semántica y dirección de flecha de UML 2.5:

| # | Tipo de Relación | Caso Origen (Flecha sale de) | Caso Destino (Flecha apunta a) | Punto de Extensión / Condición | Justificación en una línea (Por qué es `include` o `extend`) |
|---|---|---|---|---|---|
| **R-01** | `«include»` | `CU-03 Gestionar carrito y preliquidar pedido` | `CU-04 Calcular subtotal, tarifa de envío y puntos` | Obligatorio en cada ejecución | **Es `«include»`** porque ningún carrito de compras puede preliquidarse sin ejecutar obligatoriamente el cálculo de subtotal, regla de envío ($12.000 o gratis >= $150.000) y puntos estimados; la flecha va del caso base (`CU-03`) al caso incluido (`CU-04`). |
| **R-02** | `«include»` | `CU-05 Confirmar pedido en checkout` | `CU-06 Validar precios en servidor, stock y token JWT` | Obligatorio en cada ejecución | **Es `«include»`** porque toda confirmación de pedido en el checkout ejecuta siempre y sin excepción la validación de sesión activa, el recálculo de precios reales en el servidor (RNF-006) y la verificación de stock antes de crear la orden; la flecha va del caso base (`CU-05`) al incluido (`CU-06`). |
| **R-03** | `«extend»` | `CU-07 Canjear recompensa o bono de puntos` | `CU-08 Gestionar ciclo de pedidos y fidelización` | **Punto de extensión:** *Excepción de dispositivo en línea*. **Condición:** `[cliente registrado presente sin celular o con falla de interfaz de pago/checkout]` | **Es `«extend»`** porque la gestión del pedido y del perfil opera normalmente sin canjes; el descuento por recompensa o bono de cumpleaños solo se ejecuta opcionalmente cuando el cliente cumple la condición de puntos o fecha; la flecha apunta hacia el caso base (`CU-08`). |
| **R-04** | `«extend»` | `CU-10 Generar alerta de stock crítico y reabastecimiento` | `CU-08 Gestionar ciclo de pedidos y fidelización` | **Punto de extensión:** *Consolidación de unidades críticas de inventario / alertas al cierre*. **Condición:** `[cliente registrado acumula >= 3 unidades críticas de inventario / alertas en la ficha]` | **Es `«extend»`** porque la alerta de quiebre de stock / abandono de compra solo se dispara condicionalmente al cerrar la sesión si algún cliente registrado sin stock alcanza el umbral de tres o más alertas de stock; la flecha apunta desde el caso que extiende (`CU-10`) hacia el caso base (`CU-08`). |
