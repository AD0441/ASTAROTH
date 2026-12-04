disposition: ship

Alcance: ampliación Operate del mundo macOS vigente; sin comp aprobado, roll/seed ni QUALITY BAR aplicables. Inspeccionadas las nueve capturas requeridas y únicamente las páginas PDF Word 02/14 y Excel 02/05; muestreadas cuatro superficies SwiftUI. No se ejecutaron interacción, accesibilidad, tests, detector, render ni nuevas capturas en esta revisión.

## persistence

pass. PRODUCT.md existe y recoge las capacidades 0.6 en validación; docs/RELEASE_0_6.md conserva THESIS, OWN-WORLD, STORY, FIRST VIEWPORT y FORM. DESIGN.md conserva el mundo observado: NavigationSplitView, fondos semánticos, tipografía sistema, controles y sello de familia. Su inventario de navegación quedó incompleto: enumera cuatro destinos, mientras las capturas incluyen también Cuaderno y Matriz; es deuda documental preexistente, no cambio del mundo. El acento oscuro en código usa componentes redondeados (0.51, 0.71, 0.77), con desviación aproximada de un nivel RGB respecto de #82B4C4; no constituye deriva visual material. No hay sidecar aportado: no se exige aprobación de un comp en esta ampliación ordinaria. Estado/spec/diffs de reproducción no aplican.

Evidencia válida: dashboard-minimum-light.png, dashboard-wide-light.png, evidence-ab-light.png, ranges-wide-light.png, ranges-minimum-light.png, word-coverage-light.png, dashboard-dark.png, ranges-dark.png y ranges-help-dark.png. Todas muestran la superficie que anuncian, con comienzo y chrome de ventana reconocibles. Los márgenes exteriores negros corresponden al screencapture de ventanas, no a regiones vacías del contenido. Las escalas y el reflujo son compatibles con capturas Retina de ventana mínima/amplia; no se midió la ventana viva.

## fidelity

| Elemento / promesa | Estado | Evidencia |
| --- | --- | --- |
| TYPE / OWN-WORLD | match | Jerarquías title/headline/body/caption de SwiftUI; cifras legibles y monoespaciado reservado a datos y procedencia. La tipografía sistema pertenece al contrato macOS. |
| MATERIAL / OWN-WORLD | match | Controles nativos, separadores, tabla, listas y superficies semánticas. Sin material físico fingido ni placas raster prometidas. |
| GROUND / OWN-WORLD | match | Gris semántico claro y superficies oscuras diferenciadas; petróleo adaptativo contenido en marca, símbolos y selección. No hay comp del cual exigir igualdad de píxeles; la autoridad es el mundo semántico contratado. |
| THESIS: explicar desde la fuente | match | evidence-ab-light identifica A/B, archivo, celda, valor y apertura del origen antes de Procedencia técnica. EvidenceSourcePanels verifica el hash al resolver el nombre. |
| STORY: corpus → par → fuentes → revisión → informe | match | El resumen ofrece Revisar y acceso a matriz/cuaderno; la evidencia muestra las dos fuentes y la anotación manual separada; las páginas PDF muestreadas conservan contexto, método y límites. El recorrido no fue ejecutado por este revisor. |
| FIRST VIEWPORT: más pares visibles | match | Ambas capturas claras y dashboard-dark presentan seis pares antes de detalles plegados; la tabla conserva estado, denominador y acción. El espacio restante es extensión de tabla nativa, no tarjetas decorativas. |
| FORM: A/B amplio y consecutivo estrecho | adaptation | A/B están juntos en evidence-ab-light y ranges-wide-light/dark; ranges-minimum-light apila cuadrículas y mantiene controles A/B. Esta adaptación está autorizada explícitamente por FORM; SpreadsheetRangeViews usa ViewThatFits y ScrollView para continuar debajo del borde visible. |
| Cobertura por documento | match | word-coverage-light distingue A 18/18 y B 18/20, explica párrafos cortos y referencia, y separa cobertura de Jaccard. Word PDF 02 conserva también el ajuste 9/9 y 9/11 con bases explícitas. |
| Rangos Excel | match | Selecciones A1:C3/A4:C6 y cuadrículas rotuladas por lado/hoja/rango; ocho iguales y una posición sin valores. Selector independiente de valores/fórmulas/patrones; inspector de lectura completa en el código muestreado. Excel PDF 02/05 conserva alineación, ausencias y método. |
| Ayuda / límites / verdad | match | ranges-help-dark explica posición relativa, límite 20×20 y ausencia de recálculo/inferencia. El corpus se identifica como sintético en títulos/anotaciones y PDF Word 14. No se presentan probabilidades de plagio ni veredictos automáticos. |

El primer viewport se recuerda como una mesa de revisión: corpus, método, pares y acción concreta. No hay elemento prometido ausente o contradicho en las superficies inspeccionadas.

## ceiling

reached para el alcance observado. Se emplean los recursos nativos pertinentes: split view, tabla densa, controles segmentados, disclosures, ayudas ancladas, símbolos SF coherentes y adaptación claro/oscuro. La ausencia de animación ornamental sigue DESIGN.md; no corresponde exigir un gesto web ni cambiar la composición familiar. El piso de acabado no muestra kickers, rejillas de tarjetas, sombras duras, texto degradado ni iconos Unicode usados como sistema. El popover de ayuda mantiene su texto dentro de la ventana y se vincula a una pregunta concreta.

Límites: las capturas no prueban navegación por teclado, foco, estados transitorios, contraste numérico ni todos los tamaños intermedios. Se observaron estados y ayudas presentes y se muestreó el soporte de lectura completa, accesibilidad y carga/error en SwiftUI; no equivale a una auditoría de accesibilidad. El detector previo informado carece de cobertura SwiftUI y no se cuenta como tal. Los 130 tests Debug/Release, CI y equivalencia Mach-O corresponden al paquete del padre, no a comprobaciones ejecutadas aquí. No se afirma haber visto las 31 páginas de los informes; el juicio PDF se limita a las cuatro páginas listadas.

## material_fixes

Ninguno dentro del alcance visual 0.6 revisado. La enumeración antigua de navegación en DESIGN.md y el redondeo del acento quedan informados como deriva preexistente no material; no se han reparado ni convertido en cambios de UI.

## keep

Conservar la densidad útil del resumen, la fuente A/B antes del detalle técnico, los denominadores separados y el lenguaje factual, junto con los controles, fondos y sello macOS de la familia.
