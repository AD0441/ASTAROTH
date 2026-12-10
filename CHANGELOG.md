# Changelog

## 0.8.0 · 2026-12-10 · Espacio de revisión
- Rediseño de los seis destinos con cabeceras, filtros y superficies de lectura comunes.
- Archivos A/B y referencia visibles; cobertura de palabras y similitud por grupos separadas.
- Inspector de origen desde las métricas, tabla de pasajes y lectura A/B; accesos a origen y anotación junto al fragmento.
- Disposición compacta con origen desplegable, inventario buscable y cuaderno con historial.
- Corrección del desplazamiento de cabecera/barra lateral en Matriz al reducir la ventana.
- Conservación de notas al navegar; protección de rangos e informes visuales al elegir documentos; N/D explícito.
- Motor, parsers, esquema e informes conservados. 140 pruebas / 21 suites Debug y Release; 17 capturas nativas y revisión independiente.

## 0.7.0 · 2026-12-05 · PDF y lectura A/B
- Entrada PDF seleccionable, pares PDF/PDF y Word/PDF, con referencias textuales compatibles.
- Página original, resaltado verificable, ampliación, navegación y ayudas; enlaces y acciones inertes.
- N/D ante falta de texto, cobertura de páginas y referencias parciales explícita; sin diferencias inferidas de la paginación.
- Esquema 4 y compatibilidad 1/2/3; JSON/PDF/CSV con fuentes y cobertura de referencia.
- 140 pruebas / 21 suites Debug y Release, mutación y arnés nativo. Dos ejemplos íntegramente sintéticos.
- Sin OCR, reconstrucción de columnas, citas automáticas ni análisis semántico.

## 0.6.0 · 2026-12-04 · Revisión localizada
- Resumen global compacto, filtros compartidos con matriz y par activo identificado.
- Valores y fórmulas originales A/B con procedencia técnica plegable.
- Cobertura de palabras por documento: unión de posiciones, base por lado y exclusión explícita de referencia.
- Rangos Excel elegidos de igual tamaño, hasta 20 × 20 posiciones; valores, fórmulas y patrones separados.
- Persistencia verificada y PDF/JSON/CSV; dos proyectos sintéticos reproducibles.
- 130 pruebas / 20 suites Debug y Release locales y CI; regresiones para cachés vacías, carga de fuentes, cancelación y compatibilidad histórica.

## 0.3.0 · 2026-12-03 · Revisión y corpus
- Pasajes consecutivos completos con rangos A/B, referencia visible y lectura por páginas.
- Cuaderno con notas/estados/marcadores manuales e historial por contexto; apertura de la evidencia anotada y descarte de borradores.
- Matriz de hasta 40 sujetos, métricas brutas/ajustadas, frecuencias y exportación de pares.
- Texto informativo y referencia con contraste reforzado, conservando subrayado y apariencia nativa.
- Miniaturas raster ImageIO acotadas; se conserva identidad exacta SHA-256, sin comparación perceptual.
- Esquema 2 compacto reconstruido desde originales y lector de esquema 1, validación y límites antes de publicar cambios.
- 67 pruebas / 11 suites Debug y Release; controles programáticos y tres documentos recién creados en Word 16.107.
- Correcciones de coherencia Unicode, orientación A/B, referencia histórica, denominadores, cancelación e historial.

## 0.2.1 · 2026-12-02 · Compatibilidad
- Expresión CSV dividida y tipada para compilar con Swift 6.2.4 además de Swift 6.4.2, sin cambiar el formato ni el método.
- Cierres explícitos en el nombre del proyecto evitan un fallo interno de IRGen de Swift 6.2 al convertir métodos aislados.
- CI Swift 6.2.4 completa y revisión visual independiente aprobadas dentro del alcance registrado.
- Se conserva 0.2.0 como entrega preliminar histórica; la descarga recomendada pasa a 0.2.1.

## 0.2.0 · 2026-12-02 · Preliminar
- Dashboard con similitud bruta/ajustada, referencia y cobertura por dimensión.
- Pestañas Resumen, Texto, Estructura, Metadatos, Identificadores, Recursos y Edición.
- Fragmentos A/B con contexto y acceso a la fuente; tablas de propiedades, marcas y recursos exactos.
- Botones «?» con explicaciones sencillas, ejemplos y límites en análisis e inspector/evidencias.
- Cola nativa de apertura de archivos, instalador que conserva un respaldo y ejemplo público sintético.
- 37 pruebas en 6 suites Debug/Release; CI y presentación de la familia.
- Firma ad hoc. Revisión visual final limitada por sesión macOS bloqueada; no notarización.

## 0.1.0 · 2026-12-02 · Preliminar local
- Adquisición DOCX de solo lectura, hashes y límites de contenedor/XML.
- Inspección con procedencia de texto/revisiones/oculto explícito, propiedades, identificadores, bloques y recursos soportados.
- Comparación determinista por dimensiones, ajuste textual con referencia y evidencias localizables.
- Proyecto autocontenido atómico, validación al reabrir y exportación JSON/CSV.
- Interfaz SwiftUI nativa, marca reproducible, apariencia adaptativa y scripts Run/test/build.
- Protección de cierre/salida, contexto para tokens en párrafos largos, límites visibles y progreso indeterminado cuando no hay fracción conocida.
- Empaquetado ZIP fuera de metadatos del Escritorio sincronizado; firma ad hoc verificada al reextraer.
- 31 pruebas Debug/Release y benchmark sintético en M1 8 GB; alcance de UI parcial registrado.
- Propuesta de dashboard, pestañas y evolución visual documentada, todavía sin implementar.
