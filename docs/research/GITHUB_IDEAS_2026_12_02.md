# Ideas de GitHub para ASTAROTH · 2026-12-02

Encargo: investigar mejoras antes de continuar las etapas 1 (aceptación del MVP) y 2 (lotes/matriz). Referencia local: ASTAROTH 0.2.1, código 3cfe76e, documentación 2e2f82d. Revisión de documentación y código público; los proyectos externos no se instalaron ni ejecutaron. Esta comparación propone trabajo, no certifica capacidades ni autoriza incorporaciones de código.

## Conclusión
La siguiente mejora debe facilitar comprender y documentar cada comparación. El dashboard y las siete pestañas ya existen; el salto está en agrupar coincidencias, explicar el efecto de la referencia, mostrar qué comparte cada documento y conservar la revisión humana. La matriz debería construirse sobre esa base y un índice reutilizable por documento.

Dolos y JPlag se orientan a código fuente. Sus interacciones son referencias útiles; sus resultados y umbrales no validan automáticamente prosa académica en español.

## Qué tenemos y qué cambiaría

| Prioridad | Mejora propuesta | Diferencia respecto a 0.2.1 | Evidencia de referencia |
|---|---|---|---|
| Alta | Fragmentos continuos y navegación enlazada A/B | Hoy se emite un hallazgo por 3-grama, hasta 200, y el visor usa la primera ubicación. Agrupar ocurrencias consecutivas comprobadas, destacar su rango completo y añadir anterior/siguiente. Mantener los 3-gramas subyacentes y el acceso al XML. | [Fragment de Dolos](https://github.com/dodona-edu/dolos/blob/61fa515d9a545b3e3e5967a80e0293613476ae9e/core/src/algorithm/fragment.ts), [visor JPlag](https://github.com/jplag/JPlag/blob/3ee7de912b90ef82462fa1fbe0a57aa48b4e8f15/docs/7.-Report-Viewer.md#comparison-comparison). |
| Alta | Referencia común visible en el propio fragmento | Ya existe descuento textual y una etiqueta/disclosure. Añadir una marca visual «También está en la referencia», con opción de mostrar/atenuar esos tramos y acceso a su origen. Color acompañado de texto/icono. Conservar bruto y ajustado. | [Base code en JPlag](https://github.com/jplag/JPlag/releases), [plantillas en Dolos](https://github.com/dodona-edu/dolos/blob/61fa515d9a545b3e3e5967a80e0293613476ae9e/docs/docs/running.md#ignoring-template-code). |
| Alta, esfuerzo acotado | Proporciones separadas de A y B | Jaccard simétrico no expresa por sí solo la proporción de grupos de cada documento que aparecen en el otro. Los denominadores necesarios ya están en TextMetric. Mostrar ambas medidas con nombre, fórmula y ayuda, sin reemplazar Jaccard. | [Métricas por documento en JPlag](https://github.com/jplag/JPlag/blob/3ee7de912b90ef82462fa1fbe0a57aa48b4e8f15/docs/7.-Report-Viewer.md#comparison-comparison). |
| Alta para uso docente | Cuaderno de revisión | Incorporar estado manual —sin revisar, requiere contraste, explicado por referencia—, notas y marcadores. Separar las observaciones inmutables del motor de las anotaciones del revisor; registrar autor y cambios. Exportar ambas capas claramente identificadas. | [Etiquetas/comentarios y usuario en Autopsy](https://github.com/sleuthkit/autopsy/blob/cb3dacdcad67abe7cf863c74f10dcdb8e25a5c21/Core/src/org/sleuthkit/autopsy/datamodel/ContentTagNode.java). |
| Esencial en etapa 1 | Corpus con historia conocida | Ampliar las 27 fixtures/37 pruebas con escenarios producidos mediante pasos documentados en editores reales. Contrastar resultados esperados con lo extraído y las pérdidas de rastros. | [Protocolo DOCX](https://github.com/InterTechSA/docx-edit-trail-analyser/blob/master/README.md#controlled-corpus-and-ground-truth), [validador Open XML SDK](https://github.com/dotnet/Open-XML-SDK/blob/431ab05cf160248cc3885a4a766026d4f8243792/src/DocumentFormat.OpenXml.Framework/Validation/OpenXmlValidator.cs). |
| Media | Inspector con mapa de partes y rutas legibles | Ya hay inventario ZIP y cobertura. Añadir tipo de parte, relación, estado de lectura y qué quedó fuera. Presentar rutas como cuerpo/tabla/fila/celda/párrafo conservando la ruta técnica original. | [OfficeDissector](https://github.com/grierforensics/officedissector), [representación por bloques de Docxodus](https://github.com/JSv4/Docxodus/blob/main/docs/architecture/ir_diff_engine.md). |
| Media; perceptual posterior | Miniaturas comparables de recursos | Hoy Recursos muestra SHA-256, rutas y bytes. Añadir vistas A/B de imágenes raster soportadas, dimensiones y origen. Evaluar por separado similitud visual aproximada para imágenes recodificadas. | [imagededup](https://github.com/idealo/imagededup). |
| Base de etapa 2 | Matriz navegable con contexto y cálculo reutilizable | Añadir frecuencia de elementos en el corpus, filtros y estado de cada par. Reutilizar extracción e índices; almacenar pares con identidad/configuración verificables. Distinguir pendiente, error y no disponible de un cero calculado. | [Opciones de frecuencia Dolos](https://github.com/dodona-edu/dolos/blob/61fa515d9a545b3e3e5967a80e0293613476ae9e/docs/docs/running.md#ignoring-template-code), [report viewer JPlag](https://github.com/jplag/JPlag/blob/3ee7de912b90ef82462fa1fbe0a57aa48b4e8f15/docs/7.-Report-Viewer.md), [snapshots de Docxodus](https://github.com/JSv4/Docxodus/blob/main/docs/architecture/ir_diff_engine.md). |

## Decisiones importantes

### Agrupación de fragmentos
Dolos mantiene rangos emparejados y permite extenderlos cuando las posiciones consecutivas de ambos lados lo justifican. Adaptaría esa idea con ubicaciones originales de ASTAROTH, sin inferir alineación de párrafos distintos.

Los bloques no deben reconstruirse solo desde los primeros 200 hallazgos ordenados alfabéticamente: esa lista puede omitir elementos intermedios. Se necesita un índice de posiciones anterior al límite visual, con presupuestos y cobertura explícitos. Los límites de ocurrencias también deben conservarse o declararse. La agrupación de presentación puede coexistir con Jaccard actual; una futura métrica nueva deberá versionarse por separado.

Docxodus aporta la idea de bloques tipados y anclajes de párrafo/celda. Un diff entre dos archivos no es la revisión histórica que uno de ellos conservó. ASTAROTH debe distinguir «diferencia calculada entre A/B» de «cambio guardado dentro de A».

### Proporciones por documento
Con el método vigente pueden calcularse:
- A presente en B: grupos únicos compartidos / grupos únicos de A.
- B presente en A: grupos únicos compartidos / grupos únicos de B.

En el ejemplo público actual: 100/139 = 71,9 % para A y 100/138 = 72,5 % para B, frente al Jaccard 100/177 = 56,5 %. Son proporciones de conjuntos de 3-gramas, no porcentajes de palabras, autoría o copia. Un denominador vacío sigue siendo no disponible. JPlag usa cobertura de tokens; esta adaptación de ASTAROTH tiene una definición distinta y necesita su propia etiqueta.

### Referencia y frecuencia en el corpus
Dolos permite excluir plantillas y elementos que aparecen en muchos archivos. Tomaría su capacidad de contextualización. Mostraría inicialmente «aparece en 18 de 24 documentos» y una política de exclusión explícita, preservando el resultado bruto. La frecuencia por sí sola no demuestra que el contenido sea una plantilla: también puede existir material compartido por muchos trabajos. Cada ajuste debe ser visible y reproducible.

### Cuaderno de revisión
Finding seguiría representando un hecho calculado, con su ID y fuentes. Una capa aparte guardaría ReviewAnnotation vinculada al proyecto, comparación y hallazgo: estado, nota, marcador, autor y fechas. Nunca modificar la evidencia original para reflejar una opinión. Requiere migración/versionado del proyecto y pruebas de que anotar no altera hashes, métricas ni fuentes.

### Pruebas con historia conocida
Escenarios mínimos sugeridos:
1. Dos archivos nuevos desde una misma plantilla, escritos de forma independiente.
2. Un fragmento copiado, con y sin cambios de formato.
3. Reordenar párrafos y dividir/unir un párrafo, conservando el texto.
4. Cambios controlados conservados, aceptados y rechazados.
5. Misma plantilla con distintos nombres de autor.
6. Guardado sin editar y limpieza de metadatos mediante herramientas del editor.
7. Misma imagen guardada de nuevo con otra compresión.
8. Exportación desde Word, LibreOffice y Google Docs, registrando versiones y procedimiento.

Declarar primero las acciones y resultados esperados; conservar archivos antes/después, hashes y entorno. Medir aciertos de extracción y falsas inferencias dentro del corpus, sin extrapolar una tasa de detección de plagio.

El proyecto docx-edit-trail-analyser describe un protocolo Word-native, pero su checklist aún marca como pendiente la creación/evaluación de ese corpus. Hay descripciones que sugieren un estado más avanzado; no tomo sus cifras o categorías como validación independiente. Su valor aquí es el diseño experimental. OpenXmlValidator puede ser un contraste de conformidad OOXML en desarrollo, con versión/formato elegidos explícitamente; no verifica autoría ni garantiza el renderizado de Word.

### Imágenes
Empezar por miniaturas seguras y comparación exacta existente. Una prueba perceptual posterior requiere decodificación acotada, corpus específico, distancias/umbrales explícitos y contraste visual humano. No equivaler cercanía de hash perceptual a identidad de bytes. No garantizar detección de recortes o transformaciones arbitrarias. El README de imagededup diferencia capacidades de hashing y redes; no trasladaría a un hash simple las capacidades de todo el paquete.

### Preparación de lotes
Separar snapshot adquirido, índice por documento, resultado por par y anotación humana. La clave de reutilización deberá incluir hashes A/B y referencia, versiones de parser/normalización/método y parámetros pertinentes; mantener los lados A/B porque las fuentes y algunos límites del resultado actual son direccionales. La verificación al reabrir debe seguir teniendo un contrato explícito.

Además del porcentaje, cada celda debe permitir ver el estado de análisis, el fragmento más extenso cuando exista un método implementado para medirlo y la presencia de referencia. Una agrupación de documentos puede facilitar navegación; no representarla como genealogía ni dirección de copia.

## Repositorios consultados y criterio de uso

Estado observado el 2026-12-02 mediante GitHub. Las licencias indicadas son metadatos declarados del repositorio, no un análisis de integración.

| Repositorio | Qué se leyó | Uso sugerido / cautela |
|---|---|---|
| dodona-edu/dolos | README, running.md y Fragment.ts | Agrupación de coincidencias, referencia y frecuencia; orientado a código fuente. MIT declarado. |
| jplag/JPlag | README y Report Viewer | Navegación enlazada, métricas por lado y filtros. GPL-3.0 declarada; usar ideas de interacción, sin asumir incorporación de su motor. Su README advierte limitaciones del modo texto. |
| JSv4/Docxodus | README e IR diff engine | Bloques, anclajes y snapshots reutilizables; proyecto .NET/WASM, MIT declarado. No implica equivalencia con extracción forense de ASTAROTH. |
| OfficeDev/Open-Xml-PowerTools | README | Referencia histórica de comparación DOCX; archivado y sin mantenimiento Microsoft. No elegirlo como dependencia nueva sin otro análisis. |
| grierforensics/officedissector | README | Inventario OOXML/relaciones y pruebas. Último push registrado en 2017; referencia conceptual, no propuesta de dependencia actual. |
| decalage2/oletools | README | Inventario de metadatos/objetos y separación de herramientas de inspección. Su foco de seguridad no convierte señales de archivo en evidencias de copia académica. |
| InterTechSA/docx-edit-trail-analyser | README/protocolo/limitaciones | Experimentos con transformaciones y supervivencia de rastros; estado Word-native no confirmado como completado. MIT declarado. |
| sleuthkit/autopsy | ContentTagNode.java | Etiquetas, comentarios y usuario vinculados a evidencia; referencia de flujo, sin incorporar la plataforma completa. |
| dotnet/Open-XML-SDK | README y OpenXmlValidator.cs | Contraste de esquema en herramientas de desarrollo, separado del producto nativo. MIT declarado. |
| idealo/imagededup | README | Miniaturas/comparación visual y evaluación de duplicados; Apache-2.0 declarado. No se ejecutó ni evaluó su precisión. |

## Identidades de fuentes representativas
- Dolos: commit 61fa515d9a545b3e3e5967a80e0293613476ae9e; fragment.ts blob f184d13228fba00e35a7e502d777ed2dd62c351b; running.md blob ea7501d284ec0a8bf62bb19f3832a7bf2c0fff09.
- JPlag: commit 3ee7de912b90ef82462fa1fbe0a57aa48b4e8f15; Report Viewer blob b797700ae326de6ee1df3f840426af5447f50f70.
- Open XML SDK: commit 431ab05cf160248cc3885a4a766026d4f8243792; OpenXmlValidator.cs blob 0142b0b044c1cb1540989c49e9ae4b424743a2a6.
- Autopsy: commit de búsqueda cb3dacdcad67abe7cf863c74f10dcdb8e25a5c21; lectura adicional en develop.
- Docxodus: ir_diff_engine.md en main, blob 27272c45a1a0d7b93fb0e115121457c3b9c496da.
- docx-edit-trail-analyser: README en master, blob c02907c4eddd36c4476b152a59754da62706b3a9.
- imagededup: README en master, blob e5470b40a4699d44c5ca34a8f13d2fd6ad550864.

## Orden recomendado para retomar el trabajo
1. Ampliar el plan de aceptación con corpus de historia conocida y observaciones esperadas.
2. Mejorar lectura por par: fragmentos continuos, navegación, referencia visible y proporciones por lado.
3. Añadir anotación humana separada y completar aceptación de guardado/exportación/cierre.
4. Diseñar índice y modelo de corpus; construir matriz navegable con estados y frecuencia visibles.
5. Profundizar recursos visuales, cobertura OOXML y formatos adicionales según prioridad.

Mantener SwiftUI, procesamiento local y fuentes verificables. Esta pasada solo crea el presente análisis; no cambia la aplicación, el roadmap existente ni la publicación existente.
