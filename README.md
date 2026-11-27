# TacoControl

Proyecto final de Desarrollo en iOS. Equipo: Leonel Alessandro González Martínez, Luis David Santoyo Romero, Eduardo Emiliano Yépez Márquez y Dominik Caleb Moreno Hernández.

## 1. Qué es

App iOS para una taquería: menú, pedidos y ventas del día. La app (SwiftUI + SwiftData, iOS 17) guarda una copia local en SwiftData y se sincroniza con una API REST en Java (Jersey + PostgreSQL) desplegada en Railway. Todos los datos son ficticios.

- API en la nube: **https://api-production-665e5e4a.up.railway.app** (`/health` responde `{"status":"ok","database":"ok"}`).
- `backend-netbeans/`: la API (Maven).
- `ios/TacoControl/`: el proyecto de Xcode.
- `README_DEPLOY.md`: el despliegue en Railway paso a paso.
- `docs/`: la propuesta (`PROPUESTA.md`), la documentación de la API (`API.md`), la guía para el maquetado en Figma (`FIGMA_GUIA.md`) y el logotipo (`logo.svg`).

## 2. Abrir en NetBeans

1. Levantar la base local, con Docker Desktop encendido. En Git Bash, desde `backend-netbeans/`:

   ```bash
   cp .env.example .env    # solo la primera vez; luego edita el .env (ver abajo)
   bash pruebas/local.sh db
   ```

   Antes de levantar la base, en el `.env` cambia "cambia-esto" por una contraseña en las dos líneas (`POSTGRES_PASSWORD` y `DB_PASSWORD`), la misma en ambas: si no coinciden, la API local no se conecta a la base (`/health` responde 503). Si la cambias cuando la base ya existe, corre `bash pruebas/local.sh reset-db`.

   Sale `Base lista en localhost:5432`, con las 5 tablas y el menú de `sql/` (3 carnes, 5 productos y sus 15 platillos). En la PC de desarrollo el `.env` ya existe. El Tomcat de NetBeans toma `DB_USER` y `DB_PASSWORD` de `C:\CatalinaBaseNew\bin\setenv.bat`, así que deben coincidir con los del `.env`. Para borrar la base y empezar de cero: `bash pruebas/local.sh reset-db`.

2. File → Open Project → `backend-netbeans`. Run, con el servidor Tomcat 11 de `C:\CatalinaBaseNew`.
3. Abrir `http://localhost:8080/tacocontrol/health`. La URL base local es `http://localhost:8080/tacocontrol`; por ejemplo, las carnes están en `http://localhost:8080/tacocontrol/api/meats`, los productos en `.../api/products` y los platillos en `.../api/dishes`.

Sin NetBeans, `bash pruebas/local.sh api` corre la API en Docker en `http://localhost:18080`, y `bash pruebas/local.sh down` apaga todo.

La app siempre usa la nube. Para apuntarla a la PC, sigue el comentario de `ios/TacoControl/TacoControl/Services/APIConfig.swift`.

## 3. Abrir en Xcode

**Pasar el código a la Mac**, una de dos:

- Con GitHub: el repo privado es `https://github.com/LeoGoMa/TacoControl`. Hay que iniciar sesión en GitHub en la Mac: en el navegador, Code → Download ZIP; o en Xcode, Settings → Accounts → agregar GitHub y luego Integrate → Clone; o `git clone https://github.com/LeoGoMa/TacoControl.git` con un token personal como contraseña.
- Sin GitHub: copiar el zip del proyecto (`TacoControl_<fecha>.zip`) por USB o por la nube y descomprimirlo.

**Correr:**

1. Abrir `ios/TacoControl/TacoControl.xcodeproj`.
2. Arriba, elegir un simulador iPhone con iOS 17 o posterior.
3. `Cmd+R`.

- El simulador no necesita Team. Un iPhone físico sí: target TacoControl → Signing & Capabilities → Team (tu Apple ID), y el Modo de desarrollador activado en el iPhone.
- Las advertencias amarillas, por ejemplo las de concurrencia de Swift, no bloquean. Solo importan los errores rojos.
- Si ya habías instalado una versión anterior, borra la app del simulador (o del iPhone) antes de correr esta: mantener presionado el ícono → Remove App → Delete App. La base local de SwiftData cambió (ahora son 5 entidades en `Models/`) y la vieja no migra. Lo mismo cada vez que cambie una clase `@Model`.

**Plan B, si el `.xcodeproj` no abre:**

1. En Xcode: File → New → Project → iOS → App. Product Name `TacoControl`, Interface SwiftUI, Language Swift, Testing System None, Storage None. Guárdalo **fuera** del repo, por ejemplo en el Escritorio.
2. En el target, General → Minimum Deployments: iOS 17.0.
3. Borra el `ContentView.swift` y el `TacoControlApp.swift` que creó Xcode (Move to Trash).
4. En Finder, copia de `ios/TacoControl/TacoControl/` las carpetas `Models`, `Services`, `ViewModel` y `Views`, y los archivos `TacoControlApp.swift` y `Colores.swift`, a la carpeta `TacoControl` del proyecto nuevo (la que tiene `Assets.xcassets`). Xcode 16 los agrega solo; si no aparecen, arrástralos al navegador de Xcode con el target TacoControl marcado.
5. `Cmd+R`.

## 4. Prueba manual en la Mac

En orden. Si no compila, ve al paso 11. Los errores salen con un triángulo naranja.

1. **Borra la app anterior:** si ya habías instalado una versión anterior en el simulador (o en el iPhone), mantén presionado su ícono → Remove App → Delete App. La base local de SwiftData cambió y la vieja no migra.
2. **Compila:** `Cmd+R` y la app abre en la pestaña Menú.
3. **Menú:** dos secciones, "Carnes" (Bistec, Pastor y Suadero) y "Productos" (Gringa, Quesadilla, Taco, Torta y Volcán). Son 3 carnes × 5 productos = 15 platillos. Al tocar una carne se abre su detalle con el interruptor "Disponible" y sus 5 platillos con precio (Suadero: Gringa de suadero $48.00, Quesadilla de suadero $38.00, Taco de suadero $20.00, Torta de suadero $62.00 y Volcán de suadero $32.00). Al tocar un producto, lo mismo con sus 3 platillos.
4. **Desactivar desde la app:** en Menú → Suadero, apaga "Disponible". Regresa: Suadero dice "No disponible". En Pedidos, "+": en el Picker "Carne" ya no aparece Suadero. Toca "Cancelar", vuelve a Menú → Suadero y enciéndelo otra vez. Haz lo mismo con el producto Gringa: apagado, no aparece en el Picker "Producto"; al final enciéndelo.
5. **Desactivar con la hoja abierta:** la hoja de nuevo pedido tapa el Menú, así que esta prueba se hace con la Terminal de la Mac.
   - En Pedidos, "+". Elige Producto "Taco" y Carne "Suadero" (abajo sale "Taco de suadero $20.00") y toca "Agregar". No guardes todavía.
   - En la Terminal, desactiva Suadero en la nube:

     ```bash
     curl -X PATCH -H 'Content-Type: application/json' -d '{"isActive":false}' https://api-production-665e5e4a.up.railway.app/api/meats/0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b03
     ```

   - En la app toca "Guardar pedido": sale el error "Platillo no disponible: <id del platillo>" (el id sale en mayúsculas) y la hoja sigue abierta.
   - Reactívalo con el mismo comando y `true` en lugar de `false`. Revisa que las 3 carnes digan `"isActive":true` con `curl https://api-production-665e5e4a.up.railway.app/api/meats`.
   - Toca "Guardar pedido" otra vez: ahora sí se guarda. Luego, en Menú, jala hacia abajo para recargar.
6. **Nuevo pedido:** en Pedidos, "+". Escribe un cliente, elige un producto y una carne en los dos Picker (abajo sale el platillo con su precio), sube la cantidad con el Stepper y toca "Agregar". Luego "Guardar pedido": la hoja se cierra y el pedido aparece en la lista. Si la hoja de nuevo pedido sale vacía, ve a Menú y jala para recargar.
7. **Entregar:** toca el pedido y en el detalle pon el estado en "Entregado".
8. **Ventas:** muestra 1 pedido entregado y su total. Si ya había pedidos entregados hoy, también cuentan.
9. **Sin conexión:** apaga el Wi-Fi de la Mac (y desconecta el cable de red si tiene).
   - Jala hacia abajo para refrescar en cada pestaña: se ven los datos con el aviso naranja "Sin conexión".
   - En Pedidos, "+", arma un pedido y toca "Guardar pedido": sale "Sin conexión: no se pudo guardar. Intenta de nuevo." y la hoja sigue abierta. No la cierres.
   - Enciende el Wi-Fi, espera unos segundos y toca "Guardar pedido" otra vez: el pedido lleva el mismo id (UUID), así que se crea **un solo** pedido, sin duplicado en la lista.
10. **"Solo pendientes":** actívalo en Pedidos. El pedido entregado desaparece y queda, al menos, el del paso 9.
11. **Si hay errores de compilación:** `Cmd+5` (Issue Navigator) para verlos. Si la app corre pero algo no carga, la consola de Xcode (`Cmd+Shift+Y`) muestra en Debug los errores al leer el JSON ("No se pudo leer ...").
12. **Capturas para la entrega:** en el simulador, `Cmd+S` guarda una captura en el Escritorio. Toma estas 7 pantallas: Menú, detalle de carne, detalle de producto, Pedidos, detalle de pedido, hoja de nuevo pedido y Ventas.

## 5. Checklist de la rúbrica

Las rutas de la app son relativas a `ios/TacoControl/TacoControl/`.

| Requisito | Dónde está |
| --- | --- |
| `NavigationStack` y 3 vistas principales interconectadas | `Views/HomeView.swift` (TabView: Menú, Pedidos y Ventas); una `NavigationStack` en `Views/MenuView.swift`, `Views/OrdersView.swift` y `Views/SalesView.swift` |
| Detalle desde una lista | `Views/MenuView.swift` → `Views/CarneDetailView.swift` y `Views/ProductoDetailView.swift`; `Views/OrdersView.swift` → `Views/OrderDetailView.swift` |
| Flujo modal para agregar un registro | `Views/NewOrderView.swift`, abierta con `.sheet` desde `Views/OrdersView.swift` |
| 3 o más componentes reutilizables | `Views/Components/`: `MenuRowView`, `ProductRowView`, `OrderCardView`, `PrimaryActionButton`, `SummaryMetricCard`, `AvisoSinConexion` y `MensajeError` |
| `Text` e `Image` | En casi todas las vistas (íconos SF Symbols), por ejemplo `Views/MenuView.swift` y `Views/Components/MenuRowView.swift` |
| `TextField` | Cliente, en `Views/NewOrderView.swift` |
| `Button` | `Views/Components/PrimaryActionButton.swift` (Agregar y Guardar pedido); "+" en `Views/OrdersView.swift` |
| `Picker` | Producto y carne, en `Views/NewOrderView.swift`; estado, en `Views/OrderDetailView.swift` |
| `Toggle` | "Solo pendientes", en `Views/OrdersView.swift`; "Disponible", en `Views/CarneDetailView.swift` y `Views/ProductoDetailView.swift` |
| `Stepper` | Cantidad, en `Views/NewOrderView.swift` |
| `VStack`, `HStack` y `ZStack` | `ZStack` en el encabezado de `Views/MenuView.swift` y de `Views/SalesView.swift`; `VStack` y `HStack` en las filas y tarjetas de `Views/Components/` |
| `List` o `ScrollView` | `List` en `Views/MenuView.swift` (secciones Carnes y Productos), `Views/OrdersView.swift` y los detalles de carne y producto; `ScrollView` en `Views/SalesView.swift` |
| Paleta de máximo 5 colores | Solo los 5 colores de `Colores.swift` (`#FFF9F0`, `#222222`, `#276749`, `#E88B36` y `#FFFFFF`); sin colores del sistema en el código |
| `@State` | `Views/NewOrderView.swift`, `Views/OrdersView.swift`, `Views/OrderDetailView.swift` y los detalles de carne y producto |
| 5 tablas | `backend-netbeans/sql/01_schema.sql`: `meats`, `products`, `dishes`, `orders` y `order_items`; el menú (3 carnes, 5 productos y 15 platillos) en `backend-netbeans/sql/02_seed.sql` |
| 5 entidades SwiftData (local) | `Models/CarneLocal.swift`, `Models/ProductoLocal.swift`, `Models/PlatilloLocal.swift`, `Models/PedidoLocal.swift` y `Models/ArticuloLocal.swift` (`@Model`); `TacoControlApp.swift` (`.modelContainer`); `ViewModel/MenuViewModel.swift` y `ViewModel/PedidosViewModel.swift` guardan ahí lo que responde la API |
| API REST (remota) | App: `Services/TacoService.swift` y `Services/APIConfig.swift`. Servidor: `backend-netbeans/src/main/java/org/lasalle/tacocontrol/rest/`, en Railway (`README_DEPLOY.md`). Endpoints con ejemplos: `docs/API.md` |
| Proyecto completo en Xcode | `ios/TacoControl/TacoControl.xcodeproj` |
| Propuesta, maquetado en Figma y logotipo | Propuesta con problemática y justificación: `docs/PROPUESTA.md`. Logotipo: `docs/logo.svg`. El archivo de Figma se construye siguiendo `docs/FIGMA_GUIA.md` (logotipo, paleta, componentes y pantallas) |
| Fecha de entrega | 30 de noviembre de 2026 |

## 6. Guion de demostración (2 minutos)

Antes de la demo, no corras `probar_api.py` contra la nube (ver sección 7).

1. **0:00–0:15.** "TacoControl lleva los pedidos de una taquería. Es una app SwiftUI con SwiftData, y una API en Java con PostgreSQL que corre en Railway."
2. **0:15–0:35. Menú:** la lista con sus secciones Carnes y Productos, y el detalle de una carne con su `Toggle` "Disponible" y sus platillos. "El menú viene de la API, 3 carnes por 5 productos, 15 platillos, y se guarda en SwiftData."
3. **0:35–1:05. Pedidos:** "+" abre la hoja. Cliente (`TextField`), producto y carne (dos `Picker`), cantidad (`Stepper`), Agregar y Guardar pedido. El pedido aparece en la lista; en su detalle, el `Picker` de estado lo pasa a Entregado.
4. **1:05–1:15.** El `Toggle` "Solo pendientes" filtra la lista.
5. **1:15–1:30. Ventas:** pedidos entregados hoy y total vendido, calculados por el servidor.
6. **1:30–1:50. Sin conexión:** apagar el Wi-Fi y refrescar. "Sin red, la app muestra lo guardado en SwiftData con este aviso. Al guardar, el pedido lleva un id único, así que un reintento no lo duplica."
7. **1:50–2:00. Cierre:** el backend en NetBeans y la paleta de 5 colores en `Colores.swift`.

## 7. Pruebas

Desde `backend-netbeans/`:

- **JUnit:** `mvn -q test` (18 pruebas). En NetBeans: clic derecho en el proyecto → Test. Si `mvn` no está en el PATH, usa el que trae NetBeans (rutas de la PC de desarrollo):

  ```bash
  JAVA_HOME="/c/Program Files/BellSoft/LibericaJDK-21-Full" "/c/Program Files/NetBeans-25/netbeans/java/maven/bin/mvn" -q test
  ```

- **API completa (25 pruebas):** `python pruebas/probar_api.py <URL>`, con `<URL>` igual a `http://localhost:8080/tacocontrol` (NetBeans), `http://localhost:18080` (Docker) o la URL de la nube. En la Mac se usa `python3`. En Windows, si falla `zoneinfo`, instala `pip install tzdata`.
  - Deja pedidos "Prueba automática" en la base. No la corras contra la nube justo antes de la demo.
  - Si la corres contra la nube, limpia con `sql/03_limpiar_pruebas.sql` como dice `README_DEPLOY.md` (sección 4, "Limpieza de los pedidos de prueba"). Nunca limpies con la app abierta en el detalle de un pedido.

Contrato JSON de los modelos Swift, desde la raíz del repo y con Docker:

```bash
MSYS_NO_PATHCONV=1 docker run --rm -v "$(pwd -W):/src" -w /src swift:6.0 bash -c 'swiftc -swift-version 5 ios/TacoControl/TacoControl/Models/{Meat,Product,Dish,Order,SalesToday,Formato}.swift pruebas/ios/main.swift -o /tmp/v && /tmp/v pruebas/ios/muestras'
```

Imprime `CONTRATO OK`.
