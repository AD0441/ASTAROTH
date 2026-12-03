# Contrato de entrega 0.3.0
Solicitud autorizada: fragmentos completos, referencia visible, pruebas controladas; cuaderno, matriz y miniaturas raster. Motor local, original de solo lectura, UI SwiftUI existente. No comparación perceptual ni genealogía.

- Pasajes exactos consecutivos con rangos en A/B, agrupados antes del límite de visualización; límite de posiciones/candidatos declarado. Marcas de referencia por grupos de tres palabras, conservando Jaccard.
- Corpus hasta 40 sujetos y una referencia; 64 MiB adquiridos en total, 128 MiB de modelos extraídos cuando hay más de tres archivos y 500000 tokens para el índice. Matriz de métricas exactas, reutilización de índice y frecuencia; pendiente/error/no disponible distintos de cero.
- Un par seleccionado conserva comparación completa y pasajes; la matriz guarda resúmenes compactos. Se verifica al reabrir, sin confiar en cachés persistentes.
- Esquema 2 con lectura de esquema 1; anotaciones como eventos manuales separados, con historial. Borradores protegidos antes de guardar/cerrar.
- Miniaturas ImageIO raster acotadas, decodificadas fuera de UI y serializadas; nunca abrir objetos incorporados ni resolver enlaces.
- Pruebas sintéticas de transformaciones con resultados esperados, exportaciones y migración/alteraciones de proyecto. Las muestras de editores reales se registran solo si se producen y verifican, sin simular su origen.
- Mismo sistema visual; revisión acotada, pruebas Debug/Release y CI. Instalación y release tras comprobar el artefacto final.

Verificación ejecutada: 67 pruebas / 11 suites Debug y Release, controles programáticos, tres DOCX nuevos en Word 16.107 y arnés de cancelación/contexto/descarte de Workspace. CI 47004448643 correcta. Instalada 0.3 / build 4 con hash idéntico al ZIP reextraído. Revisor visual: recaptura completada y único hallazgo de contraste resuelto mediante un verdict pass con disposición ship acotada al fix. La CI final 47034568081 de la corrección 104da62 también concluyó correctamente. La instalación y el ZIP de Apple Silicon están verificados y sus hashes constan en v03-package.json.
