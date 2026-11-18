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

Salida: tres `CREATE TABLE` y dos `CREATE INDEX`, y luego `INSERT 0 3`. Las variables `$POSTGRES_USER` y `$POSTGRES_DB` se expanden dentro del contenedor, así que ninguna credencial pasa por la terminal.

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
curl -s "$URL/api/products"
curl -s "$URL/api/products/0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b01"

# Crear un pedido; el servidor calcula el total (5800)
curl -s -X POST "$URL/api/orders" -H 'Content-Type: application/json' \
  -d '{"id":"00000000-0000-4000-8000-000000000001","customerName":"Mesa 3","items":[{"productId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b01","quantity":2},{"productId":"0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b02","quantity":1}]}'

curl -s "$URL/api/orders/00000000-0000-4000-8000-000000000001"
curl -s -X PATCH "$URL/api/orders/00000000-0000-4000-8000-000000000001/status" -H 'Content-Type: application/json' -d '{"status":"delivered"}'
curl -s "$URL/api/orders?status=delivered"
curl -s "$URL/api/sales/today"
```

El pedido de ejemplo usa el prefijo de id `00000000-0000-4000-8000-`, así que `03_limpiar_pruebas.sql` lo borra. El nombre va sin acentos porque `curl` en Git Bash para Windows manda los acentos de `-d` en la página de códigos de Windows y no en UTF-8. La API recibe un carácter inválido y guarda `�`.
