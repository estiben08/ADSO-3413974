# A2 · Diagrama de Clases de Diseño Orientado a Objetos

**Proyecto:** Plataforma E-Commerce de Café de Especialidad del Huila — CoffeeCol / Tantico Café (`coffeecol`)  
**Autor (GitHub):** `@estiben08` · **Ficha:** 3413974  
**RAP asociado:** 593103 (01) · Define los entregables de diseño siguiendo los conceptos y principios de orientación a objetos. Crea el diagrama de clases de acuerdo con los requisitos (Criterio 2).

---

## 1. Archivos del Diagrama de Clases

- **Fuente editable Draw.io:** [`A2-diagrama-clases.drawio`](./A2-diagrama-clases.drawio)
- **Fuente editable Mermaid:** [`A2-diagrama-clases.mmd`](./A2-diagrama-clases.mmd)
- **Imagen vectorial SVG:** [`A2-diagrama-clases.svg`](./A2-diagrama-clases.svg)
- **Imagen PNG:** [`A2-diagrama-clases.png`](./A2-diagrama-clases.png)

![Diagrama de Clases de Diseño](./A2-diagrama-clases.svg)

---

## 2. Verificación de Principios de Orientación a Objetos y Mínimos de la Rúbrica

1. **Cantidad de clases (≥ 8 exigidas):** El diagrama modela **18 elementos orientados a objetos** (**16 clases concretas/abstractas y 2 interfaces**), todos con visibilidad (`-` privado, `#` protegido, `+` público), atributos tipados (`int`, `str`, `date`, `time`, `datetime`, `bool`) y métodos con parámetros tipados y tipo de retorno.
2. **Herencia («es un»):** La clase abstracta `Usuario` define el estado y comportamiento común de autenticación y es heredada por `Administrador`, `GestorComercial` y `ClienteRegistrado`, que sobrescriben polimórficamente `+obtenerRol(): str`.
3. **Interfaces y Polimorfismo (≥ 1 interfaz con ≥ 2 implementaciones):**
   - `<<interface>> IReglaValidacionPedido` cuenta con **3 implementaciones concretas**: `ValidadorTokenSesionJWT`, `ValidadorPreciosServidor` y `ValidadorPuntosFidelizacion`. `ServicioComercioCoffeeCol` invoca `+validar(solicitud, sesion)` sobre la interfaz sin conocer la clase concreta.
   - `<<interface>> IExportadorReporte` cuenta con **2 implementaciones concretas**: `ExportadorCSV` y `ExportadorExcel`.
4. **Composición (`*--`) y Agregación (`o--`) usadas con criterio («es parte de»):**
   - **Composición fuerte (`*--`):** `Pedido "1" *-- "1..*" ItemPedido` y `Pedido "1" *-- "0..*" MovimientoPuntos` (los ítems de pedido y tokens JWT de una sesión y sus registros de compra y fidelización son parte constitutiva del ciclo de vida de la sesión).
   - **Agregación (`o--`):** `ProductoCafe "1" o-- "1..*" ProductoFavorito` y `ServicioComercioCoffeeCol "1" o-- "1..*" IReglaValidacionPedido` (las estrategias de validación se inyectan en el servicio y pueden existir independientemente).
5. **Alta cohesión y bajo acoplamiento (Regla 5 de §1.2 de `Rubricas_G2.md`):** Ninguna clase mezcla responsabilidades de áreas distintas:
   - Las clases de dominio (`Usuario`, `ProductoCafe`, `DireccionEnvio`, `Pedido`, `ItemPedido`, `MovimientoPuntos`, `AlertaInventario`) encapsulan únicamente estado y reglas propias de su entidad.
   - La validación antifraude está desacoplada en `ValidadorTokenSesionJWT`, `ValidadorPreciosServidor` y `ValidadorPuntosFidelizacion`.
   - La generación de archivos descargables está aislada en `ExportadorCSV`, `ExportadorExcel` y `FabricaExportadorReporte`.

---

## 3. Código Mermaid del Diagrama de Clases

```mermaid
classDiagram
  class Usuario {
    <<abstract>>
    #idUsuario: int
    #tipoDocumento: str
    #numeroDocumento: str
    #nombreCompleto: str
    #correoInstitucional: str
    -passwordHash: str
    #estadoUsuario: str
    +autenticar(passwordPlano: str) bool
    +esActivo() bool
    +obtenerRol()* str
  }

  class Administrador {
    -cargoCoordinacion: str
    -dependenciaCentro: str
    +obtenerRol() str
    +autorizarPublicacionProducto(codigo: str) bool
  }

  class GestorComercial {
    -areaComercialCargo: str
    -tipoVinculacion: str
    +obtenerRol() str
    +puedeGestionarProducto(idFicha: int) bool
  }

  class Cliente {
    -nivelFidelizacion: str
    -esEmbajador: bool
    -idClienteReferente: Optional~int~
    +obtenerRol() str
    +confirmarCheckoutPedido(token: str, ipOrigen: str) SolicitudCheckout
  }

  class ProductoCafe {
    -idFicha: int
    -codigoSkuCafe: str
    -nombreCafeEspecial: str
    -jornada: str
    -fechaInicio: date
    -fechaFin: date
    -estadoProducto: str
    +estaVigente(fechaActual: date) bool
    +contarClientes CompradoresActivos() int
  }

  class ProductoFavorito {
    -idFicha: int
    -idCliente: int
    -fechaVinculacion: date
    -nivelPreferencia: str
    +marcarComoFavorito() void
    +retirarCliente(motivo: str) void
  }

  class DireccionEnvio {
    -idAmbiente: int
    -codigoCategoria: str
    -nombreCategoria: str
    -metaUnidadesMes: int
    -codigoSlugCategoria: str
    +validarDisponibilidadCategoria(ipCliente: str) bool
  }

  class Pedido {
    -idSesion: int
    -idFicha: int
    -idGestorComercial: int
    -idAmbiente: int
    -fechaPedido: date
    -horaCreacion: time
    -horaDespacho: Optional~time~
    -metodoEnvioCiudad: str
    -estadoPedido: str
    +activarSesion() void
    +agregarItemPedido(secretoHmac: str) ItemPedido
    +cerrarSesion(horaFin: time) int
  }

  class ItemPedido {
    -idTokenQr: int
    -idSesion: int
    -numeroLinea: int
    -codigoItemSku: str
    -hashVerificacionPrecio: str
    -fechaHoraEmision: datetime
    -fechaHoraExpiracion: datetime
    -vigente: bool
    +estaVigente(ahora: datetime) bool
    +verificarFirma(secretoHmac: str) bool
  }

  class MovimientoPuntos {
    -idRegistro: int
    -idSesion: int
    -idCliente: int
    -fechaHoraMovimiento: datetime
    -tipoMovimiento: str
    -modalidadRegistro: str
    -ipOrigenCliente: str
    -observacionMovimiento: Optional~str~
    +aplicarCanjePuntos(motivo: str, idGestorComercial: int) void
    +esPresente() bool
  }

  class AlertaInventario {
    -idAlerta: int
    -idFicha: int
    -idCliente: int
    -fechaGeneracion: date
    -stockMinimoAlerta: int
    -nivelRiesgo: str
    -estadoAlerta: str
    +superaUmbralCritico() bool
    +registrarSeguimiento(nota: str) void
  }

  class IReglaValidacionPedido {
    <<interface>>
    +validar(solicitud: SolicitudCheckout, sesion: Pedido) ResultadoValidacion
  }

  class ValidadorTokenSesionJWT {
    -secretoServidor: str
    -toleranciaSegundos: int
    +validar(solicitud: SolicitudCheckout, sesion: Pedido) ResultadoValidacion
  }

  class ValidadorPreciosServidor {
    -mascaraPrefijo: int
    +validar(solicitud: SolicitudCheckout, sesion: Pedido) ResultadoValidacion
  }

  class ValidadorPuntosFidelizacion {
    +validar(solicitud: SolicitudCheckout, sesion: Pedido) ResultadoValidacion
  }

  class ServicioComercioCoffeeCol {
    -reglasValidacion: List~IReglaValidacionPedido~
    +crearPreliquidacionCarrito(idFicha: int, idInst: int, idAmb: int, ip: str) Pedido
    +procesarCheckoutPedido(solicitud: SolicitudCheckout) MovimientoPuntos
    +actualizarEstadoYAlertasStock(idSesion: int) List~AlertaInventario~
  }

  class IExportadorReporte {
    <<interface>>
    +exportar(registros: List~MovimientoPuntos~) bytes
  }

  class ExportadorCSV {
    -delimitador: str
    +exportar(registros: List~MovimientoPuntos~) bytes
  }

  class ExportadorExcel {
    -incluirHojaAlertas: bool
    +exportar(registros: List~MovimientoPuntos~) bytes
  }

  class FabricaExportadorReporte {
    +crearExportador(formato: str) IExportadorReporte
  }

  Usuario <|-- Administrador
  Usuario <|-- GestorComercial
  Usuario <|-- Cliente

  GestorComercial "1" --> "1..*" ProductoCafe : lidera
  ProductoCafe "1" o-- "1..*" ProductoFavorito : agrupa
  Cliente "1" --> "0..*" ProductoFavorito : posee
  GestorComercial "1" --> "0..*" Pedido : dirige
  ProductoCafe "1" --> "0..*" Pedido : desarrolla
  DireccionEnvio "1" --> "0..*" Pedido : aloja

  Pedido "1" *-- "1..*" ItemPedido : compone
  Pedido "1" *-- "0..*" MovimientoPuntos : compone
  Cliente "1" --> "0..*" MovimientoPuntos : registra
  Cliente "1" --> "0..*" AlertaInventario : acumula
  ProductoCafe "1" --> "0..*" AlertaInventario : reporta

  ServicioComercioCoffeeCol "1" o-- "1..*" IReglaValidacionPedido : ejecuta estrategias
  IReglaValidacionPedido <|.. ValidadorTokenSesionJWT
  IReglaValidacionPedido <|.. ValidadorPreciosServidor
  IReglaValidacionPedido <|.. ValidadorPuntosFidelizacion

  FabricaExportadorReporte ..> IExportadorReporte : instancia
  IExportadorReporte <|.. ExportadorCSV
  IExportadorReporte <|.. ExportadorExcel

```

---

## 4. Tabla de Responsabilidad única (Alta Cohesión) y Trazabilidad por Clase

| # | Clase / Interfaz | Área de Responsabilidad Única (Cohesión) | Requisito(s) que Atiende |
|---|---|---|---|
| 1 | `Usuario` *(abstracta)* | Identidad institucional, verificación de hash de contraseña y estado de cuenta. | `RF-01`, `RNF-02` |
| 2 | `Administrador` | Reglas de autorización para configuración de catálogo académico del centro. | `RF-01`, `RF-02`, `RF-03` |
| 3 | `GestorComercial` | Verificación de asignación docente sobre fichas y dirección de sesiones. | `RF-01`, `RF-04`, `RF-10`, `RF-11` |
| 4 | `ClienteRegistrado` | Construcción de solicitud de marcación Checkout/JWT y vínculo con cliente embajador referente. | `RF-01`, `RF-07` |
| 5 | `ProductoCafe` | Gestión de vigencia comercial y conteo de clientes compradores registrados en el Club Tantico en el grupo. | `RF-02`, `RF-03`, `RF-04` |
| 6 | `ProductoFavorito` | Estado de inscripción (`ACTIVA`, `RETIRADO`) de un cliente dentro de una ficha. | `RF-03`, `RF-11` |
| 7 | `DireccionEnvio` | Datos de la plataforma CoffeeCol física y comprobación HTTPS de pertenencia a red segura de sede local. | `RF-02`, `RF-04`, `RF-08` |
| 8 | `Pedido` | Ciclo de vida de la sesión (`ACTIVA`, `CERRADA`), cálculo de envío y puntos y cierre. | `RF-04`, `RF-06`, `RF-11` |
| 9 | `ItemPedido` | Ventana de validez de tiempo real y verificación de firma `HMAC-SHA256`. | `RF-05`, `RF-06`, `RNF-02` |
| 10 | `MovimientoPuntos` | Estado individual de compra y fidelización (`ACUMULADO`, `CANJEADO`, `BONIFICADO`, `EXPIRADO`). | `RF-07`, `RF-09`, `RF-10`, `RF-11` |
| 11 | `AlertaInventario` | Evaluación de umbral de `>= 3` alertas de stock acumuladas y notas de seguimiento. | `RF-13` |
| 12 | `IReglaValidacionPedido` | Contrato polimórfico para reglas de validación antifraude en checkout de pedido. | `RF-08`, `RF-09`, `RNF-05` |
| 13 | `ValidadorTokenSesionJWT` | Validación criptográfica `HMAC-SHA256` y expiración de ventana de tiempo real. | `RF-05`, `RF-06`, `RF-08`, `RNF-02` |
| 14 | `ValidadorPreciosServidor` | Comparación de prefijo de red local entre la IP de la plataforma CoffeeCol y la IP del móvil. | `RF-08`, `RNF-02` |
| 15 | `ValidadorPuntosFidelizacion` | Prevención de doble compra y fidelización de un mismo cliente registrado en la sesión activa. | `RF-09` |
| 16 | `ServicioComercioCoffeeCol` | Orquestación de apertura, evaluación de cadena de validadores y cierre. | `RF-04`, `RF-07`, `RF-08`, `RF-11`, `RF-13` |
| 17 | `IExportadorReporte` / `ExportadorCSV` / `ExportadorExcel` | Serialización tabular de reportes históricos sin acoplar la lógica de dominio. | `RF-12`, `RNF-05` |
| 18 | `FabricaExportadorReporte` | Instanciación desacoplada del exportador según el formato pedido por el actor. | `RF-12`, `RNF-05` |
