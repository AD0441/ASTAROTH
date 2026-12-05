# Contrato 0.7 · entrada PDF y lectura A/B

Autorizado por «ok, sigue con lo que propones» el 2026-12-05. Consolidar controles Word/Excel y flujos de archivo; incorporar PDF con texto seleccionable y visor A/B. Sin OCR, citas automáticas, análisis semántico ni conclusiones de plagio.

## Método y límites

- Parser `pdf-text-1`: PDFKit desde bytes adquiridos de solo lectura, SHA-256. Rechazar PDF cifrado, inválido y presupuestos excedidos. Hasta 300 páginas, 1 millón de caracteres UTF-16 por página, 4 millones en total y 32 MiB originales. Tiempo cooperativo de 60 s; PDFKit no permite interrumpir internamente una llamada síncrona. Sin ejecutar acciones/enlaces, adjuntos ni JavaScript.
- Un segmento textual por página; orden de lectura de PDFKit, sin recomponer columnas, guiones, tablas ni omitir cabeceras. Grupos de tres palabras dentro de cada página PDF o párrafo DOCX, nunca entre páginas. Normalización `text-1` existente. DOCX/PDF y PDF/PDF comparables por texto; Excel conserva métodos separados. Referencia DOCX o PDF compatible para texto.
- Páginas sin texto extraíble declaradas como cobertura parcial, sin afirmar que están vacías o escaneadas. No inferir ausencia de coincidencias de la falta de texto. Coordenadas de página e intervalos UTF-16 trazables para resaltar únicamente rangos verificados, incluso con palabras repetidas. Original y texto extraído siempre distinguibles.
- Proyectos con PDF: esquema 4; campos nuevos opcionales, lectores históricos 1/2/3 conservados. Reconstruir y verificar al abrir; no cambiar resultados/IDs históricos DOCX/XLSX. PDF/JSON/CSV incluyen formato, fuentes y límites. Sin declarar comparables estilos o rastros Word con páginas PDF.

## Interfaz y continuidad

THESIS: leer una coincidencia en su página original. OWN-WORLD: macOS semántico, sistema tipográfico, acento petróleo y sello familiar existentes. STORY: incorporar → comprobar cobertura → comparar → recorrer pasajes A/B → anotar → guardar/exportar. FIRST VIEWPORT: par y pasaje seleccionados, navegación anterior/siguiente y fuente por página sin perder bases o referencia. FORM: visor PDF nativo contenido en puente AppKit mínimo; A/B juntos en ancho y consecutivos en estrecho, detalles técnicos plegables y ayudas simples.

No renderizar DOCX con paginación inventada: su lado conserva el texto fuente verificable. El resaltado PDF será de la selección actual sin modificar originales; acciones y enlaces del visor deshabilitados. Carga/error explícitos y cancelación sin publicar estado parcial.

## Aceptación

Controles PDF sintéticos: multipágina, saltos de línea, Unicode, repetidos, página sin texto, cifrado, corrupto, límites y cancelación; texto y posiciones exactos, Word/PDF y PDF/PDF, referencia, matriz, persistencia/tamper, exportaciones e historial 1/2/3. Ampliar controles de editores reales si las apps están disponibles, registrando autoría y alcance reales. Comprobar guardado/reapertura/exportación/cierre mediante flujos nativos, teclado en superficies nuevas y revisión visual amplia/mínima/clara/oscura. Pruebas Debug/Release, mutación y revisión independiente antes de instalación/publicación. Conservar solo las dos últimas versiones al cerrar la entrega.
