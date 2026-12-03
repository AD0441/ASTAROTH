# Contrato 0.4 · imágenes e informe

Ampliación autorizada: comparación visual de imágenes reescaladas, comprimidas o recortadas; informe de revisión legible y exportable. PDF nativo, local, sin dependencias o red adicionales.

- Identidad SHA-256 conservada y separada de candidatos visuales. Hash perceptual DCT de 63 bits y regiones de muestreo explícitas; distancia de bits, nunca probabilidad de copia. No calibración estadística ni promesa sobre cualquier recorte.
- Primer fotograma raster con orientación normalizada, blanco bajo transparencia, hasta 256 píxeles. Reutilizar límites de ImageIO existentes. Máximo 32 recursos por lado y 256 candidatos retenidos; errores/ausencias/límites visibles y cancelación sin sustituir resultados anteriores.
- El par activo conserva opcionalmente el resultado visual; reapertura reconstruye desde originales y verifica. Proyectos anteriores siguen abriendo.
- PDF con método, cobertura, fuentes/hashes, métricas, pasajes originales, evidencias, resultados visuales y anotaciones manuales separadas. Hasta 200 páginas / 16 MiB de texto; si se excede, falla sin reemplazar un archivo previo. Sin truncado silencioso de pasajes.
- Controles sintéticos propios de reescalado/JPEG/recorte, imágenes diferentes, poco detalle, inválidas, persistencia alterada, paginación y texto PDF. Revisión visual acotada y CI antes de entrega.

## Método y procedencia

Implementación propia `visual-dct-1`, inspirada en el diseño general de firmas perceptuales DCT descrito por [pHash](https://phash.org/docs/design.html). No usa su código, biblioteca ni umbrales; no afirma compatibilidad con sus firmas. Se eliminó la componente DC y se comparan 63 coeficientes con su mediana. Distancia máxima 10, sin calibración estadística. Se prueban 31 regiones fijas: completa, cuadrados de 75 %/50 % en nueve posiciones, y bandas de 75 %/50 % en tres posiciones por eje. Se contrasta completa/completa o completa/región, no región/región. Varianza gris mínima 25; poco detalle aparece como no disponible. SHA-256 conserva su significado independiente.

La decodificación usa [ImageIO](https://developer.apple.com/documentation/imageio/cgimagesourcecreatethumbnailatindex(_:_:_:)); la paginación nativa usa [CoreText y su rango visible](https://developer.apple.com/documentation/coretext/ctframegetvisiblestringrange(_:)). Las firmas se reconstruyen al abrir el proyecto: una diferencia de decodificación o aritmética entre macOS/arquitecturas puede impedir verificar un resultado guardado; no hay promesa de portabilidad entre todas las versiones. No se envían documentos a servicios externos.

`script/make_visual_docx.py` genera controles propios con CoreGraphics/ImageIO. Son inventarios OOXML programáticos; no documentos nuevos creados en Word ni controles de disposición gráfica. Las pruebas cubren ejemplos concretos de reescalado, JPEG, recorte central, patrón distinto, gris plano e imagen inválida; no estiman sensibilidad ni tasa de falsos positivos.
