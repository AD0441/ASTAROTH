---
name: ASTAROTH
description: Revisión documental local con fuentes verificables y controles nativos de macOS.
colors:
  petroleum-light: "rgb(13.7% 29% 37.6%)"
  petroleum-dark: "rgb(51% 71% 77%)"
typography:
  page-title:
    fontFamily: "-apple-system"
    fontSize: "23pt"
    fontWeight: 600
  metric:
    fontFamily: "-apple-system"
    fontSize: "25pt"
    fontWeight: 600
  summary-value:
    fontFamily: "-apple-system"
    fontSize: "19pt"
    fontWeight: 600
  brand:
    fontFamily: "-apple-system"
    fontSize: "15pt"
    fontWeight: 700
  navigation:
    fontFamily: "-apple-system"
    fontSize: "13pt"
  body:
    fontFamily: "-apple-system"
  mono:
    fontFamily: "ui-monospace"
rounded:
  review-panel: "10pt"
spacing:
  tight: "6pt"
  compact: "8pt"
  control-gap: "10pt"
  group: "12pt"
  panel: "14pt"
  inset: "16pt"
  page: "20pt"
  reading: "24pt"
components:
  review-panel:
    rounded: "{rounded.review-panel}"
  page-title:
    typography: "{typography.page-title}"
  sidebar-label:
    typography: "{typography.navigation}"
  brand-label:
    typography: "{typography.brand}"
---

# Design System: ASTAROTH

## Overview

**Creative North Star: "Espacio de revisión documental nativo"**

Un espacio de revisión documental nativo de macOS: compacto, sobrio y centrado en fuentes comprobables. La dirección aprobada en `.impeccable/briefs/redesign-v08.md` se concreta con controles SwiftUI/AppKit, tipografía del sistema y superficies semánticas que siguen la apariencia clara, oscura o del sistema.

El sello geométrico propio identifica la aplicación sobre la lista de destinos; la autoría y el apoyo voluntario permanecen discretos al pie. La jerarquía separa navegación, selección, resultados y lectura sin convertir la evidencia en una cuadrícula decorativa.

**Key Characteristics:**

- Seis destinos nativos con selección persistente y ayuda contextual.
- Petróleo adaptativo, superficies semánticas y tipografía del sistema.
- Resultados, denominadores, cobertura y fuentes legibles juntos.
- Composición flexible y lectura desplazable al reducir la ventana.

La documentación registra la implementación funcional `95b62b54638d584cdedb236173d56e80df214a26` y las capturas finales v08; no declara publicación ni aprobación visual final. Conserva los compromisos de familia METATRON/NABERIUS, el modo Operate y la geometría original descrita en `docs/BRAND.md`.

## Colors

Una sola familia de acento petróleo sobre fondos y textos semánticos. Los valores explícitos del frontmatter transcriben los canales sRGB de SwiftUI; las antiguas aproximaciones hexadecimales dejan de ser la fuente normativa.

### Primary

- **Petróleo diurno** (`petroleum-light`): tint de la ventana en apariencia clara; marca, iconos y acciones destacadas.
- **Petróleo nocturno** (`petroleum-dark`): la misma función en apariencia oscura, con luminosidad adaptada.

### Neutral

- **Lienzo de ventana:** `NSColor.windowBackgroundColor` en el detalle.
- **Papel de lectura:** `NSColor.textBackgroundColor` en paneles y texto de origen.
- **Superficie de controles:** `NSColor.controlBackgroundColor` en el pie de estado y el aviso de cobertura parcial.
- **Texto y divisores:** estilos `.primary` / `.secondary`, `Divider` y `NSColor.separatorColor`; selección, enlaces, foco y estados deshabilitados a cargo del sistema. La selección nativa puede variar con el foco de la ventana y no es un segundo color de marca.

Estos roles nativos no se serializan como colores CSS inventados: sus identificadores y tratamientos completos constan en `.impeccable/design.json`. La matriz usa `Color.accentColor` con opacidad proporcional al resultado; no una escala de riesgo. El resaltado de texto PDF usa el amarillo semántico de AppKit, independiente del acento.

**The Native Semantics Rule.** Los fondos, textos, separadores, selección y estados de controles se resuelven mediante SwiftUI/AppKit. No fijar sus colores a partir de una captura.

## Typography

**Display Font:** sistema macOS mediante `Font.system`; no hay familia display separada.
**Body Font:** sistema macOS con `.body`, `.callout`, `.headline`, `.title2` y `.caption`.
**Label/Mono Font:** sistema macOS; diseño `.monospaced` para hashes/rutas/fórmulas y `.monospacedDigit()` para valores alineados.

La tipografía sigue el mundo nativo aprobado. `-apple-system` y `ui-monospace` son nombres portables del frontmatter, no instrucciones para sustituir las APIs SwiftUI por fuentes web.

### Hierarchy

- **Título de página:** `page-title`, semibold; nombre de la sección junto a la ayuda y acciones.
- **Métrica principal:** `metric`, semibold y cifras monoespaciadas; similitud por grupos, con base explícita próxima.
- **Valor de resumen:** `summary-value`, semibold; recuentos del proyecto.
- **Marca:** `brand`, bold; texto ASTAROTH junto al sello.
- **Navegación:** `navigation`; lista lateral nativa.
- **Título de detalle / sección:** `.title2` semibold / `.headline`; subordinados al título de página.
- **Texto / contexto / etiquetas:** `.body` / `.callout` / `.caption`. Sus tamaños y métricas son del sistema, sin una conversión fija a píxeles ni interlineado inventado.

**The System Type Rule.** Usar la familia del sistema y sus roles semánticos; reservar tamaños explícitos para la cabecera, marca y cifras que ya los emplean. Monoespaciado para hashes, rutas, fórmulas y cifras comparables.

## Layout

`NavigationSplitView` organiza Proyecto, Documentos, Comparación, Evidencias, Cuaderno y Matriz. El sello precede la lista; el pie de autoría la cierra. La barra de herramientas y el título de proyecto pertenecen al chrome nativo. El pie del detalle muestra estado, progreso/cancelación o exportación.

Ventana predeterminada (1380 × 880 pt); mínimo declarado de contenido (940 × 640 pt), con chrome nativo adicional según el sistema. Lista lateral (mínimo 190, ideal 205, máximo 245 pt), filas con mínimo (38 pt). Los valores son puntos de macOS, no dimensiones de una imagen Retina. Las páginas reutilizan separación entre grupos de la escala del frontmatter y margen `page`; paneles de lectura usan `panel` o `page`, y resúmenes amplios `reading` según su contenido.

Documentos, Evidencias y Cuaderno combinan lista e inspector con `HSplitView`. Proyecto limita el resumen amplio (1180 pt) y usa filas compactas por debajo de (850 pt) de ancho local. Matriz mantiene sus celdas legibles mediante desplazamiento en ambos ejes.

Comparación mantiene A/B y referencia sobre el área de trabajo. En la dimensión textual, el contenedor decide una sola vez si cabe el inspector: ancho local de al menos (960 pt), alto local de al menos (640 pt), modo Pasajes y selección efectiva disponible. Entonces un `HStack` coloca métricas, selector de análisis, tabla y detalle a la izquierda; el inspector continuo de origen empieza a la altura de las métricas y ocupa el menor valor entre (360 pt) y el (31 %) del ancho local. La tabla amplia mide (128 pt) de alto. Sin inspector lateral, la tabla compacta mide (80 pt), seguida por lectura desplazable con detalle antes del origen en `DisclosureGroup`. Estos valores describen la composición actual, no breakpoints globales ni una certificación de legibilidad de todos los estados.

Por debajo de (640 pt) de alto local, las métricas usan el resumen desplegable compacto. El selector de análisis adopta menú cuando no cabe segmentado; el selector de lectura es un menú nativo con Pasajes, Vista A/B y Fichas de texto. Las columnas del detalle A/B se apilan por debajo de (620 pt) de ancho propio. El modo de lectura, filtro de referencia y lado del origen viven en el contenedor común; tabla, detalle e inspector comparten la selección filtrada.

**The Local Bounds Rule.** La lista de destinos y el detalle se ajustan a la geometría local disponible debajo de la barra de herramientas. Un contenido alto desplaza su región de lectura; no desplaza la cabecera ni el sello por encima del chrome.

## Elevation & Depth

La aplicación obtiene profundidad de superficies tonales, divisores nativos y el borde del panel. `ReviewPanel` combina papel de lectura, esquina de la escala y trazo de separador con opacidad (0.55) y grosor (0.7 pt). No define una sombra propia. Ventanas, menús, botones y PDFKit conservan el comportamiento de elevación del sistema; no se traduce su sombra a un token CSS.

**The Reading Surface Rule.** Separar la lectura con fondo semántico, borde tenue y espacio; dejar la elevación de ventanas y controles al sistema.

## Shapes

La forma recurrente es el rectángulo suavemente redondeado de `ReviewPanel`. Campos, botones, selectores segmentados y selección usan su forma nativa, sin imponerles el radio del panel. Las barras de cobertura y el aviso de cobertura parcial usan `Capsule`; las celdas de matriz conservan bordes rectos.

El sello es `AstarothMark` / `BrandGeometry`, geometría propia trazada sobre un marco (30 × 30 pt) con grosor (1.2 pt), extremos y uniones redondos. En ese tamaño se usa la variante compacta. Los iconos de funciones son SF Symbols; el sello no se reemplaza por un glifo o símbolo genérico. Las tintas históricas del icono distribuido corresponden al recurso de marca, no a nuevos fondos de la interfaz.

## Components

### Buttons

Controles nativos con texto o `Label` y SF Symbols. Las acciones principales usan `.borderedProminent`; las auxiliares conservan estilos estándar, `.borderless` o `.link` según el contexto. Hover, foco, pulsación, estado deshabilitado y atajos pertenecen a macOS. Exportar permanece en el pie; Incorporar, Comparar y Guardar/exportar son accesibles en toolbar y menús.

### Inputs / Fields

Búsqueda y nombres usan `TextField` con `.roundedBorder`; método, formato y A/B usan `Picker` o `Menu`, y variantes segmentadas cuando se alterna una vista. El editor de notas es `TextEditor` con texto del sistema y borde semántico. No hay un tratamiento de foco personalizado.

### Navigation

`List` con estilo `.sidebar`, seis destinos con texto y SF Symbol. El estado seleccionado lo dibuja el sistema. La cabecera de marca precede la lista; autoría (10 pt) y enlace Ko-fi en `.caption` cierran la columna. Ayuda contextual con botones nativos «?»; navegación también en los menús de la app.

### Cards / Containers

`ReviewPanel` agrupa contenido de trabajo: selección A/B, cobertura, tablas e inspector de origen. Su forma y fondo son compartidos; el padding lo asigna el contenido. No establece una rejilla universal de tarjetas. Listas y tablas conservan selección nativa, barras de desplazamiento y filas alternas donde se solicita `.inset(alternatesRowBackgrounds: true)`.

### Coverage / Partial State

Cobertura A/B representa palabras con base propia; las barras son cápsulas de altura (6 pt) con relleno tintado. Similitud por grupos ocupa su bloque separado y conserva numerador/unión y ajuste de referencia. El aviso de cobertura parcial es `Label` con `info.circle`, superficie de control y padding (8 pt horizontal / 4 pt vertical); no convierte parcialidad en una alarma cromática.

### Source Preview

La selección de un pasaje actualiza lectura y origen A/B con la misma selección filtrada. El contenedor mantiene `readingMode`, `hideReference` y `previewSide`, y decide la colocación lateral o plegable del origen. El menú Lectura distingue Pasajes, Vista A/B y Fichas de texto sin repetir el selector de dimensión Coincidencias.

El detalle presenta navegación del fragmento, Abrir origen A/B y Anotar en cuaderno antes de los textos. Las columnas A/B preceden la explicación de la coincidencia; la acción de anotar desplaza al `AnnotationEditor` real asociado al pasaje. PDF usa PDFKit con páginas adquiridas, zoom y texto resaltado; Word muestra texto extraído con su aviso explícito, sin simular paginación. La ficha conserva accesos a ubicaciones y hashes, y la anotación manual permanece separada de las métricas.

### Matrix

Celdas seleccionables (58 × 32 pt), borde semántico (0.5 pt) y cifras monoespaciadas. Su intensidad usa el acento del sistema con opacidad `score × 0.25`. El texto conserva porcentaje, N/D, N/A, pendiente y error, con ayuda de nombres y origen. El color nunca sustituye esos estados.

## Do's and Don'ts

### Do:

- **Do** mantener el sello propio sobre los seis destinos y «Creado por Sebastián Pastén F.» con el enlace Ko-fi C0C51WQ1T0 al pie.
- **Do** usar controles, menús, atajos, selección y foco nativos, con SF Symbols e identificaciones accesibles para acciones sin texto.
- **Do** mostrar cada métrica con su método, denominador, referencia y estado de cobertura; conservar N/D, pendiente, parcial y error como estados distintos.
- **Do** probar claro, oscuro y tamaño mínimo después de cambios de geometría; verificar que sello, títulos y pie siguen dentro de sus regiones locales.
- **Do** conservar el acceso al nombre completo y al origen cuando se abrevien archivos o pasajes.

### Don't:

- **Don't** sustituir colores semánticos ni estados nativos por valores extraídos de píxeles, controles web simulados o una paleta clara fija.
- **Don't** presentar texto extraído de Word como páginas renderizadas; PDFKit muestra las páginas PDF originales adquiridas.
- **Don't** convertir similitud o intensidad de una celda en probabilidad de copia, veredicto de autoría o índice global.
- **Don't** comprimir las columnas de lectura para conservar una composición amplia; usar la variante compacta y el desplazamiento existentes.
- **Don't** añadir sombras decorativas, animaciones de exhibición o Liquid Glass propio a las superficies de revisión.
