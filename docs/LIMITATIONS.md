# Límites conocidos

- Solo DOCX, hasta 40 sujetos y una referencia. XLSX, PDF/OCR, genealogía, comparación perceptual e informes PDF aplazados.
- No render de Word, semántica, paráfrasis, plagio, autoría o dirección de copia. Sin índice multicriterio, categorías calibradas ni prioridad estadística.
- Extrae un subconjunto OOXML por relaciones raíz/principal. No resolución completa de estilos, listas, oculto heredado, notas, campos dinámicos, XML alternativo o recursos de relaciones anidadas no soportadas. ZIP64, multipartes, cifrado, macros, nombres ZIP con % y codificaciones XML fuera de UTF-8/UTF-16 con BOM se rechazan/no soportan.
- Comparación textual: cuerpo actual, inserciones incluidas, eliminaciones/oculto explícito fuera; 3-gramas únicos dentro de párrafos. Unión vacía no disponible. No LCS o alineación completa.
- Evidencias acotadas: hasta 200 3-gramas/IDs/recursos en A, hasta 2000 propiedades A, primeras 8 ubicaciones de coincidencia donde se indica, hasta 20 diferencias de párrafo por lado. Las métricas textuales usan los conjuntos completos dentro del límite de 100000 tokens, no solo los hallazgos visibles.
- Inspector: hasta 2000 propiedades, 1000 segmentos/bloques; segmentos abreviados a 12000 caracteres y partes XML a 100000. El origen con tokenStart centra el contexto en el rango seleccionado. JSON conserva los modelos extraídos completos.
- Presupuestos iniciales revisables en REQUIREMENTS; timeout cooperativo, no interrupción forzada de cada llamada del sistema. Sin fuzzing integral ni validación adversarial universal.
- SHA-256, fechas y atributos no son anonimización ni cadena de custodia legal. Estabilidad observable no detecta a un adversario capaz de restaurar todos los atributos del archivo. Metadatos son declaraciones.
- Proyecto contiene copias completas; eliminar archivos no equivale a borrado seguro. Sin autosave oculto. Reapertura requiere schema/parser/configuración compatibles.
- CSV neutraliza prefijos clásicos; no garantía sobre transformaciones posteriores en todos los programas de hojas de cálculo.
- Interfaz española y cadenas localizables; inglés completo pendiente. Control UI automático incompleto por entorno, detalles en VALIDATION.
- Bundle temporal de desarrollo fuera del Escritorio para evitar metadatos de iCloud; dist/Astaroth.app puede dejar de resolver si macOS limpia /private/tmp. Regenerar con el script; el ZIP es la entrega durable.
- Distribución preliminar pública y firma ad hoc, sin Developer ID ni notarización. macOS 14 es target de compilación, solo macOS 27.3 probado.

## Límites de la ampliación 0.3

Pasajes: 64 posiciones por grupo en B, 250000 candidatos, 4000 rangos, dos millones de comprobaciones de extensión, 500 pasajes y 8 MiB de texto retenido. Se omiten semillas cuya extensión no termina en el presupuesto y párrafos sin alineación Unicode verificable. Se declara vista parcial; Jaccard usa conjuntos completos dentro de sus propios límites. Pasajes completos significa rangos consecutivos verificados, no cobertura exhaustiva del documento.

Corpus: 64 MiB de fuentes, 128 MiB de modelos extraídos cuando hay más de tres archivos y 500000 tokens indexados; 120 s cooperativos para pares. Frecuencia: primeros 200 grupos compartidos y denominador de documentos indexados correctamente. No descuento automático por frecuencia.

Cuaderno: 2000 eventos, notas de 4000 caracteres y 8 MiB serializados en total. Autor declarado, sin firma o identidad verificada. Historial no criptográficamente sellado; validación de coherencia no equivale a cadena de custodia. Una referencia retirada o distinta deja anotaciones históricas. JSON conserva eventos; CSV cuenta contextos activos.

Miniaturas: PNG/JPEG/GIF/TIFF/HEIC soportados por ImageIO, primer fotograma, dimensiones hasta 40000 y 40 millones de píxeles, salida de 256 píxeles y 1 MiB. No SVG/PDF/OLE. Timeout/cancelación cooperativos, no interrupción forzada de llamadas nativas.
