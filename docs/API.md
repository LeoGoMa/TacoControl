# TacoControl — Documentación de la API

API REST de TacoControl. La usa la app iOS para leer el menú, registrar pedidos, cambiar su estado y consultar las ventas del día. Está hecha en Java 21 con Jakarta REST (Jersey 4.0.3) sobre Tomcat 11 y guarda los datos en PostgreSQL. El código está en `backend-netbeans/src/main/java/org/lasalle/tacocontrol/`.

## 1. URL base

| Dónde | URL base |
| --- | --- |
| Nube (Railway) | `https://api-production-665e5e4a.up.railway.app` |
| Local, NetBeans (Tomcat de la PC) | `http://localhost:8080/tacocontrol` |
| Local, Docker (`bash pruebas/local.sh api`, ver `README.md`) | `http://localhost:18080` |

- Las rutas son las mismas después de la URL base, y las respuestas son idénticas: las tres corren el mismo código (en la nube y en Docker, con el mismo Dockerfile).
- La API no tiene autenticación. Es un proyecto escolar y la base solo tiene datos ficticios.

## 2. Sobre los ejemplos

- **Todas las salidas que se muestran son reales.** Se obtuvieron el 24 de noviembre de 2026:
  - Las consultas que no dependen de los pedidos guardados (`/health`, productos, errores de id y de ruta) se corrieron contra la nube y contra la API local, y dieron exactamente lo mismo.
  - Lo que crea o cambia pedidos, y las consultas de pedidos y ventas, se corrió contra la API local en Docker (`http://localhost:18080`), para no llenar la base de la nube con pedidos de prueba.
- Los ids de los artículos y las fechas cambian en cada corrida.
- Los comandos son para bash: Git Bash en Windows o la Terminal de la Mac.
- `curl -s` muestra solo el cuerpo. Para ver también el código HTTP, agrega `-i` (encabezados) o `-w '\n%{http_code}\n'` (solo el código).
- **Sin acentos en Git Bash:** `curl` en Git Bash para Windows manda los acentos de `-d` en la página de códigos de Windows y no en UTF-8. Por eso los ejemplos usan nombres como `"Mesa 3"`. La app sí manda UTF-8 y los acentos se guardan bien.
- **Si corres los ejemplos de escritura contra la nube**, el pedido queda guardado allá. Los ids de ejemplo empiezan con `00000000-0000-4000-8000-`, así que `backend-netbeans/sql/03_limpiar_pruebas.sql` los borra (`README_DEPLOY.md`, sección 4, "Limpieza de los pedidos de prueba").

## 3. Formato común

- **JSON en camelCase**, en las peticiones y en las respuestas. `POST` y `PATCH` piden el encabezado `Content-Type: application/json`.
- **Dinero en centavos**, como entero: `1800` son $18.00 MXN. Así no hay errores de redondeo.
- **Fechas** en ISO-8601 con desplazamiento, en la zona del negocio (`America/Mexico_City`) y sin fracciones de segundo: `"2026-11-24T16:14:43-06:00"`.
- **Ids:** UUID en su forma canónica de 36 caracteres. El id de un pedido lo genera la app.
- **Errores:** `{"error":"mensaje en español"}`, con el código HTTP que corresponde. Excepciones: `/health`, que con la base caída responde `{"status":"error","database":"error"}`, y los errores poco comunes que genera Jersey, como el `406`, que conservan su mensaje en inglés.

## 4. Códigos de respuesta

| Código | Cuándo |
| --- | --- |
| `200 OK` | Consulta correcta, cambio de estado, o un pedido reenviado con el mismo id y el mismo contenido. |
| `201 Created` | Pedido nuevo registrado. |
| `400 Bad Request` | Id que no es UUID, `status` inválido, JSON inválido o un pedido que no cumple las reglas. |
| `404 Not Found` | El producto, el pedido o la ruta no existen. |
| `405 Method Not Allowed` | La ruta existe pero no acepta ese método, por ejemplo `DELETE`. |
| `406 Not Acceptable` | El cliente pide un formato que no es JSON, por ejemplo `Accept: text/plain`. Lo genera Jersey y el mensaje queda en inglés: `{"error":"HTTP 406 Not Acceptable"}`. La app no lo provoca. |
| `409 Conflict` | Ya existe un pedido con ese id y otro contenido. |
| `415 Unsupported Media Type` | `POST` o `PATCH` sin `Content-Type: application/json`. |
| `500 Internal Server Error` | Falló la base de datos. El mensaje es genérico y el detalle queda en el log del servidor. |
| `503 Service Unavailable` | Solo en `/health`: la base de datos no responde. |

## 5. Resumen de endpoints

| Método | Ruta | Qué hace | Códigos |
| --- | --- | --- | --- |
| `GET` | `/health` | Revisa que la API y la base respondan | 200, 503 |
| `GET` | `/api/products` | Lista los productos activos | 200, 500 |
| `GET` | `/api/products/{id}` | Un producto | 200, 400, 404, 500 |
| `GET` | `/api/orders` | Lista los pedidos; filtro opcional `?status=` | 200, 400, 500 |
| `GET` | `/api/orders/{id}` | Un pedido con sus artículos | 200, 400, 404, 500 |
| `POST` | `/api/orders` | Registra un pedido; el servidor calcula los totales | 201, 200, 400, 409, 415, 500 |
| `PATCH` | `/api/orders/{id}/status` | Cambia el estado de un pedido | 200, 400, 404, 415, 500 |
| `GET` | `/api/sales/today` | Pedidos entregados hoy y total vendido | 200, 500 |

Cualquier otra ruta da `404 {"error":"Ruta no encontrada"}`.

## 6. Modelos

**Producto**

| Campo | Tipo | Nota |
| --- | --- | --- |
| `id` | UUID | Fijo desde las semillas (`sql/02_seed.sql`), igual en local y en la nube. |
| `name` | texto | Máximo 60 caracteres. |
| `priceCents` | entero | Precio vigente en centavos. |
| `isActive` | booleano | Los inactivos no salen en la lista ni se pueden pedir. |

**Pedido**

| Campo | Tipo | Nota |
| --- | --- | --- |
| `id` | UUID | Lo genera la app y no cambia aunque se reintente el envío. |
| `customerName` | texto o `null` | Opcional, sin espacios a los lados, máximo 60 caracteres. Vacío se guarda como `null`. |
| `status` | texto | `pending` (pendiente) o `delivered` (entregado). |
| `totalCents` | entero | Suma de las líneas. Lo calcula el servidor. |
| `createdAt` | fecha | Cuándo se registró. |
| `deliveredAt` | fecha o `null` | Cuándo se entregó; `null` mientras está pendiente. |
| `items` | arreglo | Los artículos, ordenados por nombre de producto. |

**Artículo de un pedido** (`items`)

| Campo | Tipo | Nota |
| --- | --- | --- |
| `id` | UUID | Lo genera el servidor. |
| `productId` | UUID | El producto pedido. |
| `productName` | texto | Nombre del producto al momento del pedido. |
| `unitPriceCents` | entero | Precio al momento del pedido. Si después cambia el precio, el pedido no cambia. |
| `quantity` | entero | De 1 a 99. |
| `lineTotalCents` | entero | `unitPriceCents × quantity`. |

**Ventas del día:** `date` (fecha de hoy en la zona del negocio), `timeZone`, `deliveredOrders` (cuántos pedidos se entregaron hoy) y `totalCents` (suma de sus totales).

## 7. Endpoints

### `GET /health`

Hace un `SELECT 1` en la base.

```bash
# Local (NetBeans)
curl -s http://localhost:8080/tacocontrol/health
# Nube
curl -s https://api-production-665e5e4a.up.railway.app/health
```

Respuesta `200`:

```json
{"status":"ok","database":"ok"}
```

Si la base no responde, `503` con `{"status":"error","database":"error"}`.

### `GET /api/products`

Productos activos, ordenados por nombre.

```bash
# Local (NetBeans)
curl -s http://localhost:8080/tacocontrol/api/products
# Nube
curl -s https://api-production-665e5e4a.up.railway.app/api/products
```

Respuesta `200`:

```json
[{"id":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b02","name":"Bistec","priceCents":2200,"isActive":true},{"id":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b01","name":"Pastor","priceCents":1800,"isActive":true},{"id":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b03","name":"Suadero","priceCents":2000,"isActive":true}]
```

### `GET /api/products/{id}`

Un producto, aunque esté inactivo.

```bash
# Local (NetBeans)
curl -s http://localhost:8080/tacocontrol/api/products/0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b01
# Nube
curl -s https://api-production-665e5e4a.up.railway.app/api/products/0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b01
```

Respuesta `200`:

```json
{"id":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b01","name":"Pastor","priceCents":1800,"isActive":true}
```

Errores:

| Petición | Respuesta |
| --- | --- |
| `GET /api/products/abc` | `400 {"error":"id inválido"}` |
| `GET /api/products/0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b99` | `404 {"error":"Producto no encontrado"}` |

### `POST /api/orders`

Registra un pedido. La app manda el id, el cliente (opcional) y los artículos. **El servidor no recibe precios ni totales:** lee los precios vigentes de la base, calcula cada línea y el total, y guarda el pedido con sus artículos en una sola transacción. El pedido nuevo queda `pending`.

Cuerpo:

```json
{"id":"00000000-0000-4000-8000-000000000001","customerName":"Mesa 3","items":[{"productId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b01","quantity":2},{"productId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b02","quantity":1}]}
```

```bash
# Local (NetBeans)
curl -s -X POST http://localhost:8080/tacocontrol/api/orders \
  -H 'Content-Type: application/json' \
  -d '{"id":"00000000-0000-4000-8000-000000000001","customerName":"Mesa 3","items":[{"productId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b01","quantity":2},{"productId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b02","quantity":1}]}'
# Nube
curl -s -X POST https://api-production-665e5e4a.up.railway.app/api/orders \
  -H 'Content-Type: application/json' \
  -d '{"id":"00000000-0000-4000-8000-000000000001","customerName":"Mesa 3","items":[{"productId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b01","quantity":2},{"productId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b02","quantity":1}]}'
```

Respuesta `201` (con formato para leerla; la API responde en una sola línea):

```json
{
  "id": "00000000-0000-4000-8000-000000000001",
  "customerName": "Mesa 3",
  "status": "pending",
  "totalCents": 5800,
  "createdAt": "2026-11-24T16:14:43-06:00",
  "deliveredAt": null,
  "items": [
    {
      "id": "4f1a9e68-5e36-4576-95ed-c988d8ab7da6",
      "productId": "0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b02",
      "productName": "Bistec",
      "unitPriceCents": 2200,
      "quantity": 1,
      "lineTotalCents": 2200
    },
    {
      "id": "facba5a2-fee3-4866-bc11-09eb46a91f64",
      "productId": "0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b01",
      "productName": "Pastor",
      "unitPriceCents": 1800,
      "quantity": 2,
      "lineTotalCents": 3600
    }
  ]
}
```

2 × Pastor ($18.00) + 1 × Bistec ($22.00) = $58.00, es decir `5800`.

**Reintentos sin duplicados.** Si la conexión falla después de enviar, la app reenvía el mismo pedido con el mismo id. El servidor compara el cliente y el par producto–cantidad de cada artículo:

- **Mismo contenido:** `200` con el pedido ya guardado (la misma respuesta de arriba, con los mismos ids y fechas). No se crea otro.
- **Contenido distinto**, por ejemplo el mismo id con `{"productId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b01","quantity":3}` como único artículo: `409 {"error":"Ya existe un pedido con ese id y contenido distinto"}`.
- Si dos envíos con el mismo id llegan al mismo tiempo, el segundo choca con la llave primaria. El servidor lo detecta, relee el pedido y aplica la misma comparación.

**Errores de validación (`400`).** Se mandan igual que el ejemplo, cambiando el cuerpo. El id `00000000-0000-4000-8000-000000000002` no existe; `P1` es `0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b01` (Pastor):

| Cuerpo enviado | Respuesta `400` |
| --- | --- |
| `{"id":` (JSON cortado) | `{"error":"El cuerpo debe ser un JSON válido"}` |
| `{"items":[{"productId":"P1","quantity":1}]}` (sin `id`) | `{"error":"id es obligatorio y debe ser un UUID"}` |
| `{"id":"…0002","items":[]}` | `{"error":"El pedido debe tener al menos un artículo"}` |
| `{"id":"…0002","items":[{"productId":"P1","quantity":0}]}` | `{"error":"quantity debe estar entre 1 y 99"}` |
| `{"id":"…0002","items":[{"productId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b99","quantity":1}]}` | `{"error":"Producto no disponible: 0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b99"}` |
| `{"id":"…0002","items":[{"productId":"P1","quantity":1},{"productId":"P1","quantity":2}]}` | `{"error":"Producto repetido en el pedido: 0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b01"}` |
| `{"id":"…0002","items":[{"productId":"abc","quantity":1}]}` | `{"error":"productId inválido: abc"}` |
| `{"id":"…0002","customerName":"<61 letras x>","items":[{"productId":"P1","quantity":1}]}` | `{"error":"customerName no puede exceder 60 caracteres"}` |
| `{"id":"…0002","customerName":"Mesa\u00003","items":[{"productId":"P1","quantity":1}]}` (carácter nulo) | `{"error":"customerName contiene un carácter no permitido"}` |

Un producto inactivo da el mismo mensaje que uno inexistente, `Producto no disponible: <id>` (`OrderRules.java`); las semillas no traen productos inactivos para probarlo.

**Sin `Content-Type` (`415`).** Si se omite `-H 'Content-Type: application/json'`, `curl` manda el cuerpo como formulario:

```bash
curl -s -X POST http://localhost:8080/tacocontrol/api/orders \
  -d '{"id":"00000000-0000-4000-8000-000000000002","items":[{"productId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b01","quantity":1}]}'
```

```json
{"error":"Tipo de contenido no soportado: usa application/json"}
```

### `GET /api/orders`

Todos los pedidos con sus artículos, del más nuevo al más viejo. El parámetro `status` es opcional: `pending` o `delivered`.

```bash
# Local (NetBeans)
curl -s http://localhost:8080/tacocontrol/api/orders
curl -s "http://localhost:8080/tacocontrol/api/orders?status=pending"
# Nube
curl -s https://api-production-665e5e4a.up.railway.app/api/orders
curl -s "https://api-production-665e5e4a.up.railway.app/api/orders?status=pending"
```

Respuesta `200` de las dos, con la base que solo tenía el pedido del ejemplo anterior:

```json
[{"id":"00000000-0000-4000-8000-000000000001","customerName":"Mesa 3","status":"pending","totalCents":5800,"createdAt":"2026-11-24T16:14:43-06:00","deliveredAt":null,"items":[{"id":"4f1a9e68-5e36-4576-95ed-c988d8ab7da6","productId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b02","productName":"Bistec","unitPriceCents":2200,"quantity":1,"lineTotalCents":2200},{"id":"facba5a2-fee3-4866-bc11-09eb46a91f64","productId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b01","productName":"Pastor","unitPriceCents":1800,"quantity":2,"lineTotalCents":3600}]}]
```

Sin pedidos, la respuesta es `[]`. Con `?status=listo`: `400 {"error":"status debe ser pending o delivered"}`.

### `GET /api/orders/{id}`

Un pedido con sus artículos.

```bash
# Local (NetBeans)
curl -s http://localhost:8080/tacocontrol/api/orders/00000000-0000-4000-8000-000000000001
# Nube
curl -s https://api-production-665e5e4a.up.railway.app/api/orders/00000000-0000-4000-8000-000000000001
```

Respuesta `200`: el mismo pedido del `POST`, en una línea:

```json
{"id":"00000000-0000-4000-8000-000000000001","customerName":"Mesa 3","status":"pending","totalCents":5800,"createdAt":"2026-11-24T16:14:43-06:00","deliveredAt":null,"items":[{"id":"4f1a9e68-5e36-4576-95ed-c988d8ab7da6","productId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b02","productName":"Bistec","unitPriceCents":2200,"quantity":1,"lineTotalCents":2200},{"id":"facba5a2-fee3-4866-bc11-09eb46a91f64","productId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b01","productName":"Pastor","unitPriceCents":1800,"quantity":2,"lineTotalCents":3600}]}
```

Errores:

| Petición | Respuesta |
| --- | --- |
| `GET /api/orders/123` | `400 {"error":"id inválido"}` |
| `GET /api/orders/00000000-0000-4000-8000-0000000000ff` | `404 {"error":"Pedido no encontrado"}` |

### `PATCH /api/orders/{id}/status`

Cambia el estado. Cuerpo: `{"status":"delivered"}` o `{"status":"pending"}`.

- **A `delivered`:** guarda la hora de entrega en `deliveredAt`. Si el pedido ya estaba entregado, no cambia nada y conserva su hora, así que no se cuenta dos veces en las ventas.
- **A `pending`:** `deliveredAt` vuelve a `null` y el pedido sale de las ventas del día.

```bash
# Local (NetBeans)
curl -s -X PATCH http://localhost:8080/tacocontrol/api/orders/00000000-0000-4000-8000-000000000001/status \
  -H 'Content-Type: application/json' -d '{"status":"delivered"}'
# Nube
curl -s -X PATCH https://api-production-665e5e4a.up.railway.app/api/orders/00000000-0000-4000-8000-000000000001/status \
  -H 'Content-Type: application/json' -d '{"status":"delivered"}'
```

Respuesta `200`, con el pedido actualizado. Repetir la misma petición da exactamente esta respuesta, con la misma `deliveredAt`:

```json
{"id":"00000000-0000-4000-8000-000000000001","customerName":"Mesa 3","status":"delivered","totalCents":5800,"createdAt":"2026-11-24T16:14:43-06:00","deliveredAt":"2026-11-24T16:14:45-06:00","items":[{"id":"4f1a9e68-5e36-4576-95ed-c988d8ab7da6","productId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b02","productName":"Bistec","unitPriceCents":2200,"quantity":1,"lineTotalCents":2200},{"id":"facba5a2-fee3-4866-bc11-09eb46a91f64","productId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b01","productName":"Pastor","unitPriceCents":1800,"quantity":2,"lineTotalCents":3600}]}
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
# Local (NetBeans)
curl -s http://localhost:8080/tacocontrol/api/sales/today
# Nube
curl -s https://api-production-665e5e4a.up.railway.app/api/sales/today
```

Respuesta `200`, justo después de entregar el pedido del ejemplo:

```json
{"date":"2026-11-24","timeZone":"America/Mexico_City","deliveredOrders":1,"totalCents":5800}
```

Al regresar ese pedido a `pending`, la misma consulta dio `{"date":"2026-11-24","timeZone":"America/Mexico_City","deliveredOrders":0,"totalCents":0}`.

## 8. Errores generales

**Ruta o método inexistentes:**

```bash
curl -s https://api-production-665e5e4a.up.railway.app/api/nada
# {"error":"Ruta no encontrada"}            (404)
curl -s -X DELETE http://localhost:8080/tacocontrol/api/orders/00000000-0000-4000-8000-000000000001
# {"error":"Método no permitido"}           (405)
```

**Fallas de la base de datos (`500`, y `503` en `/health`).** Estos mensajes salen del código (`backend-netbeans/src/main/java/org/lasalle/tacocontrol/rest/`). No se provocaron para esta guía, porque habría que apagar la base:

| Endpoint | Respuesta |
| --- | --- |
| `GET /api/products`, `GET /api/products/{id}` | `{"error":"No se pudieron consultar los productos"}` |
| `GET /api/orders`, `GET /api/orders/{id}` | `{"error":"No se pudieron consultar los pedidos"}` |
| `POST /api/orders` | `{"error":"No se pudo registrar el pedido"}` |
| `PATCH /api/orders/{id}/status` | `{"error":"No se pudo cambiar el estado del pedido"}` |
| `GET /api/sales/today` | `{"error":"No se pudieron consultar las ventas"}` |
| `GET /health` | `503 {"status":"error","database":"error"}` |

## 9. Pruebas automáticas

- `backend-netbeans/pruebas/probar_api.py`: 21 pruebas de los endpoints, con Python y solo su biblioteca estándar. Se corre con la URL base, por ejemplo `python pruebas/probar_api.py http://localhost:8080/tacocontrol`. Deja pedidos "Prueba automática" que se borran con `sql/03_limpiar_pruebas.sql`.
- JUnit: 17 pruebas sin base de datos (`mvn -q test`): 14 de las reglas de los pedidos (`OrderRulesTest`) y 3 del cálculo del día en la zona del negocio (`BusinessTimeTest`).

Los pasos están en `README.md` (sección 7).
