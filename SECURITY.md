# Seguridad
Entradas no confiables, límites conservadores, sin extracción al sistema de archivos, sin entidades XML ni DTD, sin ejecución de macros/adjuntos/relaciones. DOCM/XLSM/PDF no soportados. No abrir enlaces internos. CRC y SHA-256 cumplen funciones distintas. Reportar fallos localmente al mantenedor; no adjuntar documentos académicos privados.
Ver docs/REQUIREMENTS.md para presupuestos y docs/LIMITATIONS.md para cobertura.

La ampliación 0.3 limita el corpus y los modelos extraídos, reserva almacenamiento del cuaderno antes de publicar análisis y reconstruye modelos desde originales al abrir. Las miniaturas raster verifican hash/tipo/dimensiones antes de decodificar, usan ImageIO fuera de UI y no abren vínculos. Persistir un proyecto o exportar JSON conserva información potencialmente sensible; los hashes no anonimimizan sus fuentes.
