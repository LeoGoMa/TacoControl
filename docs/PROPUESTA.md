# TacoControl — Propuesta

Proyecto final · Desarrollo en iOS · Entrega: 30 de noviembre de 2026

Equipo:

- Leonel Alessandro González Martínez
- Luis David Santoyo Romero
- Eduardo Emiliano Yépez Márquez
- Dominik Caleb Moreno Hernández

![Logotipo de TacoControl](logo.svg)

## 1. Problemática

En un puesto pequeño de tacos, los pedidos se anotan en papel o se recuerdan de memoria. En las horas de más gente eso causa errores:

- **Confusiones:** no queda claro qué pidió cada cliente ni cuáles pedidos ya se entregaron.
- **Errores de cobro:** el total se suma de cabeza o en la libreta, con precios que a veces cambian.
- **Sin cierre del día:** al final de la jornada nadie sabe con certeza cuántos pedidos se entregaron ni cuánto se vendió.

## 2. Justificación

- **El teléfono ya está a la mano.** Una app sencilla registra un pedido en segundos, sin equipo extra ni capacitación.
- **El servidor hace las cuentas.** La app solo manda qué productos y cuántos; la API lee los precios vigentes, calcula cada línea y el total. Así el total no depende de sumar a mano, y un cambio de precio no altera los pedidos anteriores.
- **Estados claros.** Cada pedido está pendiente o entregado. La lista se puede filtrar para ver solo lo que falta entregar.
- **Ventas confiables.** Solo cuentan los pedidos entregados, agrupados por su fecha de entrega en la zona horaria del negocio (`America/Mexico_City`).
- **Tolerante a una mala conexión.** Sin internet, la app muestra lo último guardado en el teléfono. Cada pedido lleva un identificador único generado en el teléfono, así que si un envío se repite por una falla de red, el servidor no lo duplica.
- **Académica.** El proyecto aplica lo visto en el curso: navegación con `NavigationStack`, componentes reutilizables, controles de SwiftUI, `@State`, almacenamiento local con SwiftData y una API REST real en la nube.

## 3. Objetivo

**General:** desarrollar una app administrativa para iOS que registre los pedidos de un puesto de tacos, calcule sus totales y muestre las ventas del día, con datos guardados en el teléfono y en un servidor en la nube.

**Específicos:**

1. Mostrar el menú con nombre y precio en pesos, y el detalle de cada producto.
2. Crear pedidos desde una hoja modal: cliente opcional, uno o varios productos y su cantidad.
3. Listar los pedidos, ver su detalle y cambiar su estado entre pendiente y entregado.
4. Mostrar cuántos pedidos se entregaron hoy y cuánto suman.
5. Guardar una copia local con SwiftData para consultar sin conexión.
6. Publicar una API REST en Java con PostgreSQL en la nube, accesible por HTTPS.

## 4. Alcance

**Menú**
- Lista de tacos con nombre y precio en MXN, y detalle de cada producto.
- Datos de ejemplo (ficticios): Pastor $18, Bistec $22 y Suadero $20. Los precios se cambian en las semillas del servidor (`backend-netbeans/sql/02_seed.sql`).

**Pedidos**
- Hoja modal para crear un pedido con cliente opcional, uno o varios productos y sus cantidades (de 1 a 99).
- Subtotal y total automáticos, sin impuestos, descuentos ni propinas.
- Lista de pedidos, detalle de cada uno y cambio de estado: pendiente o entregado.
- No se permiten pedidos vacíos ni cantidades menores que 1.
- Un reintento por problemas de conexión no crea un pedido duplicado.

**Ventas**
- Tarjetas con los pedidos entregados hoy y la suma de sus totales.
- Solo cuenta un pedido entregado, según su fecha de entrega.

**Fuera del alcance**
- Inventario, proveedores, empleados, cuentas de usuario e inicio de sesión.
- Pagos reales, entregas a domicilio, impuestos, descuentos y propinas.
- Editar el menú desde la app.
- Gráficas: las ventas se muestran con tarjetas de métricas.
- Guardar pedidos sin conexión para enviarlos después. Sin internet, la hoja de nuevo pedido muestra el error y sigue abierta para reintentar.

## 5. Arquitectura

```
┌──────────────────────────────────────────────┐
│ iPhone · app TacoControl (iOS 17+)           │
│                                              │
│  Vistas SwiftUI ── leen con @Query ──┐       │
│      │                               │       │
│  ViewModels ── guardan ──> SwiftData (local) │
│      │                                       │
│  TacoService (URLSession, async/await)       │
└──────┬───────────────────────────────────────┘
       │ HTTPS · JSON
       ▼
┌──────────────────────────────────────────────┐
│ Railway · servicio "api" (contenedor Docker) │
│ Tomcat 11 + Jersey (Jakarta REST), Java 21   │
│ rest → controller → model / connection       │
└──────┬───────────────────────────────────────┘
       │ JDBC · red privada de Railway
       ▼
┌──────────────────────────────────────────────┐
│ Railway · servicio "Postgres" (con volumen)  │
│ Tablas: products, orders, order_items        │
└──────────────────────────────────────────────┘
```

- **App:** las vistas de Menú y Pedidos siempre leen de SwiftData. Los ViewModels piden los datos a la API y, solo si responde bien, actualizan SwiftData por id. Si falla la conexión, esas vistas siguen mostrando lo guardado con el aviso "Sin conexión". Las ventas del día se piden siempre a la API y no se guardan en SwiftData; sin conexión, Ventas muestra el aviso.
- **API:** valida cada petición, calcula los totales y guarda cada pedido con sus artículos en una sola transacción. Todas las respuestas son JSON; los errores tienen la forma `{"error":"mensaje"}`. El contrato completo está en [`API.md`](API.md).
- **Base de datos:** PostgreSQL con tres tablas. Cada artículo guarda el nombre y el precio del producto al momento del pedido.
- **Desarrollo local:** el mismo backend se abre en NetBeans y corre en el Tomcat de la PC (`http://localhost:8080/tacocontrol`), con PostgreSQL en Docker.
- **Nube:** la propuesta inicial consideraba Render y Neon. Se usó **Railway** porque aloja en un mismo proyecto el contenedor de la API y la base PostgreSQL, que se comunican por una red privada, y ya se tenía experiencia con él. URL pública: `https://api-production-665e5e4a.up.railway.app`. El crédito de prueba de Railway cubre hasta alrededor del 10 de diciembre de 2026 (detalles en `README_DEPLOY.md`).

## 6. Tecnologías

| Parte | Tecnologías |
| --- | --- |
| App iOS | Swift 5, SwiftUI, SwiftData, `URLSession` con `async/await`; iOS 17 o posterior; Xcode 16 |
| API | Java 21, Jakarta REST con Jersey 4.0.3, Gson 2.15, controlador JDBC de PostgreSQL 42.7; proyecto Maven que genera un `.war` |
| Servidor | Apache Tomcat 11, en el Tomcat de la PC (NetBeans) y en un contenedor Docker en la nube |
| Base de datos | PostgreSQL: en Docker en la PC y administrado por Railway en la nube |
| Nube | Railway (contenedor Docker de la API y servicio PostgreSQL) |
| Herramientas | Apache NetBeans 25, Xcode, Docker Desktop, Git y GitHub |
| Pruebas | JUnit 5 para las reglas de los pedidos y el cálculo del día; `backend-netbeans/pruebas/probar_api.py` para los endpoints, local y en la nube |
| Diseño | Figma, siguiendo [`FIGMA_GUIA.md`](FIGMA_GUIA.md); paleta de 5 colores y SF Symbols |

## 7. Entregables

| Entregable | Archivo |
| --- | --- |
| Propuesta | `docs/PROPUESTA.md` (este documento) |
| Logotipo | `docs/logo.svg` |
| Maquetado en Figma | Se construye en Figma siguiendo `docs/FIGMA_GUIA.md` |
| Proyecto de Xcode | `ios/TacoControl/TacoControl.xcodeproj` |
| API REST (NetBeans) | `backend-netbeans/` |
| Documentación de la API | `docs/API.md` |
| Despliegue en la nube | `README_DEPLOY.md` |
| Cómo abrir y probar el proyecto | `README.md` |
