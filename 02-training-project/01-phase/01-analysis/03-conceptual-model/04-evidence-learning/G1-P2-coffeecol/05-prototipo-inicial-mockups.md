# 05 · Prototipo Inicial del Software (Mockups Rotulados por Caso de Uso)

**Proyecto:** Plataforma E-Commerce de Café de Especialidad del Huila — CoffeeCol / Tantico Café (`coffeecol`)  
**Autor (GitHub):** `@estiben08`  
**RAP asociado:** 592374 · Realiza prototipo inicial del software de acuerdo con los casos de uso identificados (Criterio C5).  
**Insumo reutilizado y ajustado:** `03-execute/17-week/02-optional-activity/coffeecol_mockup (1).html` y `03-execute/14-week/02-optional-activity/CoffeeCol_Mockup.pptx`.

---

## 1. Índice de Pantallas del Prototipo y Trazabilidad a Casos de Uso (Cero Pantallas Huérfanas)

Cada una de las **4 pantallas del prototipo** (superando el mínimo exigible de 3) lleva un rótulo superior explícito con el código y nombre del caso de uso que atiende y los requisitos funcionales asociados:

| # | Pantalla del Prototipo | Caso(s) de Uso que Atiende (Rótulo) | Requisitos Funcionales | Actor Usuario | Archivos Entregados |
|---|---|---|---|---|---|
| **1** | **Pantalla 1 · Apertura de Sesión y Proyección de Checkout/JWT Dinámico** | `CU-03 Gestionar carrito y preliquidar pedido` y `CU-04 Calcular subtotal, tarifa de envío y puntos` | `RF-04`, `RF-05`, `RF-06` | `GestorComercial` | [`05-pantalla-1-catalogo-carrito.svg`](./05-pantalla-1-catalogo-carrito.svg) · [`05-pantalla-1-catalogo-carrito.png`](./05-pantalla-1-catalogo-carrito.png) |
| **2** | **Pantalla 2 · Interfaz Móvil del Cliente (Escaneo Checkout/JWT, Comprobante y Mensajes de Excepción)** | `CU-05 Confirmar pedido en checkout` y `CU-06 Validar precios en servidor, stock y token JWT` | `RF-07`, `RF-08`, `RF-09` | `ClienteRegistrado` | [`05-pantalla-2-checkout-cliente.svg`](./05-pantalla-2-checkout-cliente.svg) · [`05-pantalla-2-checkout-cliente.png`](./05-pantalla-2-checkout-cliente.png) |
| **3** | **Pantalla 3 · Panel de Monitoreo en Tiempo Real, Reserva / Canje Manual y Cierre de Sesión** | `CU-08 Gestionar ciclo de pedidos y fidelización` y `CU-07 Canjear recompensa o bono de puntos` | `RF-10`, `RF-11` | `GestorComercial` | [`05-pantalla-3-panel-pedidos.svg`](./05-pantalla-3-panel-pedidos.svg) · [`05-pantalla-3-panel-pedidos.png`](./05-pantalla-3-panel-pedidos.png) |
| **4** | **Pantalla 4 · Consulta de Historial, Exportación CSV/Excel y Alertas Tempranas de Quiebre de Stock** | `CU-09 Exportar reporte analítico de ventas y KPIs` y `CU-10 Generar alerta de stock crítico y reabastecimiento` | `RF-12`, `RF-13` | `GestorComercial`, `Administrador` | [`05-pantalla-4-reportes-kpis.svg`](./05-pantalla-4-reportes-kpis.svg) · [`05-pantalla-4-reportes-kpis.png`](./05-pantalla-4-reportes-kpis.png) |

---

## 2. Visualización de las 4 Pantallas Rotuladas

### Pantalla 1 · `CU-03 Gestionar carrito y preliquidar pedido` + `CU-04 Calcular subtotal, tarifa de envío y puntos`
![Pantalla 1](./05-pantalla-1-catalogo-carrito.svg)

### Pantalla 2 · `CU-05 Confirmar pedido en checkout` + `CU-06 Validar precios en servidor, stock y token JWT`
![Pantalla 2](./05-pantalla-2-checkout-cliente.svg)

### Pantalla 3 · `CU-08 Gestionar ciclo de pedidos y fidelización` + `CU-07 Canjear recompensa o bono de puntos`
![Pantalla 3](./05-pantalla-3-panel-pedidos.svg)

### Pantalla 4 · `CU-09 Exportar reporte analítico de ventas y KPIs` + `CU-10 Generar alerta de stock crítico y reabastecimiento`
![Pantalla 4](./05-pantalla-4-reportes-kpis.svg)
