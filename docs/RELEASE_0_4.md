# Contrato 0.4 · imágenes e informe

Ampliación autorizada: comparación visual de imágenes reescaladas, comprimidas o recortadas; informe de revisión legible y exportable. PDF nativo, local, sin dependencias o red adicionales.

- Identidad SHA-256 conservada y separada de candidatos visuales. Hash perceptual DCT de63bits y regiones de muestreo explícitas; distancia de bits, nunca probabilidad de copia. No calibración estadística ni promesa sobre cualquier recorte.
- Primer fotograma raster con orientación normalizada, blanco bajo transparencia, hasta256píxeles. Reutilizar límites de ImageIO existentes. Máximo32recursos por lado y256candidatos retenidos; errores/ausencias/límites visibles y cancelación sin sustituir resultados anteriores.
- El par activo conserva opcionalmente el resultado visual; reapertura reconstruye desde originales y verifica. Proyectos anteriores siguen abriendo.
- PDF con método, cobertura, fuentes/hashes, métricas, pasajes originales, evidencias, resultados visuales y anotaciones manuales separadas. Hasta200páginas/16MiB de texto; si se excede, falla sin reemplazar un archivo previo. Sin truncado silencioso de pasajes.
- Controles sintéticos propios de reescalado/JPEG/recorte, imágenes diferentes, poco detalle, inválidas, persistencia alterada, paginación y texto PDF. Revisión visual acotada y CI antes de entrega.
