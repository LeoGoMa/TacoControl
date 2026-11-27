# TacoControl — Documentación de la API

API REST de TacoControl. La usa la app iOS para leer el menú (carnes, productos y platillos), activar o desactivar carnes y productos, registrar pedidos, cambiar su estado y consultar las ventas del día. Está hecha en Java 21 con Jakarta REST (Jersey 4.0.3) sobre Tomcat 11 y guarda los datos en PostgreSQL. El código está en `backend-netbeans/src/main/java/org/lasalle/tacocontrol/`.

## 1. URL base

| Dónde | URL base |
| --- | --- |
| Nube (Railway) | `https://api-production-665e5e4a.up.railway.app` |
| Local, NetBeans (Tomcat de la PC) | `http://localhost:8080/tacocontrol` |
| Local, Docker (`bash pruebas/local.sh api`, ver `README.md`) | `http://localhost:18080` |

- Las rutas son las mismas después de la URL base, y las respuestas son idénticas: las tres corren el mismo código (en la nube y en Docker, con el mismo Dockerfile).
- La API no tiene autenticación. Es un proyecto escolar y la base solo tiene datos ficticios.

## 2. Sobre los ejemplos

- **Todas las salidas que se muestran son reales.** Se obtuvieron el 26 de noviembre de 2026:
  - Las consultas que no cambian nada (`/health`, carnes, productos, platillos, errores de id y de ruta) se corrieron contra la nube y dieron lo mismo que en la API local.
  - Todo lo que crea o cambia algo (`POST` y `PATCH`), y las consultas de pedidos y ventas, se corrió contra la API local en Docker (`http://localhost:18080`) con la base recién creada, para no cambiar el menú de la nube ni llenarla de pedidos de prueba.
- Los ids de los artículos y las fechas cambian en cada corrida.
- Los comandos son para bash: Git Bash en Windows o la Terminal de la Mac. Para correrlos en otro lugar, cambia la URL base.
- `curl -s` muestra solo el cuerpo. Para ver también el código HTTP, agrega `-i` (encabezados) o `-w '\n%{http_code}\n'` (solo el código).
- **Sin acentos en Git Bash:** `curl` en Git Bash para Windows manda los acentos de `-d` en la página de códigos de Windows y no en UTF-8. Por eso los ejemplos usan nombres como `"Mesa 3"`. La app sí manda UTF-8 y los acentos se guardan bien.
- **Si corres los ejemplos de escritura contra la nube**, el pedido queda guardado allá. Los ids de ejemplo empiezan con `00000000-0000-4000-8000-`, así que `backend-netbeans/sql/03_limpiar_pruebas.sql` los borra (`README_DEPLOY.md`, sección 4, "Limpieza de los pedidos de prueba"). Si desactivas una carne o un producto, vuelve a activarlo con el mismo `PATCH` y `true`.

## 3. Formato común

- **JSON en camelCase**, en las peticiones y en las respuestas. `POST` y `PATCH` piden el encabezado `Content-Type: application/json`.
- **Dinero en centavos**, como entero: `1800` son $18.00 MXN. Así no hay errores de redondeo.
- **Fechas** en ISO-8601 con desplazamiento, en la zona del negocio (`America/Mexico_City`) y sin fracciones de segundo: `"2026-11-26T20:29:25-06:00"`.
- **Ids:** UUID en su forma canónica de 36 caracteres. Los de carnes, productos y platillos son fijos (`sql/02_seed.sql`); el id de un pedido lo genera la app.
- **Errores:** `{"error":"mensaje en español"}`, con el código HTTP que corresponde. Excepciones: `/health`, que con la base caída responde `{"status":"error","database":"error"}`, y los errores poco comunes que genera Jersey, como el `406`, que conservan su mensaje en inglés.

## 4. Códigos de respuesta

| Código | Cuándo |
| --- | --- |
| `200 OK` | Consulta correcta, carne o producto activado o desactivado, cambio de estado, o un pedido reenviado con el mismo id y el mismo contenido. |
| `201 Created` | Pedido nuevo registrado. |
| `400 Bad Request` | Id que no es UUID, `isActive` o `status` inválidos, JSON inválido o un pedido que no cumple las reglas. |
| `404 Not Found` | La carne, el producto, el pedido o la ruta no existen. |
| `405 Method Not Allowed` | La ruta existe pero no acepta ese método, por ejemplo `DELETE`, o `GET /api/meats/{id}`. |
| `406 Not Acceptable` | El cliente pide un formato que no es JSON, por ejemplo `Accept: text/plain`. Lo genera Jersey y el mensaje queda en inglés: `{"error":"HTTP 406 Not Acceptable"}`. La app no lo provoca. |
| `409 Conflict` | Ya existe un pedido con ese id y otro contenido. |
| `415 Unsupported Media Type` | `POST` o `PATCH` sin `Content-Type: application/json`. |
| `500 Internal Server Error` | Falló la base de datos. El mensaje es genérico y el detalle queda en el log del servidor. |
| `503 Service Unavailable` | Solo en `/health`: la base de datos no responde. |

## 5. Resumen de endpoints

| Método | Ruta | Qué hace | Códigos |
| --- | --- | --- | --- |
| `GET` | `/health` | Revisa que la API y la base respondan | 200, 503 |
| `GET` | `/api/meats` | Lista todas las carnes, activas e inactivas | 200, 500 |
| `PATCH` | `/api/meats/{id}` | Activa o desactiva una carne | 200, 400, 404, 415, 500 |
| `GET` | `/api/products` | Lista todos los productos, activos e inactivos | 200, 500 |
| `PATCH` | `/api/products/{id}` | Activa o desactiva un producto | 200, 400, 404, 415, 500 |
| `GET` | `/api/dishes` | Lista los 15 platillos con su precio | 200, 500 |
| `GET` | `/api/orders` | Lista los pedidos; filtro opcional `?status=` | 200, 400, 500 |
| `GET` | `/api/orders/{id}` | Un pedido con sus artículos | 200, 400, 404, 500 |
| `POST` | `/api/orders` | Registra un pedido; el servidor calcula los totales | 201, 200, 400, 409, 415, 500 |
| `PATCH` | `/api/orders/{id}/status` | Cambia el estado de un pedido | 200, 400, 404, 415, 500 |
| `GET` | `/api/sales/today` | Pedidos entregados hoy y total vendido | 200, 500 |

Cualquier otra ruta da `404 {"error":"Ruta no encontrada"}`.

## 6. Modelos

El menú tiene 3 carnes y 5 productos. Cada combinación de producto y carne es un **platillo** con su propio precio: 5 × 3 = 15 platillos. Un pedido guarda platillos.

**Carne** (`/api/meats`) y **Producto** (`/api/products`)

| Campo | Tipo | Nota |
| --- | --- | --- |
| `id` | UUID | Fijo desde las semillas, igual en local y en la nube. |
| `name` | texto | Carne: Pastor, Bistec, Suadero. Producto, en singular: Taco, Volcán, Quesadilla, Gringa, Torta. |
| `isActive` | booleano | Si es `false`, sus platillos no se pueden pedir. Se cambia con `PATCH`. |

**Platillo** (`/api/dishes`)

| Campo | Tipo | Nota |
| --- | --- | --- |
| `id` | UUID | Fijo desde las semillas. |
| `productId` | UUID | El producto (Taco, Torta, …). |
| `meatId` | UUID | La carne (Pastor, Bistec o Suadero). |
| `name` | texto | Producto + " de " + carne en minúsculas: "Taco de pastor", "Volcán de suadero". Lo arma el servidor. |
| `priceCents` | entero | Precio vigente en centavos. |

Un platillo está **disponible** si su carne **y** su producto están activos. La disponibilidad no viaja en `/api/dishes`: la app la calcula con las carnes y los productos que tiene guardados, así también funciona sin conexión.

Precios de las semillas:

| Producto | Pastor | Bistec | Suadero |
| --- | --- | --- | --- |
| Taco | $18.00 | $22.00 | $20.00 |
| Volcán | $30.00 | $34.00 | $32.00 |
| Quesadilla | $35.00 | $40.00 | $38.00 |
| Gringa | $45.00 | $50.00 | $48.00 |
| Torta | $60.00 | $65.00 | $62.00 |

**Pedido**

| Campo | Tipo | Nota |
| --- | --- | --- |
| `id` | UUID | Lo genera la app y no cambia aunque se reintente el envío. |
| `customerName` | texto o `null` | Opcional, sin espacios a los lados, máximo 60 caracteres. Vacío se guarda como `null`. |
| `status` | texto | `pending` (pendiente) o `delivered` (entregado). |
| `totalCents` | entero | Suma de las líneas. Lo calcula el servidor. |
| `createdAt` | fecha | Cuándo se registró. |
| `deliveredAt` | fecha o `null` | Cuándo se entregó; `null` mientras está pendiente. |
| `items` | arreglo | Los artículos, ordenados por nombre de platillo. |

**Artículo de un pedido** (`items`)

| Campo | Tipo | Nota |
| --- | --- | --- |
| `id` | UUID | Lo genera el servidor. |
| `dishId` | UUID | El platillo pedido. |
| `dishName` | texto | Nombre del platillo al momento del pedido. |
| `unitPriceCents` | entero | Precio al momento del pedido. Si después cambia el precio o se desactiva la carne o el producto, el pedido no cambia. |
| `quantity` | entero | De 1 a 99. |
| `lineTotalCents` | entero | `unitPriceCents × quantity`. |

**Ventas del día:** `date` (fecha de hoy en la zona del negocio), `timeZone`, `deliveredOrders` (cuántos pedidos se entregaron hoy) y `totalCents` (suma de sus totales).

## 7. Endpoints

### `GET /health`

Hace un `SELECT 1` en la base.

```bash
curl -s https://api-production-665e5e4a.up.railway.app/health
```

Respuesta `200`:

```json
{"status":"ok","database":"ok"}
```

Si la base no responde, `503` con `{"status":"error","database":"error"}`.

### `GET /api/meats`

Todas las carnes, activas e inactivas, ordenadas por nombre.

```bash
curl -s https://api-production-665e5e4a.up.railway.app/api/meats
```

Respuesta `200`:

```json
[{"id":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b02","name":"Bistec","isActive":true},{"id":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b01","name":"Pastor","isActive":true},{"id":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b03","name":"Suadero","isActive":true}]
```

### `GET /api/products`

Todos los productos, activos e inactivos, ordenados por nombre.

```bash
curl -s https://api-production-665e5e4a.up.railway.app/api/products
```

Respuesta `200`:

```json
[{"id":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c04","name":"Gringa","isActive":true},{"id":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c03","name":"Quesadilla","isActive":true},{"id":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c01","name":"Taco","isActive":true},{"id":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c05","name":"Torta","isActive":true},{"id":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c02","name":"Volcán","isActive":true}]
```

### `GET /api/dishes`

Los 15 platillos, ordenados por producto y luego por carne.

```bash
curl -s https://api-production-665e5e4a.up.railway.app/api/dishes
```

Respuesta `200`:

```json
[{"id":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d11","productId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c04","meatId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b02","name":"Gringa de bistec","priceCents":5000},{"id":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d10","productId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c04","meatId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b01","name":"Gringa de pastor","priceCents":4500},{"id":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d12","productId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c04","meatId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b03","name":"Gringa de suadero","priceCents":4800},{"id":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d08","productId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c03","meatId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b02","name":"Quesadilla de bistec","priceCents":4000},{"id":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d07","productId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c03","meatId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b01","name":"Quesadilla de pastor","priceCents":3500},{"id":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d09","productId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c03","meatId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b03","name":"Quesadilla de suadero","priceCents":3800},{"id":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d02","productId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c01","meatId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b02","name":"Taco de bistec","priceCents":2200},{"id":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d01","productId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c01","meatId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b01","name":"Taco de pastor","priceCents":1800},{"id":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d03","productId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c01","meatId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b03","name":"Taco de suadero","priceCents":2000},{"id":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d14","productId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c05","meatId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b02","name":"Torta de bistec","priceCents":6500},{"id":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d13","productId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c05","meatId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b01","name":"Torta de pastor","priceCents":6000},{"id":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d15","productId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c05","meatId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b03","name":"Torta de suadero","priceCents":6200},{"id":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d05","productId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c02","meatId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b02","name":"Volcán de bistec","priceCents":3400},{"id":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d04","productId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c02","meatId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b01","name":"Volcán de pastor","priceCents":3000},{"id":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d06","productId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c02","meatId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b03","name":"Volcán de suadero","priceCents":3200}]
```

### `PATCH /api/meats/{id}` y `PATCH /api/products/{id}`

Activa o desactiva una carne o un producto. Cuerpo: `{"isActive": false}` o `{"isActive": true}`. Responde con la carne o el producto actualizado. Desactivar no borra nada: los platillos siguen en `/api/dishes` y los pedidos anteriores no cambian, pero ya no se pueden pedir.

Desactivar Suadero:

```bash
curl -s -X PATCH http://localhost:18080/api/meats/0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b03 \
  -H 'Content-Type: application/json' -d '{"isActive":false}'
```

Respuesta `200`:

```json
{"id":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b03","name":"Suadero","isActive":false}
```

Desde ahí, `GET /api/meats` lo muestra con `"isActive":false`, y un pedido con "Taco de suadero" (`…5d03`) da `400 {"error":"Platillo no disponible: 0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d03"}`. Con `{"isActive":true}` vuelve a `"isActive":true` y se puede pedir otra vez.

Lo mismo con un producto, por ejemplo Volcán:

```bash
curl -s -X PATCH http://localhost:18080/api/products/0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c02 \
  -H 'Content-Type: application/json' -d '{"isActive":false}'
```

```json
{"id":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c02","name":"Volcán","isActive":false}
```

Mientras está inactivo, un pedido con "Volcán de pastor" (`…5d04`) da `400 {"error":"Platillo no disponible: 0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d04"}`.

El cuerpo se lee como objeto JSON y exige `isActive` booleano. Un cuerpo vacío o con otro valor da `400` y nunca desactiva nada.

Errores (en carnes; en productos son iguales, salvo el mensaje del `404`):

| Petición | Respuesta |
| --- | --- |
| `PATCH /api/meats/abc` | `400 {"error":"id inválido"}` |
| Cuerpo `{}` | `400 {"error":"isActive debe ser true o false"}` |
| Cuerpo `{"isActive":"no"}` | `400 {"error":"isActive debe ser true o false"}` |
| Cuerpo `null` | `400 {"error":"isActive debe ser true o false"}` |
| `PATCH /api/meats/0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b99` | `404 {"error":"Carne no encontrada"}` |
| `PATCH /api/products/0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c99` | `404 {"error":"Producto no encontrado"}` |
| Sin `Content-Type: application/json` | `415 {"error":"Tipo de contenido no soportado: usa application/json"}` |
| `GET /api/meats/{id}` o `GET /api/products/{id}` (en la nube) | `405 {"error":"Método no permitido"}`; solo existe el `PATCH` |

### `POST /api/orders`

Registra un pedido. La app manda el id, el cliente (opcional) y los artículos: qué platillo y cuántos. **El servidor no recibe precios ni totales:** revisa que cada platillo esté disponible, lee su nombre y su precio vigente, calcula cada línea y el total, y guarda el pedido con sus artículos en una sola transacción. El pedido nuevo queda `pending`.

Cuerpo (2 × Taco de pastor y 1 × Torta de bistec):

```json
{"id":"00000000-0000-4000-8000-000000000001","customerName":"Mesa 3","items":[{"dishId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d01","quantity":2},{"dishId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d14","quantity":1}]}
```

```bash
curl -s -X POST http://localhost:18080/api/orders \
  -H 'Content-Type: application/json' \
  -d '{"id":"00000000-0000-4000-8000-000000000001","customerName":"Mesa 3","items":[{"dishId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d01","quantity":2},{"dishId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d14","quantity":1}]}'
```

Respuesta `201` (con formato para leerla; la API responde en una sola línea):

```json
{
  "id": "00000000-0000-4000-8000-000000000001",
  "customerName": "Mesa 3",
  "status": "pending",
  "totalCents": 10100,
  "createdAt": "2026-11-26T20:29:25-06:00",
  "deliveredAt": null,
  "items": [
    {
      "id": "41c8c8f2-a19a-4d19-a371-8c4b16b37912",
      "dishId": "0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d01",
      "dishName": "Taco de pastor",
      "unitPriceCents": 1800,
      "quantity": 2,
      "lineTotalCents": 3600
    },
    {
      "id": "74cc004c-bd0b-4b56-aaf1-c5d07318c95b",
      "dishId": "0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d14",
      "dishName": "Torta de bistec",
      "unitPriceCents": 6500,
      "quantity": 1,
      "lineTotalCents": 6500
    }
  ]
}
```

2 × Taco de pastor ($18.00) + 1 × Torta de bistec ($65.00) = $101.00, es decir `10100`.

**Reintentos sin duplicados.** Si la conexión falla después de enviar, la app reenvía el mismo pedido con el mismo id. El servidor compara el cliente y el par platillo–cantidad de cada artículo:

- **Mismo contenido:** `200` con el pedido ya guardado (la misma respuesta de arriba, con los mismos ids y fechas). No se crea otro.
- **Contenido distinto**, por ejemplo el mismo id con `{"dishId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d01","quantity":3}` como único artículo: `409 {"error":"Ya existe un pedido con ese id y contenido distinto"}`.
- Si dos envíos con el mismo id llegan al mismo tiempo, el segundo choca con la llave primaria. El servidor lo detecta, relee el pedido y aplica la misma comparación.

**Errores de validación (`400`).** Se mandan igual que el ejemplo, cambiando el cuerpo. El id `00000000-0000-4000-8000-000000000002` no existe; `D1` es `0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d01` (Taco de pastor):

| Cuerpo enviado | Respuesta `400` |
| --- | --- |
| `{"id":` (JSON cortado) | `{"error":"El cuerpo debe ser un JSON válido"}` |
| `{"items":[{"dishId":"D1","quantity":1}]}` (sin `id`) | `{"error":"id es obligatorio y debe ser un UUID"}` |
| `{"id":"…0002","items":[]}` | `{"error":"El pedido debe tener al menos un artículo"}` |
| `{"id":"…0002","items":[{"dishId":"D1","quantity":0}]}` | `{"error":"quantity debe estar entre 1 y 99"}` |
| `{"id":"…0002","items":[{"dishId":"abc","quantity":1}]}` | `{"error":"dishId inválido: abc"}` |
| `{"id":"…0002","items":[{"productId":"D1","quantity":1}]}` (campo de la versión anterior) | `{"error":"dishId inválido: null"}` |
| `{"id":"…0002","items":[{"dishId":"D1","quantity":1},{"dishId":"D1","quantity":2}]}` | `{"error":"Platillo repetido en el pedido: 0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d01"}` |
| `{"id":"…0002","items":[{"dishId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d99","quantity":1}]}` | `{"error":"Platillo no disponible: 0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d99"}` |
| Un platillo cuya carne o producto está inactivo (ver el `PATCH`) | `{"error":"Platillo no disponible: <id del platillo>"}` |
| `{"id":"…0002","customerName":"<61 letras x>","items":[{"dishId":"D1","quantity":1}]}` | `{"error":"customerName no puede exceder 60 caracteres"}` |
| `{"id":"…0002","customerName":"Mesa\u00003","items":[{"dishId":"D1","quantity":1}]}` (carácter nulo) | `{"error":"customerName contiene un carácter no permitido"}` |

Un platillo que no existe y uno con su carne o su producto inactivo dan el mismo mensaje, `Platillo no disponible: <id>` (`OrderRules.java`).

**Sin `Content-Type` (`415`).** Si se omite `-H 'Content-Type: application/json'`, `curl` manda el cuerpo como formulario:

```bash
curl -s -X POST http://localhost:18080/api/orders \
  -d '{"id":"00000000-0000-4000-8000-000000000002","items":[{"dishId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d01","quantity":1}]}'
```

```json
{"error":"Tipo de contenido no soportado: usa application/json"}
```

### `GET /api/orders`

Todos los pedidos con sus artículos, del más nuevo al más viejo. El parámetro `status` es opcional: `pending` o `delivered`.

```bash
curl -s http://localhost:18080/api/orders
curl -s "http://localhost:18080/api/orders?status=pending"
```

Respuesta `200` de las dos, con la base que solo tenía el pedido del ejemplo anterior:

```json
[{"id":"00000000-0000-4000-8000-000000000001","customerName":"Mesa 3","status":"pending","totalCents":10100,"createdAt":"2026-11-26T20:29:25-06:00","deliveredAt":null,"items":[{"id":"41c8c8f2-a19a-4d19-a371-8c4b16b37912","dishId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d01","dishName":"Taco de pastor","unitPriceCents":1800,"quantity":2,"lineTotalCents":3600},{"id":"74cc004c-bd0b-4b56-aaf1-c5d07318c95b","dishId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d14","dishName":"Torta de bistec","unitPriceCents":6500,"quantity":1,"lineTotalCents":6500}]}]
```

Sin pedidos, la respuesta es `[]`. Con `?status=listo`: `400 {"error":"status debe ser pending o delivered"}`.

### `GET /api/orders/{id}`

Un pedido con sus artículos.

```bash
curl -s http://localhost:18080/api/orders/00000000-0000-4000-8000-000000000001
```

Respuesta `200`: el mismo pedido del `POST`, en una línea:

```json
{"id":"00000000-0000-4000-8000-000000000001","customerName":"Mesa 3","status":"pending","totalCents":10100,"createdAt":"2026-11-26T20:29:25-06:00","deliveredAt":null,"items":[{"id":"41c8c8f2-a19a-4d19-a371-8c4b16b37912","dishId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d01","dishName":"Taco de pastor","unitPriceCents":1800,"quantity":2,"lineTotalCents":3600},{"id":"74cc004c-bd0b-4b56-aaf1-c5d07318c95b","dishId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d14","dishName":"Torta de bistec","unitPriceCents":6500,"quantity":1,"lineTotalCents":6500}]}
```

Errores (corridos en la nube):

| Petición | Respuesta |
| --- | --- |
| `GET /api/orders/123` | `400 {"error":"id inválido"}` |
| `GET /api/orders/00000000-0000-4000-8000-0000000000ff` | `404 {"error":"Pedido no encontrado"}` |

### `PATCH /api/orders/{id}/status`

Cambia el estado. Cuerpo: `{"status":"delivered"}` o `{"status":"pending"}`.

- **A `delivered`:** guarda la hora de entrega en `deliveredAt`. Si el pedido ya estaba entregado, no cambia nada y conserva su hora, así que no se cuenta dos veces en las ventas.
- **A `pending`:** `deliveredAt` vuelve a `null` y el pedido sale de las ventas del día.

```bash
curl -s -X PATCH http://localhost:18080/api/orders/00000000-0000-4000-8000-000000000001/status \
  -H 'Content-Type: application/json' -d '{"status":"delivered"}'
```

Respuesta `200`, con el pedido actualizado. Repetir la misma petición dio exactamente esta respuesta, con la misma `deliveredAt`:

```json
{"id":"00000000-0000-4000-8000-000000000001","customerName":"Mesa 3","status":"delivered","totalCents":10100,"createdAt":"2026-11-26T20:29:25-06:00","deliveredAt":"2026-11-26T20:29:27-06:00","items":[{"id":"41c8c8f2-a19a-4d19-a371-8c4b16b37912","dishId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d01","dishName":"Taco de pastor","unitPriceCents":1800,"quantity":2,"lineTotalCents":3600},{"id":"74cc004c-bd0b-4b56-aaf1-c5d07318c95b","dishId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d14","dishName":"Torta de bistec","unitPriceCents":6500,"quantity":1,"lineTotalCents":6500}]}
```

Errores:

| Petición | Respuesta |
| --- | --- |
| Cuerpo `{"status":"listo"}` | `400 {"error":"status debe ser pending o delivered"}` |
| Id que no es UUID, por ejemplo `/api/orders/123/status` | `400 {"error":"id inválido"}` |
| `/api/orders/00000000-0000-4000-8000-0000000000ff/status` | `404 {"error":"Pedido no encontrado"}` |
| Sin `Content-Type: application/json` | `415 {"error":"Tipo de contenido no soportado: usa application/json"}` |

Después de entregarlo, `GET /api/orders?status=delivered` devuelve ese pedido con `"status":"delivered"` y su `deliveredAt`.

### `GET /api/sales/today`

Cuenta los pedidos **entregados** cuya `deliveredAt` cae en el día de hoy (desde las 00:00 de hoy hasta antes de las 00:00 de mañana, en `America/Mexico_City`) y suma sus totales. Los pendientes no cuentan.

```bash
curl -s http://localhost:18080/api/sales/today
```

Respuesta `200`, justo después de entregar el pedido del ejemplo:

```json
{"date":"2026-11-26","timeZone":"America/Mexico_City","deliveredOrders":1,"totalCents":10100}
```

Al regresar ese pedido a `pending`, la misma consulta dio `{"date":"2026-11-26","timeZone":"America/Mexico_City","deliveredOrders":0,"totalCents":0}`.

## 8. Errores generales

**Ruta, método o formato no válidos:**

```bash
curl -s https://api-production-665e5e4a.up.railway.app/api/nada
# {"error":"Ruta no encontrada"}            (404)
curl -s -X DELETE http://localhost:18080/api/orders/00000000-0000-4000-8000-000000000001
# {"error":"Método no permitido"}           (405)
curl -s -H 'Accept: text/plain' https://api-production-665e5e4a.up.railway.app/api/meats
# {"error":"HTTP 406 Not Acceptable"}       (406)
```

**Fallas de la base de datos (`500`, y `503` en `/health`).** Estos mensajes salen del código (`backend-netbeans/src/main/java/org/lasalle/tacocontrol/rest/`). No se provocaron para esta guía, porque habría que apagar la base:

| Endpoint | Respuesta |
| --- | --- |
| `GET /api/meats` | `{"error":"No se pudieron consultar las carnes"}` |
| `PATCH /api/meats/{id}` | `{"error":"No se pudo cambiar la carne"}` |
| `GET /api/products` | `{"error":"No se pudieron consultar los productos"}` |
| `PATCH /api/products/{id}` | `{"error":"No se pudo cambiar el producto"}` |
| `GET /api/dishes` | `{"error":"No se pudieron consultar los platillos"}` |
| `GET /api/orders`, `GET /api/orders/{id}` | `{"error":"No se pudieron consultar los pedidos"}` |
| `POST /api/orders` | `{"error":"No se pudo registrar el pedido"}` |
| `PATCH /api/orders/{id}/status` | `{"error":"No se pudo cambiar el estado del pedido"}` |
| `GET /api/sales/today` | `{"error":"No se pudieron consultar las ventas"}` |
| `GET /health` | `503 {"status":"error","database":"error"}` |

## 9. Pruebas automáticas

- `backend-netbeans/pruebas/probar_api.py`: 25 pruebas de los endpoints, con Python y solo su biblioteca estándar. Se corre con la URL base, por ejemplo `python pruebas/probar_api.py http://localhost:18080`. Las que desactivan una carne o un producto lo vuelven a activar al terminar. Deja pedidos "Prueba automática" que se borran con `sql/03_limpiar_pruebas.sql`.
- JUnit: 18 pruebas sin base de datos (`mvn -q test`): 15 de las reglas de los pedidos con platillos (`OrderRulesTest`) y 3 del cálculo del día en la zona del negocio (`BusinessTimeTest`).

Los pasos están en `README.md` (sección 7).
