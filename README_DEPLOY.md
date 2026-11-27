# Despliegue en Railway

La API de TacoControl corre en Railway, en el proyecto `TacoControl`, con dos servicios:

- `api`: Tomcat 11 con el WAR como `ROOT.war`. Se construye con el `Dockerfile` de `backend-netbeans/`.
- `Postgres`: PostgreSQL de Railway, con volumen.

URL pública: **https://api-production-665e5e4a.up.railway.app**

La API no tiene autenticación: cualquiera con la URL puede leer y escribir. La base de la nube solo lleva datos ficticios.

## Crédito

- Según el panel Usage, el 2026-11-17 quedaban **3.76 USD** de la prueba, que **vence hacia el 10 de diciembre de 2026**.
- Gasto estimado del 18 al 30 de noviembre: entre 2 y 2.3 USD, así que alcanza para la entrega.
- Al terminar la prueba, la cuenta pasa al plan Free (1 USD al mes y 0.5 GB de RAM por servicio), que no alcanza para Tomcat encendido todo el mes. Para seguir en línea después habría que pagar Hobby (5 USD al mes).

## Requisitos

- CLI de Railway (se usó la 5.71) con sesión iniciada (`railway login`).
- `ssh` y una llave en `~/.ssh/id_ed25519.pub`; Git Bash ya trae `ssh`.
- `python` para las pruebas e2e.
- No hace falta Docker local: Railway construye la imagen.

Todos los comandos se corren en Git Bash desde `backend-netbeans/`.

## 1. Crear el proyecto y los servicios

```bash
railway init --name TacoControl
railway add --database postgres
railway add --service api
```

`railway init` deja la carpeta ligada al proyecto. La cuenta tiene un solo workspace, así que lo eligió sin preguntar. `railway add --service api` deja ligado el servicio `api`.

Variables de `api`. Son referencias a las variables del servicio `Postgres`, que van por la red privada. Las comillas simples evitan que bash expanda `${{...}}`:

```bash
railway variables --service api --set 'DB_HOST=${{Postgres.PGHOST}}' --set 'DB_PORT=${{Postgres.PGPORT}}' --set 'DB_NAME=${{Postgres.PGDATABASE}}' --set 'DB_USER=${{Postgres.PGUSER}}' --set 'DB_PASSWORD=${{Postgres.PGPASSWORD}}' --set 'BUSINESS_TZ=America/Mexico_City'
```

Para revisar las llaves sin imprimir valores:

```bash
railway variables --service api --kv | cut -d= -f1 | sort
```

Salen `BUSINESS_TZ`, `DB_HOST`, `DB_NAME`, `DB_PASSWORD`, `DB_PORT` y `DB_USER`, además de las `RAILWAY_*` que pone Railway.

## 2. Cargar el esquema y las semillas

Primero se revisa si Postgres tiene proxy público:

```bash
railway variables --service Postgres --kv | grep -c '^DATABASE_PUBLIC_URL='
```

Dio `0`: no hay proxy público. Por eso los archivos se cargan con `psql` dentro del contenedor de Postgres, por SSH.

```bash
# Registrar la llave pública en Railway
railway ssh keys add --key "$(cygpath -w ~/.ssh/id_ed25519.pub)"

# El usuario SSH es el valor de "User" en este bloque
railway ssh config -s Postgres --dry-run
U=$(railway ssh config -s Postgres --dry-run | awk '$1=="User"{print $2}')

ssh -o StrictHostKeyChecking=accept-new -o BatchMode=yes $U@ssh.railway.com 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -v ON_ERROR_STOP=1' < sql/01_schema.sql
ssh -o StrictHostKeyChecking=accept-new -o BatchMode=yes $U@ssh.railway.com 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -v ON_ERROR_STOP=1' < sql/02_seed.sql
```

Salida: tres `CREATE TABLE` y dos `CREATE INDEX`, y luego `INSERT 0 3`. Esa fue la primera carga, con 3 tablas; la base actual tiene 5 (sección 5). Las variables `$POSTGRES_USER` y `$POSTGRES_DB` se expanden dentro del contenedor, así que ninguna credencial pasa por la terminal.

La llave se queda registrada hasta la limpieza del paso 4 y se quita al final.

## 3. Desplegar y publicar

`backend-netbeans/.railwayignore` excluye `.env` y `target/` de lo que sube `railway up`, aunque la carpeta no sea un repo de git (por ejemplo, la copia del zip). `.gitignore` excluye lo mismo, y `railway up` también lo respeta. Además, el `Dockerfile` solo copia `pom.xml` y `src`.

```bash
railway up --service api --ci
```

Railway recibió un archivo de 15 kB y construyó la imagen. La CLI terminó con `Deploy complete`.

```bash
railway domain --service api --port 8080
```

Tomcat escucha en 8080 y Railway enruta a ese puerto. El dominio generado fue `https://api-production-665e5e4a.up.railway.app`.

```bash
curl -s https://api-production-665e5e4a.up.railway.app/health
# {"status":"ok","database":"ok"}
```

## 4. Probar la nube

### Pruebas e2e

```bash
python pruebas/probar_api.py https://api-production-665e5e4a.up.railway.app -v
```

Resultado: `Ran 21 tests` y `OK`, en las cuatro clases (`Health`, `Productos`, `Pedidos` y `EstadoYVentas`).

### Persistencia

Se tomó un pedido creado por las pruebas y luego se redesplegó la API:

```bash
railway redeploy --service api --yes
railway deployment list --service api --limit 3
```

El despliegue nuevo quedó en `SUCCESS` y el anterior en `REMOVED`. Después `/health` volvió a dar `{"status":"ok","database":"ok"}`, y `GET /api/orders/<id del pedido>` siguió respondiendo 200 con el mismo pedido.

### Limpieza de los pedidos de prueba

`sql/03_limpiar_pruebas.sql` borra los pedidos cuyo cliente empieza con `Prueba automática`. También borra los que tienen un id con prefijo `00000000-0000-4000-8000-`, que es el pedido sin nombre de la prueba `test_cliente_vacio_es_null`. Los artículos se borran en cascada.

El archivo lleva una "á", así que se carga en UTF-8:

```bash
ssh -o StrictHostKeyChecking=accept-new -o BatchMode=yes $U@ssh.railway.com 'PGCLIENTENCODING=UTF8 psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -v ON_ERROR_STOP=1' < sql/03_limpiar_pruebas.sql
# DELETE 10
```

Para comprobarlo:

```bash
curl -s https://api-production-665e5e4a.up.railway.app/api/orders
# []
```

Quedan 0 pedidos, 0 artículos y los 3 productos de las semillas.

Al final se quita la llave SSH de Railway. La huella sale en `railway ssh keys list`:

```bash
railway ssh keys list
railway ssh keys remove '<huella SHA256:...>'
```

Si después se crean más pedidos de prueba, por ejemplo con los `curl` de abajo, se repite la limpieza: `railway ssh keys add ...`, la línea `U=...`, el `ssh ... < sql/03_limpiar_pruebas.sql` y `railway ssh keys remove ...`.

## 5. Recrear la base con 5 tablas

El 2026-11-26 la nube pasó de 3 tablas (`products`, `orders`, `order_items`) a 5 (`meats`, `products`, `dishes`, `orders`, `order_items`). Antes se guardó la versión que ya funcionó en la Mac:

```bash
git tag v1-probada-mac 8471e44
git push origin v1-probada-mac
git archive --format zip -o "/c/Users/Leo/Downloads/TacoControl_v1_probada_mac.zip" v1-probada-mac
```

Las semillas nuevas llevan acentos ("Volcán"), así que todos los archivos se cargaron con `PGCLIENTENCODING=UTF8`. Los pedidos que había en la nube se perdieron.

```bash
railway ssh keys add --key "$(cygpath -w ~/.ssh/id_ed25519.pub)"
U=$(railway ssh config -s Postgres --dry-run | awk '$1=="User"{print $2}')
S='PGCLIENTENCODING=UTF8 psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -v ON_ERROR_STOP=1'

ssh -o StrictHostKeyChecking=accept-new -o BatchMode=yes $U@ssh.railway.com 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -c "\dt"'
# order_items, orders y products

echo "DROP TABLE IF EXISTS order_items, orders, products CASCADE;" | ssh -o BatchMode=yes $U@ssh.railway.com "$S"
# DROP TABLE
ssh -o BatchMode=yes $U@ssh.railway.com "$S" < sql/01_schema.sql
# CREATE TABLE x5 y CREATE INDEX x4
ssh -o BatchMode=yes $U@ssh.railway.com "$S" < sql/02_seed.sql
# INSERT 0 3, INSERT 0 5 e INSERT 0 15
```

`01_schema.sql` usa `CREATE TABLE IF NOT EXISTS`, por eso el `DROP` va primero.

Despliegue y revisión:

```bash
railway up --service api --ci
# Deploy complete
curl -s https://api-production-665e5e4a.up.railway.app/health
# {"status":"ok","database":"ok"}
curl -s https://api-production-665e5e4a.up.railway.app/api/dishes
# 15 platillos
```

Pruebas e2e:

```bash
python pruebas/probar_api.py https://api-production-665e5e4a.up.railway.app -v
```

Resultado: `Ran 25 tests` y `OK`, en las clases `EstadoYVentas`, `Health`, `Menu` y `Pedidos`. Antes hubo tres corridas: dos fallaron con `urlopen error _ssl.c:993: The handshake operation timed out` en 4 pruebas cada una, y de la otra no se guardó la salida. Los logs de la API no tenían errores, y `railway logs --service api --http --since 30m` no mostró respuestas 5xx ni peticiones lentas: esas peticiones nunca llegaron a Railway. Era la red de esta computadora (1 de 60 `curl` seguidos también falló). La cuarta corrida, sin cambiar nada, salió `OK`.

Limpieza y revisión final:

```bash
ssh -o BatchMode=yes $U@ssh.railway.com "$S" < sql/03_limpiar_pruebas.sql
# DELETE 35
railway ssh keys list
railway ssh keys remove '<huella SHA256:...>'
```

Después de limpiar: `/api/orders` da `[]`, las 3 carnes y los 5 productos de `/api/meats` y `/api/products` tienen `"isActive": true`, y `/api/dishes` tiene 15 platillos. `railway ssh keys list` dice `No SSH keys registered with Railway.`

## 6. Regresar a la versión probada en la Mac

Solo si la versión de 5 tablas falla y hay que volver a la que ya funcionó en la Mac. **No se ha ejecutado.** Borra los pedidos y el menú de la nube. La app de iOS también tiene que ser la de esa versión, porque la de 5 tablas usa otras rutas.

Desde la raíz del repo, se saca la versión etiquetada en otra carpeta:

```bash
git worktree add ../TacoControl-v1 v1-probada-mac
cd ../TacoControl-v1/backend-netbeans
railway link -p 030ac3bd-e9b7-44c4-937b-743d2e398d00 -e production -s api
```

La carpeta nueva no está ligada a Railway; `railway link` con esas tres opciones la liga sin preguntar (se probó en otra carpeta). Luego, con el mismo método de la sección 5:

```bash
railway ssh keys add --key "$(cygpath -w ~/.ssh/id_ed25519.pub)"
U=$(railway ssh config -s Postgres --dry-run | awk '$1=="User"{print $2}')
S='PGCLIENTENCODING=UTF8 psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -v ON_ERROR_STOP=1'

echo "DROP TABLE IF EXISTS order_items, orders, dishes, products, meats CASCADE;" | ssh -o StrictHostKeyChecking=accept-new -o BatchMode=yes $U@ssh.railway.com "$S"
ssh -o BatchMode=yes $U@ssh.railway.com "$S" < sql/01_schema.sql
ssh -o BatchMode=yes $U@ssh.railway.com "$S" < sql/02_seed.sql
railway up --service api --ci
curl -s https://api-production-665e5e4a.up.railway.app/health
curl -s https://api-production-665e5e4a.up.railway.app/api/products
railway ssh keys list
railway ssh keys remove '<huella SHA256:...>'
```

`/api/products` debe listar Pastor, Bistec y Suadero (el menú de esa versión). Borra la app del simulador antes de correr la versión anterior: su base de SwiftData es otra y no migra.

Si no hay acceso al repo, la misma versión está en `C:\Users\Leo\Downloads\TacoControl_v1_probada_mac.zip`: se descomprime y se sigue desde el `railway link`, dentro de su `backend-netbeans`.

## Logs

```bash
railway logs --service api              # en vivo
railway logs --service api --lines 100  # las últimas 100 líneas
railway logs --service api --build      # logs de construcción
```

## Ejemplos con curl contra la nube

```bash
URL=https://api-production-665e5e4a.up.railway.app

curl -s "$URL/health"
curl -s "$URL/api/meats"
curl -s "$URL/api/products"
curl -s "$URL/api/dishes"

# Crear un pedido con 2 tacos de pastor y 1 de bistec; el servidor calcula el total (5800)
curl -s -X POST "$URL/api/orders" -H 'Content-Type: application/json' \
  -d '{"id":"00000000-0000-4000-8000-000000000003","customerName":"Mesa 3","items":[{"dishId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d01","quantity":2},{"dishId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d02","quantity":1}]}'

curl -s "$URL/api/orders/00000000-0000-4000-8000-000000000003"
curl -s -X PATCH "$URL/api/orders/00000000-0000-4000-8000-000000000003/status" -H 'Content-Type: application/json' -d '{"status":"delivered"}'
curl -s "$URL/api/orders?status=delivered"
curl -s "$URL/api/sales/today"
```

El pedido de ejemplo usa el prefijo de id `00000000-0000-4000-8000-`, así que `03_limpiar_pruebas.sql` lo borra. El nombre va sin acentos porque `curl` en Git Bash para Windows manda los acentos de `-d` en la página de códigos de Windows y no en UTF-8. La API recibe un carácter inválido y guarda `�`.
