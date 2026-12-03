# Revisión documental del sistema · 0.4

disposition: pass — extensión ordinaria; sin cambio de mundo ni nuevos tokens globales.

## Alcance y autoridad

Revisión del sistema construido en `dce0168195b4f0a192b884b16ad8cec853deea76`, posterior al dictamen independiente `finish-review.md` (`ship`, sin correcciones materiales). Se aplica el mundo macOS Operate/Read incumbente de `PRODUCT.md` y `DESIGN.md`. El encargo amplía Recursos con candidatos visuales, ayuda «?» e informe PDF legible, manteniendo fuentes y anotaciones. No constituye una nueva dirección, composición de referencia o sustitución de identidad.

Se leyó la referencia Impeccable `reference/document.md` y la regla del skill de no reparar deriva como efecto lateral. Esta revisión conserva `DESIGN.md` y la ausencia incumbente de `.impeccable/design.json`; escribe únicamente este informe.

## Evidencia comprobada

- `PRODUCT.md`, `DESIGN.md`, `docs/RELEASE_0_4.md` y la evidencia 0.4 de `docs/VALIDATION.md`: coinciden en procesamiento local, identidad exacta separada de parecido perceptual y revisión humana sin veredicto automático.
- Las cinco capturas finales se abrieron: `visual-wide-light.png`, `visual-minimum-light.png`, `visual-help-light.png`, `notebook-light.png` y `visual-wide-dark.png`. Confirman listas, división maestro/detalle, fuentes A/B, acento adaptativo, controles de sistema y ayuda contextual. El mínimo conserva el menú de dimensiones y el detalle desplazable.
- Se inspeccionaron los cinco raster finales existentes `/private/tmp/astaroth-v04-pdf-final-{1…5}.png`, correspondientes al ejemplo `docs/examples/Revision-visual-sintetica.pdf` según el finish. El informe conserva jerarquía, columna de lectura, identificación de fuentes, hashes monoespaciados, método, cobertura y nota manual. No se volvió a exportar ni renderizar.
- Lectura estática de `VisualComparisonView.swift`, `ResourcePreview.swift`, `ContextualHelp.swift`, `NotebookViews.swift`, `ComparisonTabs.swift` y `ReviewPDF.swift`: los patrones observados corresponden a controles SwiftUI/CoreText existentes y extensiones locales de lectura. La región discontinua y su explicación identifican una muestra fija, sin presentar un borde de recorte inferido.
- `docs/evidence/v04-qa-code-equivalence.json` vincula QA con producción: UUID compilado común, 40 secciones de archivo iguales; la diferencia se limita al identificador/preferencias y firma QA. `v04-package.json` declara 0.4.0/build 5, arm64, ejecutable instalado idéntico al archivo y SHA-256 `ae1949a4a91ba6a0b4d6ebaee1ce3c47dcf0d9586e6c6fd075c06cd4f795bd58`. Son comprobaciones documentales de esa evidencia, no una nueva verificación del binario instalado.

No se ejecutaron la app, pruebas ni automatización de UI en esta revisión.

## Comparación con el sistema incumbente

| Contrato | Sistema construido | Dictamen documental |
|---|---|---|
| Superficies semánticas y petróleo adaptativo | Claro/oscuro con listas, divisores y selectores nativos | Reutiliza el mundo existente |
| Tipografía de sistema y monoespaciado funcional | Títulos, cuerpo, captions y hashes A/B | Sin familia o escala global nueva |
| Inventario seleccionable y acceso al origen | Lista de candidatos, miniaturas A/B y Abrir origen A/B | Extensión del patrón de evidencias |
| Medida de lectura y ventana mínima | Detalle desplazable; dimensiones pasan a menú en mínimo | Adaptación compatible |
| Ayuda nativa y acciones explícitas | Botón de pregunta con popover, ejemplo y límite | Patrón contextual compartido; sin componente visual ajeno |
| Hecho observado separado de interpretación | Distancia de bits, límites, cuaderno e informe con anotación manual | Mantiene autoridad y significado |
| Informe legible | A4 de 595 × 842 pt, margen horizontal 54 pt; Helvetica/Helvetica-Bold 26/15/11.5 pt, Menlo 9 pt | Parámetros locales de exportación, sin promoverlos a tokens de la app |

Las distancias de 12/16/20 pt del detalle, el límite de miniatura de 300 × 200 pt y el popover de 350 pt son medidas de componentes concretos. No requieren modificar el ritmo global documentado ni crear otra paleta, material, forma o gramática de movimiento. La marca geométrica y autoría permanecen en la sidebar.

## Deriva preexistente separada

1. `.impeccable/design.json` no existe en el árbol actual ni en el commit 0.3 `104da62`. No se puede afirmar que haya sido leído o actualizado. Su ausencia es deuda de documentación previa, no un cambio introducido por 0.4; no se genera dentro de esta extensión.
2. `DESIGN.md` conserva encabezados propios (`Superficies`, `Tokens`, `Interacción`, `Autoridad`) y carece de frontmatter y de las ocho secciones canónicas de la referencia actual. El contenido coincide con `104da62` y el diff de trabajo está vacío. No se migra ni se reemplaza sin encargo de actualización documental.
3. La enumeración de navegación de `DESIGN.md` no incluye Cuaderno ni Matriz, incorporados antes de 0.4. La implementación mantiene el mismo patrón nativo y estas superficies no exigen otro mundo visual.
4. El pie «1 anotaciones visibles · 1 registros históricos» reproduce una pluralización de `NotebookViews.swift` ya presente en `104da62`; coincide con el hallazgo menor del finish. No afecta este dictamen ni se modifica.

## Handoff

No se necesitan nuevos tokens ni cambios de sistema para entregar 0.4. Se conserva `DESIGN.md` intacto y no se crea el sidecar ausente. La documentación de entrega puede enlazar el finish y este informe, conservando las limitaciones de aceptación ya registradas: estas capturas y el PDF sintético no acreditan VoiceOver, navegación integral por teclado, paneles de guardado/exportación, todos los estados ni corpus máximo. La firma es ad hoc y el paquete no está notarizado.
