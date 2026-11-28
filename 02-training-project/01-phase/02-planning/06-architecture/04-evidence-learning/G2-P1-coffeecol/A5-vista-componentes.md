# A5 · Vista de Componentes del Software

**Proyecto:** Plataforma E-Commerce de Café de Especialidad del Huila — CoffeeCol / Tantico Café (`coffeecol`)  
**Autor (GitHub):** `@estiben08` · **Ficha:** 3413974  
**RAP asociado:** 593103 (01) · Crea la vista de componentes para visualizar el software en fases avanzadas del ciclo de vida (Criterio 5).

---

## 1. Archivos de la Vista de Componentes

- **Fuente editable Draw.io:** [`A5-vista-componentes.drawio`](./A5-vista-componentes.drawio)
- **Imagen vectorial SVG:** [`A5-vista-componentes.svg`](./A5-vista-componentes.svg)
- **Imagen PNG:** [`A5-vista-componentes.png`](./A5-vista-componentes.png)

![Vista de Componentes UML](./A5-vista-componentes.svg)

---

## 2. Diagrama de Componentes en Mermaid (con Interfaces Provistas y Requeridas)

```mermaid
flowchart LR
  subgraph Presentacion["Capa de Presentacion"]
    CMP_UI["<<component>>
InterfazWebMVC
(Vistas + Controladores HTTP)"]
  end

  subgraph Negocio["Capa de Logica de Negocio"]
    CMP_AUTH["<<component>>
ComponenteAutenticacionSeguridad"]
    CMP_ACAD["<<component>>
ComponenteCatalogoProductos"]
    CMP_Checkout/JWT["<<component>>
ComponenteCarritoCheckout"]
    CMP_VAL["<<component>>
ComponentePedidosFidelizacion"]
    CMP_REP["<<component>>
ComponenteReportesAlertas"]
  end

  subgraph Datos["Capa de Acceso a Datos"]
    CMP_DAT["<<component>>
ComponentePersistenciaSQL
(Repositorios + Connection Pool)"]
  end

  CMP_UI -- "requiere: IAutenticacion" --> CMP_AUTH
  CMP_UI -- "requiere: ICatalogoProductos" --> CMP_ACAD
  CMP_UI -- "requiere: ICarritoCheckout" --> CMP_Checkout/JWT
  CMP_UI -- "requiere: IMovimientoPuntos" --> CMP_VAL
  CMP_UI -- "requiere: IReportesAlertas" --> CMP_REP

  CMP_VAL -- "requiere: ICarritoCheckout (verificar token)" --> CMP_Checkout/JWT
  CMP_VAL -- "requiere: IAutenticacion (auditar)" --> CMP_AUTH
  CMP_Checkout/JWT -- "requiere: IReportesAlertas (evaluar >=3 alertas de stock al cierre)" --> CMP_REP

  CMP_AUTH -- "requiere: IRepositorioDatos" --> CMP_DAT
  CMP_ACAD -- "requiere: IRepositorioDatos" --> CMP_DAT
  CMP_Checkout/JWT -- "requiere: IRepositorioDatos" --> CMP_DAT
  CMP_VAL -- "requiere: IRepositorioDatos" --> CMP_DAT
  CMP_REP -- "requiere: IRepositorioDatos" --> CMP_DAT
```

---

## 3. Tabla de Mapeo de los 7 Componentes (Interfaces Provistas, Requeridas, Clases Agrupadas y Requisitos)

Se diseñan **7 componentes modulares** (superando el mínimo exigible de 5), cada uno con sus interfaces provistas, interfaces requeridas, dirección de dependencia correcta, clases del diagrama `A2` que agrupa y requisitos (`RF` y `RNF`) que atiende:

| # | Componente | Interfaz que Provee | Interfaz que Requiere | Clases del Diagrama `A2` que Agrupa | Requisitos que Atiende |
|---|---|---|---|---|---|
| **1** | **`InterfazWebMVC`** *(Presentación)* | `IControladorHTTP` (Endpoints web y REST/JSON hacia navegadores) | `IAutenticacion`, `ICatalogoProductos`, `ICarritoCheckout`, `IMovimientoPuntos`, `IReportesAlertas` | Controladores HTTP (`AuthController`, `CatalogoController`, `SesionCheckout/JWTController`, `Compra y FidelizaciónController`, `ReporteController`) y plantillas responsivas. | `RF-01`, `RF-04`, `RF-07`, `RF-11`, `RF-12`, `RNF-03` |
| **2** | **`ComponenteAutenticacionSeguridad`** | `IAutenticacion` (`autenticarUsuario`, `verificarPermisoRol`, `registrarEventoAuditoria`) | `IRepositorioDatos` | `Usuario`, `Administrador`, `GestorComercial`, `ClienteRegistrado`, `GestorHashPassword`, `ServicioAuditoria`. | `RF-01`, `RF-09` (auditoría de rechazos), `RNF-02` |
| **3** | **`ComponenteCatalogoProductos`** | `ICatalogoProductos` (`gestionarUsuarios`, `gestionarFichas`, `gestionarAmbientes`, `registrarFavoritos CompradoresMasivo`) | `IAutenticacion`, `IRepositorioDatos` | `ProductoCafe`, `ProductoFavorito`, `DireccionEnvio`, `ServicioCatalogoAcademico`. | `RF-02`, `RF-03` |
| **4** | **`ComponenteCarritoCheckout`** | `ICarritoCheckout` (`crearPreliquidacionCarrito`, `calcularSubtotalEnvioYPuntos`, `verificarEstadoSesion`, `cerrarSesion`) | `ICatalogoProductos`, `IReportesAlertas`, `IRepositorioDatos` | `Pedido`, `ItemPedido`, `GeneradorCheckout/JWTHMAC`. | `RF-04`, `RF-05`, `RF-06`, `RF-11`, `RNF-02` |
| **5** | **`ComponentePedidosFidelizacion`** | `IMovimientoPuntos` (`procesarCheckoutPedido`, `registrarReserva / CanjeManual`, `consultarCompra y FidelizaciónEnVivo`) | `ICarritoCheckout`, `IAutenticacion`, `IRepositorioDatos` | `ServicioComercioCoffeeCol`, `MovimientoPuntos`, `IReglaValidacionPedido`, `ValidadorTokenSesionJWT`, `ValidadorPreciosServidor`, `ValidadorPuntosFidelizacion`. | `RF-07`, `RF-08`, `RF-09`, `RF-10`, `RF-11`, `RNF-01`, `RNF-05` |
| **6** | **`ComponenteReportesAlertas`** | `IReportesAlertas` (`evaluarAlertasStock`, `consultarHistorial`, `exportarConsolidado`) | `IRepositorioDatos` | `AlertaInventario`, `FabricaExportadorReporte`, `IExportadorReporte`, `ExportadorCSV`, `ExportadorExcel`. | `RF-12`, `RF-13`, `RNF-05` |
| **7** | **`ComponentePersistenciaSQL`** | `IRepositorioDatos` (`ejecutarConsulta`, `ejecutarTransaccion`, `obtenerConexionPool`) | Driver `MySQL TCP/3306` | `MySQLConnectionPool`, `RepositorioUsuario`, `RepositorioFicha`, `RepositorioSesion`, `RepositorioCompra y Fidelización`, `RepositorioAuditoria`. | Todos (`RF-01` a `RF-13`), `RNF-01`, `RNF-04` |
