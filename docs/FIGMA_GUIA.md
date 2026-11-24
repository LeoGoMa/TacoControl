# TacoControl — Guía para el maquetado en Figma

> **Esta guía no es un archivo de Figma.** Es la especificación para construir el archivo en Figma, paso a paso: el logotipo, los componentes y las pantallas. El archivo de Figma se arma siguiendo este documento.

Las pantallas descritas son las que ya están programadas en SwiftUI (`ios/TacoControl/TacoControl/Views/`), con sus textos, colores, íconos y medidas. Así el maquetado coincide con la app.

- Las medidas están en puntos (pt), igual que en Figma y en SwiftUI.
- Las que llevan **≈** las calcula iOS y no están fijas en el código. Si tienes las capturas del simulador (`README.md`, sección 4, paso 9), ponlas detrás de cada marco con 30 % de opacidad y ajusta.
- Todos los datos de ejemplo son ficticios.

## 1. Preparar el archivo

1. En Figma, crea un archivo de diseño llamado **TacoControl** con tres páginas: **Logo**, **Componentes** y **Pantallas**.
2. **Marcos:** herramienta Frame (`F`) → en el panel derecho, Phone → **iPhone 16**, que mide **393 × 852**. Si no aparece, crea el marco a mano con esa medida.
3. **Kit de iOS (opcional):** en Figma Community, el kit oficial de Apple para iOS (Apple Design Resources) trae la barra de estado, la barra de navegación, la barra de pestañas, el Toggle, el Stepper y el control segmentado. Si no lo usas, dibújalos con rectángulos y texto según las medidas de abajo.
4. **Íconos:** son SF Symbols. En una Mac, la app SF Symbols los exporta como SVG para arrastrarlos a Figma. Cada pantalla dice qué símbolo lleva.

**Zonas del marco de 393 × 852** (todas las pantallas, salvo la hoja de nuevo pedido):

| Zona | Desde y | Alto | Contenido |
| --- | --- | --- | --- |
| Barra de estado | 0 | 54 | Hora "9:41", señal y batería en `carbon` |
| Barra de navegación | 54 | 44 | Título en línea, centrado |
| Contenido | 98 | 671 | Lo propio de cada pantalla |
| Barra de pestañas | 769 | 83 | 49 de pestañas más 34 del indicador de inicio |

Margen lateral general: **16**.

## 2. Paleta

Crea cinco estilos de color (Local styles → Color). Son los mismos de `ios/TacoControl/TacoControl/Colores.swift` y los únicos colores propios de la app.

| Estilo | Hex | Dónde se usa |
| --- | --- | --- |
| `crema` | `#FFF9F0` | Fondo de las pantallas |
| `carbon` | `#222222` | Texto principal; texto sobre naranja |
| `verdeTaco` | `#276749` | Encabezado de Menú, precios y totales, botones, pestaña activa, Toggle encendido, estado Entregado |
| `naranjaTaco` | `#E88B36` | Encabezado de Ventas, íconos de productos y métricas, aviso "Sin conexión", estado Pendiente |
| `blanco` | `#FFFFFF` | Filas, tarjetas y texto sobre verde |

Colores que pone iOS y que no son de la paleta:

- Texto secundario: `#3C3C43` al 60 %.
- Pestañas inactivas: `#8E8E93`.
- Separadores de lista: `#C6C6C8`.
- Mensajes de error: rojo `#FF3B30`. Solo aparecen si algo falla; no hace falta dibujarlos.

**Sombras** (Drop shadow, X 0):

| Nombre | Color | Y | Blur |
| --- | --- | --- | --- |
| Sombra tarjeta | `carbon` al 10 % | 4 | 16 |
| Sombra aviso | `carbon` al 15 % | 2 | 8 |
| Sombra ícono | `carbon` al 15 % | 2 | 6 |

## 3. Tipografía

La app usa la fuente del sistema, **SF Pro**: SF Pro Display desde 20 pt y SF Pro Text debajo de 20 pt. Se descarga en developer.apple.com/fonts. Crea estos estilos de texto, con los tamaños de iOS en el tamaño de letra estándar:

| Estilo | Fuente | Tamaño / interlineado | Dónde se usa |
| --- | --- | --- | --- |
| Large Title Bold | SF Pro Display Bold | 34 / 41 | "TacoControl" en Menú, "Ventas de hoy", nombre del producto en su detalle |
| Cifra | SF Pro Display Bold | 44 / 52 | Precio en el detalle del producto, valor de las métricas |
| Título de barra | SF Pro Text Semibold | 17 / 22 | "Menú", "Pedidos", "Ventas", "Nuevo pedido" |
| Headline | SF Pro Text Semibold | 17 / 22 | Nombres, precios, totales, "Solo pendientes", "Disponible", títulos de las métricas, fecha en Ventas |
| Body | SF Pro Text Regular | 17 / 22 | Artículos, campos de la hoja, "Cancelar", botón atrás |
| Body Bold | SF Pro Text Bold | 17 / 22 | Título de `PrimaryActionButton`: "Agregar", "Guardar pedido" |
| Subheadline Bold | SF Pro Text Bold | 15 / 20 | Texto del aviso "Sin conexión" |
| Encabezado de sección | SF Pro Text Regular | 13 / 18 | "CLIENTE", "ARTÍCULOS", "FECHAS"; iOS los pone en mayúsculas y en texto secundario |
| Caption | SF Pro Text Regular | 12 / 16 | "2 artículos · 24 nov, 4:14 p.m." |
| Caption Bold | SF Pro Text Bold | 12 / 16 | "Pendiente", "Entregado" |
| Pestaña | SF Pro Text Medium | 10 / 12 | "Menú", "Pedidos", "Ventas" en la barra de pestañas |

Los íconos de los encabezados miden 28 pt (estilo Title), los de las filas y del aviso 20 pt (Title 3), y los de las métricas 34 pt (Large Title).

## 4. Logotipo (página Logo)

Reproduce `docs/logo.svg` con formas. Es un taco visto de lado: la tortilla doblada en arco en `naranjaTaco`, el relleno en `verdeTaco` asomándose entre las dos mitades, y el nombre en `carbon`. Va sobre fondo transparente.

1. **Marco** "Logo" de **540 × 150**, sin relleno.
2. **Tortilla de atrás:** elipse de **132 × 84** en X 20, Y 30. En la sección Arc del panel derecho: Start 180°, Sweep 50 %. Queda la mitad de arriba. Relleno `naranjaTaco`.
3. **Relleno:** seis círculos `verdeTaco`, de izquierda a derecha (X y Y son la esquina superior izquierda):

   | Círculo | X | Y | Diámetro |
   | --- | --- | --- | --- |
   | 1 | 23 | 57 | 26 |
   | 2 | 43 | 48 | 30 |
   | 3 | 66 | 44 | 32 |
   | 4 | 90 | 44 | 32 |
   | 5 | 114 | 48 | 30 |
   | 6 | 135 | 57 | 26 |

4. **Tortilla de enfrente:** elipse de **140 × 108** en X 16, Y 18; Arc con Start 0°, Sweep 50 %. Queda la mitad de abajo, encima de los círculos. Relleno `naranjaTaco` y borde `crema` de 4, centrado, con esquinas redondeadas. El borde crema separa la tortilla del relleno. Si en este paso o en el 2 sale la mitad equivocada de la elipse, suma 180° al Start.
5. **Inclinar:** selecciona las tres partes, agrúpalas (`Ctrl+G` o `Cmd+G`) como "Taco" y gira el grupo **12° en sentido contrario a las manecillas del reloj**, de modo que la punta derecha quede más alta. Acomódalo a la izquierda del marco, centrado en vertical.
6. **Nombre:** texto "TacoControl", SF Pro Display Bold de **56**, color `carbon`, en X 182, centrado en vertical con el taco.
7. **Exportar:** selecciona el marco → Export → SVG y PNG 2x.

Úsalo sobre fondos claros (`crema` o `blanco`): el texto `carbon` se pierde sobre fondos oscuros.

## 5. Componentes (página Componentes)

Cada uno lleva el nombre de su archivo en `ios/TacoControl/TacoControl/Views/Components/`. Créalos con Auto layout y conviértelos en componentes (`Ctrl+Alt+K` o `Cmd+Option+K`), para reutilizarlos en las pantallas.

### ProductRowView (fila del menú)

- Auto layout horizontal, separación **16**, relleno vertical **6**, ancho para llenar.
- **Ícono:** cuadro de **44 × 44**, radio **12**, relleno `naranjaTaco`, "Sombra ícono". Encima, centrado, el símbolo `fork.knife` de 20 pt en `blanco`.
- **Nombre:** Headline, `carbon`. Ejemplo: "Pastor".
- Un espacio flexible.
- **Precio:** Headline, `verdeTaco`. Ejemplo: "$18.00".
- En la lista, la fila va sobre `blanco` y a la derecha lleva el chevron gris `chevron.right` que pone iOS. Alto de la fila ≈ 68.

### OrderCardView (tarjeta de pedido)

- Auto layout horizontal, separación **16**, relleno vertical **6**.
- **Izquierda,** vertical alineado a la izquierda con separación **4**:
  - Cliente: Headline, `carbon`. Si el pedido no tiene nombre dice "Sin nombre".
  - Resumen: Caption, texto secundario. Ejemplo: "2 artículos · 24 nov, 4:14 p.m." (con un solo artículo dice "1 artículo").
- Un espacio flexible.
- **Derecha,** vertical alineado a la derecha con separación **6**:
  - Total: Headline, `verdeTaco`. Ejemplo: "$58.00".
  - **Etiqueta de estado:** cápsula (radio al máximo), relleno horizontal **10** y vertical **4**, Caption Bold, ícono y texto. Crea dos variantes con la propiedad "Estado":
    - **Pendiente:** fondo `naranjaTaco`, texto e ícono `clock.fill` en `carbon`.
    - **Entregado:** fondo `verdeTaco`, texto e ícono `checkmark.circle.fill` en `blanco`.
- Alto de la fila en la lista ≈ 70.

### PrimaryActionButton (botón principal)

- Ancho para llenar, relleno `verdeTaco`, radio ≈ 12.
- Contenido centrado: símbolo y título en Body Bold, los dos en `blanco`.
- Alto ≈ 82: el botón tiene 16 de relleno propio, más el del botón grande de iOS.
- Variantes:
  - **Normal.**
  - **Deshabilitado:** iOS lo pinta gris, por ejemplo cuando el pedido no tiene artículos.
  - **Cargando:** el botón se ve gris, igual que deshabilitado, porque se desactiva mientras guarda. En lugar del ícono y el título lleva el indicador de actividad de iOS.
- Se usa con "Agregar" (`plus`) y "Guardar pedido" (`tray.and.arrow.down`).

### SummaryMetricCard (tarjeta de métrica)

- Auto layout vertical centrado, separación **12**, relleno **30**, ancho para llenar.
- Fondo `blanco`, radio **24**, "Sombra tarjeta".
- **Ícono:** 34 pt, `naranjaTaco`.
- **Título:** Headline, texto secundario.
- **Valor:** Cifra (44 Bold), `verdeTaco`, en una línea.
- Alto ≈ 200.

### AvisoSinConexion (aviso sin conexión)

- Auto layout horizontal, separación **12**, relleno **16**, ancho para llenar.
- Fondo `naranjaTaco`, radio **16**, "Sombra aviso". Margen de **16** a los lados y arriba.
- Símbolo `wifi.slash` de 20 pt y el texto "Sin conexión: datos guardados, pueden estar desactualizados" en Subheadline Bold. Los dos en `carbon`; el texto ocupa dos líneas.
- No va en las pantallas principales. Si quieres mostrar el estado sin conexión, haz una copia de Menú con el aviso debajo del encabezado.

### Barra de pestañas

- Tres pestañas, de izquierda a derecha:
  - **Menú,** con `fork.knife`.
  - **Pedidos,** con `list.clipboard`.
  - **Ventas,** con `chart.bar.fill`.
- La pestaña activa va en `verdeTaco` y las otras en `#8E8E93`.
- Cuando la lista no llega hasta abajo, la barra es transparente y se ve el fondo `crema`.
- Crea tres variantes, una por pestaña activa.

## 6. Pantallas (página Pantallas)

Seis marcos de 393 × 852, en este orden. En las listas, iOS agrupa las filas en un bloque `blanco` con radio ≈ 10, a 16 de cada lado (ancho 361) y con separadores grises entre filas.

### 01 Menú (`MenuView.swift`)

- **Fondo:** de y 98 para abajo, `crema`. La barra de estado y la de navegación van sobre `blanco`.
- **Barra de navegación:** título "Menú".
- **Encabezado:** rectángulo de **393 × 89** (desde y 98) en `verdeTaco`. Al centro, con separación **12**, el símbolo `fork.knife` de 28 pt y "TacoControl" en Large Title Bold, los dos en `blanco`. El alto sale de 24 de relleno arriba y abajo más la línea de 41.
- **Lista:** un bloque con tres `ProductRowView`, ordenados por nombre:

  | Producto | Precio |
  | --- | --- |
  | Bistec | $22.00 |
  | Pastor | $18.00 |
  | Suadero | $20.00 |

- **Barra de pestañas:** Menú activa.

### 02 Detalle de producto (`ProductDetailView.swift`)

- **Fondo:** `crema` desde y 98; la parte de arriba sobre `blanco`.
- **Barra de navegación:** a la izquierda, el botón atrás "‹ Menú" en `verdeTaco`; sin título.
- **Tarjeta:** en X 16, Y 114 (16 debajo de la barra), de **361** de ancho. Fondo `blanco`, radio **24**, relleno **30** y "Sombra tarjeta". Contenido centrado en vertical, con separación **20**:
  1. Símbolo `fork.knife.circle.fill` de **90** pt, `naranjaTaco`.
  2. "Pastor", Large Title Bold, `carbon`.
  3. "$18.00", Cifra, `verdeTaco`.
  4. Cápsula "Disponible": símbolo `checkmark.circle.fill` y texto en Headline `blanco`, fondo `verdeTaco`, relleno horizontal **16** y vertical **8**.
- **Barra de pestañas:** Menú activa. iOS la mantiene en el detalle.

### 03 Pedidos (`OrdersView.swift`)

- **Fondo:** todo `crema`, también detrás de las barras.
- **Barra de navegación:** título "Pedidos"; a la derecha, el botón "+" (`plus`) en `verdeTaco`.
- **Tarjeta del filtro:** en X 16, Y 114, de 361 de ancho. Fondo `blanco`, radio **16**, relleno **16**. Lleva "Solo pendientes" en Headline `carbon` y, a la derecha, el Toggle (51 × 31) apagado, gris. Encendido es `verdeTaco`.
- **Lista,** debajo: un bloque con tres `OrderCardView`, del más nuevo al más viejo:

  | Cliente | Resumen | Total | Estado |
  | --- | --- | --- | --- |
  | Mesa 3 | 2 artículos · 24 nov, 4:14 p.m. | $58.00 | Pendiente |
  | Mesa 1 | 1 artículo · 24 nov, 3:50 p.m. | $36.00 | Entregado |
  | Sin nombre | 1 artículo · 24 nov, 3:20 p.m. | $20.00 | Entregado |

  El formato de la fecha es de ejemplo; copia el que salga en tu captura.
- **Barra de pestañas:** Pedidos activa.
- **Estado vacío (marco opcional):** sin pedidos, iOS muestra al centro el símbolo `list.clipboard` en gris, "Sin pedidos" en negritas y "Toca + para crear uno." en texto secundario.

### 04 Detalle de pedido (`OrderDetailView.swift`)

- **Fondo:** todo `crema`.
- **Barra de navegación:** botón atrás "‹ Pedidos" en `verdeTaco` y el título "Mesa 3", que es el nombre del cliente.
- **Lista con tres bloques:**
  1. **Sin encabezado:** el control segmentado de iOS (alto 32, todo el ancho del bloque) con "Pendiente" y "Entregado". Está seleccionado "Pendiente".
  2. **ARTÍCULOS**, ordenados por nombre:
     - "1 × Bistec", y a la derecha "$22.00" en texto secundario.
     - "2 × Pastor", y a la derecha "$36.00" en texto secundario.
     - "Total" en Headline `carbon`, y a la derecha "$58.00" en Headline `verdeTaco`.
  3. **FECHAS:** "Creado", y a la derecha "24 nov, 4:14 p.m." en texto secundario. Si el pedido está entregado, abajo va otra fila, "Entregado", con su hora.
- Filas de **44** de alto.
- **Barra de pestañas:** Pedidos activa.

### 05 Nuevo pedido, hoja (`NewOrderView.swift`)

- **Detrás:** la pantalla 03 Pedidos, oscurecida con un rectángulo `carbon` al 40 %.
- **Hoja:** desde y ≈ 64 hasta abajo, todo el ancho, con las esquinas de arriba redondeadas (radio ≈ 10) y fondo `crema`. No lleva barra de pestañas.
- **Barra de la hoja (44):** a la izquierda, "Cancelar" en Body `verdeTaco`; al centro, "Nuevo pedido".
- **Formulario:**
  1. **CLIENTE:** el campo de texto con el texto de ayuda "Cliente (opcional)" en gris claro. En el ejemplo ya dice "Mesa 4".
  2. **AGREGAR ARTÍCULO:**
     - Fila "Producto": a la derecha, "Pastor · $18.00" y las flechas `chevron.up.chevron.down` en texto secundario. Es el Picker: al abrir la hoja empieza en el primer producto por nombre (Bistec), y después de "Agregar" se queda con el último elegido.
     - Fila "Cantidad: 2": a la derecha, el Stepper de iOS (94 × 32), con "−" y "+". Después de "Agregar" conserva la cantidad.
     - Fila con `PrimaryActionButton` "Agregar" (`plus`).
  3. **ARTÍCULOS:**
     - "2 × Pastor", y a la derecha "$36.00" en texto secundario.
     - "Total" en Headline, y a la derecha "$36.00" en Headline `verdeTaco`.
  4. **Sin fondo:** `PrimaryActionButton` "Guardar pedido" (`tray.and.arrow.down`), del ancho del bloque (361).

### 06 Ventas (`SalesView.swift`)

- **Fondo:** `crema` desde y 98; la parte de arriba sobre `blanco`.
- **Barra de navegación:** título "Ventas".
- **Encabezado:** rectángulo de **393 × ≈ 119** (desde y 98) en `naranjaTaco`. Al centro, en vertical con separación **8**, todo en `carbon`:
  - Una línea con el símbolo `chart.bar.fill` de 28 pt y "Ventas de hoy" en Large Title Bold, con separación **12**.
  - La fecha "2026-11-24" en Headline. La app la muestra tal como la manda la API.
- **Tarjetas:** dos `SummaryMetricCard`, con **16** de margen alrededor y **16** entre ellas:
  1. `checkmark.seal.fill` · "Pedidos entregados hoy" · "2".
  2. `dollarsign.circle.fill` · "Total vendido hoy" · "$56.00".

  Coinciden con la pantalla 03: Mesa 1 ($36.00) y "Sin nombre" ($20.00) están entregados; Mesa 3 sigue pendiente y no cuenta.
- **Barra de pestañas:** Ventas activa.

## 7. Prototipo

En la pestaña Prototype de Figma:

| Desde | Acción | Hacia | Animación |
| --- | --- | --- | --- |
| Pestañas Menú, Pedidos y Ventas | On tap → Navigate to | 01, 03 y 06 | Instant |
| Fila "Pastor" en 01 | On tap → Navigate to | 02 | Push, de derecha a izquierda |
| "‹ Menú" en 02 | On tap → Back | 01 | Push, de izquierda a derecha |
| Tarjeta "Mesa 3" en 03 | On tap → Navigate to | 04 | Push, de derecha a izquierda |
| "‹ Pedidos" en 04 | On tap → Back | 03 | Push, de izquierda a derecha |
| "+" en 03 | On tap → Navigate to | 05 | Move in, de abajo hacia arriba |
| "Cancelar" o "Guardar pedido" en 05 | On tap → Navigate to | 03 | Move out, hacia abajo |

Punto de inicio del prototipo (Flow starting point): 01 Menú.

## 8. Al terminar

- Compara cada marco con su captura del simulador y corrige las medidas marcadas con ≈.
- Para la entrega: el enlace del archivo con permiso de ver (Share → Anyone with the link → can view) y las pantallas exportadas en PNG 2x.
