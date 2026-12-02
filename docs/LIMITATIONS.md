# Límites conocidos

- Solo DOCX, dos sujetos y una referencia. XLSX, PDF/OCR, matrices, genealogía e informes PDF aplazados.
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
- Firma ad hoc local, sin distribución ni repositorio remoto. macOS 14 es target de compilación, solo macOS 27.3 probado.
