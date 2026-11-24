# TacoControl

Proyecto final de Desarrollo en iOS. Equipo: Leonel Alessandro González Martínez, Luis David Santoyo Romero, Eduardo Emiliano Yepez Marquez y Dominik Caleb Moreno Hernandez.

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
   cp .env.example .env    # solo la primera vez; cambia "cambia-esto" por una contraseña
   bash pruebas/local.sh db
   ```

   Sale `Base lista en localhost:5432`, con las tablas y los 3 productos de `sql/`. En esta PC el `.env` ya existe. El Tomcat de NetBeans toma `DB_USER` y `DB_PASSWORD` de `C:\CatalinaBaseNew\bin\setenv.bat`, así que deben coincidir con los del `.env`. Para borrar la base y empezar de cero: `bash pruebas/local.sh reset-db`.

2. File → Open Project → `backend-netbeans`. Run, con el servidor Tomcat 11 de `C:\CatalinaBaseNew`.
3. Abrir `http://localhost:8080/tacocontrol/health`. La URL base local es `http://localhost:8080/tacocontrol`; por ejemplo, los productos están en `http://localhost:8080/tacocontrol/api/products`.

Sin NetBeans, `bash pruebas/local.sh api` corre la API en Docker en `http://localhost:18080`, y `bash pruebas/local.sh down` apaga todo.

La app siempre usa la nube. Para apuntarla a la PC, sigue el comentario de `ios/TacoControl/TacoControl/Services/APIConfig.swift`.

## 3. Abrir en Xcode

**Pasar el código a la Mac**, una de dos:

- Con GitHub: el repo privado es `https://github.com/LeoGoMa/TacoControl`. Hay que iniciar sesión en GitHub en la Mac: en el navegador, Code → Download ZIP; o en Xcode, Settings → Accounts → agregar GitHub y luego Integrate → Clone; o `git clone https://github.com/LeoGoMa/TacoControl.git` con un token personal como contraseña.
- Sin GitHub: copiar `C:\Users\Leo\Downloads\TacoControl_<fecha>.zip` por USB o por la nube y descomprimirlo.

**Correr:**

1. Abrir `ios/TacoControl/TacoControl.xcodeproj`.
2. Arriba, elegir un simulador iPhone con iOS 17 o posterior.
3. `Cmd+R`.

- El simulador no necesita Team. Un iPhone físico sí: target TacoControl → Signing & Capabilities → Team (tu Apple ID), y el Modo de desarrollador activado en el iPhone.
- Las advertencias amarillas, por ejemplo las de concurrencia de Swift, no bloquean. Solo importan los errores rojos.
- Si en otra sesión cambian las clases `@Model` (`Models/ProductoLocal.swift` o `Models/PedidoLocal.swift`), borra la app del simulador antes de correrla (mantener presionado el ícono → Remove App → Delete App). La base local puede no migrar.

**Plan B, si el `.xcodeproj` no abre:**

1. En Xcode: File → New → Project → iOS → App. Product Name `TacoControl`, Interface SwiftUI, Language Swift, Testing System None, Storage None. Guárdalo **fuera** del repo, por ejemplo en el Escritorio.
2. En el target, General → Minimum Deployments: iOS 17.0.
3. Borra el `ContentView.swift` y el `TacoControlApp.swift` que creó Xcode (Move to Trash).
4. En Finder, copia de `ios/TacoControl/TacoControl/` las carpetas `Models`, `Services`, `ViewModel` y `Views`, y los archivos `TacoControlApp.swift` y `Colores.swift`, a la carpeta `TacoControl` del proyecto nuevo (la que tiene `Assets.xcassets`). Xcode 16 los agrega solo; si no aparecen, arrástralos al navegador de Xcode con el target TacoControl marcado.
5. `Cmd+R`.

## 4. Lista para la sesión en la Mac

En orden. Si el paso 1 falla, salta al paso 8.

1. **Compila:** `Cmd+R` y la app abre en la pestaña Menú.
2. **Menú:** se ven 3 tacos (Pastor $18.00, Bistec $22.00 y Suadero $20.00). Al tocar uno se abre su detalle.
3. **Nuevo pedido:** en Pedidos, "+". Escribe un cliente, elige un producto en el Picker, sube la cantidad con el Stepper y toca "Agregar". Luego "Guardar pedido": la hoja se cierra y el pedido aparece en la lista.
4. **Entregar:** toca el pedido y en el detalle pon el estado en "Entregado".
5. **Ventas:** muestra 1 pedido entregado y su total. Si ya había pedidos entregados hoy, también cuentan.
6. **Sin conexión:** apaga el Wi-Fi de la Mac (y desconecta el cable de red si tiene).
   - Jala hacia abajo para refrescar en cada pestaña: se ven los datos con el aviso naranja "Sin conexión".
   - En Pedidos, "+", arma un pedido y toca "Guardar pedido": sale en rojo "Sin conexión: no se pudo guardar" y la hoja sigue abierta. No la cierres.
   - Enciende el Wi-Fi, espera unos segundos y toca "Guardar pedido" otra vez: se crea **un solo** pedido, sin duplicado en la lista.
7. **"Solo pendientes":** actívalo en Pedidos. El pedido entregado desaparece y queda, al menos, el del paso 6.
8. **Si hay errores de compilación:**
   - `Cmd+5` (Issue Navigator), clic en la lista, `Cmd+A`, `Cmd+C` y pégalo en `errores_xcode.txt`. En TextEdit, antes de guardar, `Cmd+Shift+T` lo convierte a texto normal.
   - Si la app corre pero algo no carga, copia también la consola de Xcode (`Cmd+Shift+Y` para verla; clic, `Cmd+A`, `Cmd+C`) y pégala en el mismo archivo. En Debug, la app escribe ahí los errores al leer el JSON ("No se pudo leer ...").
   - Si algo no se deja copiar, toma una captura de pantalla (`Cmd+Shift+4`).
   - Trae el archivo de vuelta por USB (o cualquier copia: correo o nube).
   - Solo si clonaste con git, también puedes hacer push. Antes, en la carpeta del repo, corre `git config user.name "LeoGoMa"` y `git config user.email "<tu correo de GitHub, el mismo de la PC>"` para que el commit salga a tu nombre. Al hacer push, git pide como contraseña un token que hay que crear antes desde la PC (GitHub → Settings → Developer settings → Personal access tokens, permiso `repo`).
9. **Capturas para la entrega:** en el simulador, `Cmd+S` guarda una captura en el Escritorio. Toma las 3 pestañas (Menú, Pedidos y Ventas); de paso, el detalle de un pedido y la hoja de nuevo pedido.

## 5. Checklist de la rúbrica

Las rutas de la app son relativas a `ios/TacoControl/TacoControl/`.

| Requisito | Dónde está |
| --- | --- |
| `NavigationStack` y 3 vistas principales interconectadas | `Views/HomeView.swift` (TabView: Menú, Pedidos y Ventas); una `NavigationStack` en `Views/MenuView.swift`, `Views/OrdersView.swift` y `Views/SalesView.swift` |
| Detalle desde una lista | `Views/MenuView.swift` → `Views/ProductDetailView.swift`; `Views/OrdersView.swift` → `Views/OrderDetailView.swift` |
| Flujo modal para agregar un registro | `Views/NewOrderView.swift`, abierta con `.sheet` desde `Views/OrdersView.swift` |
| 3 o más componentes reutilizables | `Views/Components/`: `ProductRowView`, `OrderCardView`, `PrimaryActionButton`, `SummaryMetricCard` y `AvisoSinConexion` |
| `Text` e `Image` | En casi todas las vistas (íconos SF Symbols), por ejemplo `Views/MenuView.swift` y `Views/Components/ProductRowView.swift` |
| `TextField` | Cliente, en `Views/NewOrderView.swift` |
| `Button` | `Views/Components/PrimaryActionButton.swift` (Agregar y Guardar pedido); "+" en `Views/OrdersView.swift` |
| `Picker` | Producto, en `Views/NewOrderView.swift`; estado, en `Views/OrderDetailView.swift` |
| `Toggle` | "Solo pendientes", en `Views/OrdersView.swift` |
| `Stepper` | Cantidad, en `Views/NewOrderView.swift` |
| `VStack`, `HStack` y `ZStack` | `ZStack` en el encabezado de `Views/MenuView.swift` y de `Views/SalesView.swift`; `VStack` y `HStack` en las filas y tarjetas de `Views/Components/` |
| `List` o `ScrollView` | `List` en `Views/MenuView.swift` y `Views/OrdersView.swift`; `ScrollView` en `Views/SalesView.swift` |
| Paleta de máximo 5 colores | `Colores.swift`: `#FFF9F0`, `#222222`, `#276749`, `#E88B36` y `#FFFFFF` |
| `@State` | `Views/NewOrderView.swift`, `Views/OrdersView.swift` y `Views/OrderDetailView.swift` |
| SwiftData (local) | `Models/ProductoLocal.swift` y `Models/PedidoLocal.swift` (`@Model`); `TacoControlApp.swift` (`.modelContainer`); `ViewModel/MenuViewModel.swift` y `ViewModel/PedidosViewModel.swift` guardan ahí lo que responde la API |
| API REST (remota) | App: `Services/TacoService.swift` y `Services/APIConfig.swift`. Servidor: `backend-netbeans/src/main/java/org/lasalle/tacocontrol/rest/`, en Railway (`README_DEPLOY.md`). Endpoints con ejemplos: `docs/API.md` |
| Proyecto completo en Xcode | `ios/TacoControl/TacoControl.xcodeproj` |
| Propuesta, maquetado en Figma y logotipo | Propuesta con problemática y justificación: `docs/PROPUESTA.md`. Logotipo: `docs/logo.svg`. El archivo de Figma se construye siguiendo `docs/FIGMA_GUIA.md` (logotipo, paleta, componentes y pantallas) |
| Fecha de entrega | 30 de noviembre de 2026 |

## 6. Guion de demostración (2 minutos)

Antes de la demo, no corras `probar_api.py` contra la nube (ver sección 7).

1. **0:00–0:15.** "TacoControl lleva los pedidos de una taquería. Es una app SwiftUI con SwiftData, y una API en Java con PostgreSQL que corre en Railway."
2. **0:15–0:35. Menú:** la lista con su encabezado y el detalle de un taco. "Los productos vienen de la API y se guardan en SwiftData."
3. **0:35–1:05. Pedidos:** "+" abre la hoja. Cliente (`TextField`), producto (`Picker`), cantidad (`Stepper`), Agregar y Guardar pedido. El pedido aparece en la lista; en su detalle, el `Picker` de estado lo pasa a Entregado.
4. **1:05–1:15.** El `Toggle` "Solo pendientes" filtra la lista.
5. **1:15–1:30. Ventas:** pedidos entregados hoy y total vendido, calculados por el servidor.
6. **1:30–1:50. Sin conexión:** apagar el Wi-Fi y refrescar. "Sin red, la app muestra lo guardado en SwiftData con este aviso. Al guardar, el pedido lleva un id único, así que un reintento no lo duplica."
7. **1:50–2:00. Cierre:** el backend en NetBeans y la paleta de 5 colores en `Colores.swift`.

## 7. Pruebas

Desde `backend-netbeans/`:

- **JUnit:** `mvn -q test` (17 pruebas). En NetBeans: clic derecho en el proyecto → Test. En esta PC `mvn` no está en el PATH:

  ```bash
  JAVA_HOME="/c/Program Files/BellSoft/LibericaJDK-21-Full" "/c/Program Files/NetBeans-25/netbeans/java/maven/bin/mvn" -q test
  ```

- **API completa (21 pruebas):** `python pruebas/probar_api.py <URL>`, con `<URL>` igual a `http://localhost:8080/tacocontrol` (NetBeans), `http://localhost:18080` (Docker) o la URL de la nube. En la Mac se usa `python3`. En Windows, si falla `zoneinfo`, instala `pip install tzdata`.
  - Deja pedidos "Prueba automática" en la base. No la corras contra la nube justo antes de la demo.
  - Si la corres contra la nube, limpia con `sql/03_limpiar_pruebas.sql` como dice `README_DEPLOY.md` (sección 4, "Limpieza de los pedidos de prueba"). Nunca limpies con la app abierta en el detalle de un pedido.

Contrato JSON de los modelos Swift, desde la raíz del repo y con Docker:

```bash
MSYS_NO_PATHCONV=1 docker run --rm -v "$(pwd -W):/src" -w /src swift:6.0 bash -c 'swiftc -swift-version 5 ios/TacoControl/TacoControl/Models/{Product,Order,SalesToday,Formato}.swift pruebas/ios/main.swift -o /tmp/v && /tmp/v pruebas/ios/muestras'
```

Imprime `CONTRATO OK`.
