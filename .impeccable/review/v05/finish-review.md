disposition: fix

Cobertura: inspeccionadas las ocho capturas requeridas y las catorce páginas PDF suministradas; leídos PRODUCT.md, DESIGN.md, RELEASE_0_5.md, v05-qa-code-equivalence.json, craft-floor.md y la referencia Apple indicada; muestreados los cinco archivos Swift solicitados. No inspeccionados: interacción en vivo, VoiceOver, navegación de teclado, estados vacíos/error/progreso y otros tamaños o configuraciones de accesibilidad sin captura. No se ejecutó detector, app ni pruebas. Ampliación del mundo existente: sin comp, QUALITY BAR card ni seed nuevos exigibles. La ausencia de actualización histórica de DESIGN.md y cualquier drift de sidecars quedan separados del alcance solicitado.

## persistence

Pass. PRODUCT.md registra macOS, SwiftUI, usuarios, flujo y autorización Excel/resumen global 0.5. DESIGN.md mantiene la autoridad de familia y el mundo construido: superficies semánticas, tipografía del sistema, acento petróleo, sello geométrico, listas y paneles nativos. Su enumeración histórica de secciones no comprende todas las secciones actuales; no se solicita reparación documental ajena a esta revisión. RELEASE_0_5.md concreta métricas separadas, límites, origen y atención manual. El registro de equivalencia identifica c6c6aa91ef90ce41b57a70608af5d10d5d12767f, UUID y 40 secciones compiladas iguales entre QA y producción; esta revisión usa ese registro, sin reproducirlo.

## fidelity

| Elemento / promesa | Estado | Evidencia |
| --- | --- | --- |
| TYPE | match | Tipografía sistema, jerarquía por tamaño y peso, cifras/hashes monoespaciados en datos. Coincide con OWN-WORLD y DESIGN.md; no corresponde imponer una cara display web. |
| MATERIAL | match | Barra lateral, controles, tablas, split e inspector nativos. El popover de ayuda usa profundidad del sistema; sin material físico fingido ni tarjetas ornamentales. |
| GROUND | match | Superficies semánticas claras/oscuras y acento petróleo adaptativo. La autoridad es NSColor y la adaptación del sistema indicada por OWN-WORLD, no un color de fondo inventado por el revisor. |
| THESIS: revisar coincidencias observadas desde fuentes | match | Comparación Excel separa valores, fórmulas y patrones, muestra denominadores, coordenadas y enlaces a celdas; no atribuye autoría ni probabilidad. |
| OWN-WORLD: familia nativa macOS | match | Sidebar persistente, símbolos coherentes, sello propio y uso restringido del acento en las ocho capturas. |
| STORY: corpus → par → fuentes → notas → informe | match | Resumen y Revisar en ancho amplio; lista de hallazgos con inspector y origen; PDF con fuentes, métricas, matriz y nota manual. La nota final declara revisor sintético. |
| FIRST VIEWPORT: cobertura y atención manual reales | match | Resumen amplio, mínimo y oscuro: 7 calculados de 7, pendientes, parciales/errores y anotación que requiere contraste. El método elegido queda visible. |
| FIRST VIEWPORT: abrir un par al ancho mínimo | contradicted | dashboard-minimum-light.png recorta el botón de la última columna por el borde derecho: solo el inicio de «Revisar» queda visible. La acción principal del listado no cabe completa en el ancho mínimo admitido. GlobalDashboard.swift mantiene seis columnas con mínimos y la acción al extremo derecho. |
| FORM: sidebar/tablas/split inspector, sin tarjetas decorativas | match | Las pantallas suministradas mantienen la estructura acordada; sin cambio de topología ni nuevo mundo que requiera roll/seed. |
| Ayuda simple «?» | match | excel-help-light.png muestra explicación, ejemplo concreto y límites dentro de un popover con cierre; ContextualHelp.swift aporta etiquetas de accesibilidad. |
| Verdad de las métricas y demostración | match | Corpus rotulado sintético; Jaccard por método, atención manual separada, N/D/N/A explicados; PDF diferencia bruto/ajustado y no promedia un porcentaje de plagio. |
| Informe PDF | match | Las 14 páginas renderizadas conservan márgenes, texto y pies. Coordenadas, fórmulas, hashes y notas son legibles. No se observa texto superpuesto o fuera de página. |

Las ocho capturas son válidas para el dispositivo enviado: ventana macOS completa, contenido correspondiente, tamaños coherentes, claro/oscuro. El negro exterior es la transparencia de la captura de ventana y no una zona de contenido fallida. No hay viewport móvil exigible. El craft floor se aplica en convenciones macOS: no se exige navegación táctil, tipografía iOS ni motion decorativo. No se observa un elemento Refuse material adicional dentro del alcance.

## ceiling

Reached dentro del mundo nativo establecido, salvo el recorte de la acción al mínimo. La expresión disponible se usa en acento, sello, símbolos, jerarquía y composición de trabajo. No se identifica una omisión material que justifique agregar ornamentación, animación o un dashboard de tarjetas. La revisión no convierte estados o accesibilidad no capturados en una aprobación de ejecución.

## material_fixes

1. [FIRST VIEWPORT / floor: composición con contenido real] Hacer que «Revisar» quede completo y directamente disponible en cada fila del resumen al mínimo de contenido 940 × 640 pt, sin desplazamiento horizontal para descubrirlo; ajustar distribución/mínimos de columnas o ubicación de la acción y recapturar dashboard-minimum-light.png, verificando que los nombres, métricas y estados sigan legibles.

## keep

Mantener métricas por método y denominador, atención manual separada, acceso a coordenadas/fuentes, ayudas breves y superficies nativas adaptativas de la familia.
