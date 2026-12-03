# Arquitectura

Monolito modular: AstarothCore ← Parsers/Analysis/Storage/Reports ← App. Sin SwiftUI en dominio o motor. Modelos Sendable de valor, UI observable MainActor y una operación activa. Adquisición, parsing, índices, comparación, almacenamiento y exportación trabajan fuera de UI con cancelación cooperativa. Los cambios de proyecto/par se publican al finalizar su validación.

CorpusEngine construye un índice por documento y guarda resúmenes de pares; no retiene cientos de comparaciones completas. Solo el par seleccionado conserva sus hallazgos y pasajes. PassageEngine reúne coincidencias diagonales dentro de párrafos y extiende semillas verificadas; tiene presupuestos independientes de Jaccard. TextIndex usa exactamente la tokenización text-1 para las métricas y publica rangos originales solo cuando su alineación se verifica.

Las anotaciones son eventos manuales con predecesor inmediato, contexto dirigido A/B y hashes. Un único borrador se confirma al cambiar de evidencia o guardar; puede descartarse explícitamente. No modifica hechos o métricas. La frecuencia del corpus informa contexto y no altera la puntuación.

Storage escribe JSON atómico. En esquema 2 conserva bytes y metadatos de adquisición; reconstruye ParsedDocument al abrir y verifica resultados derivados. Esquema 1 conserva su lector y validación del modelo histórico. Se reserva espacio para el cuaderno antes de publicar resultados. No conserva acceso a rutas originales ni bookmarks de seguridad.

ThumbnailService es un actor con caché FIFO de 16 PNG derivados. Serializa lectura ZIP y decodificación ImageIO fuera de UI; solo pequeños datos derivados cruzan a NSImage. No resuelve enlaces ni ejecuta contenido.

Sin servicios o flujos de red en la app. Nombres y texto quedan en proyectos/exportaciones elegidos; no se registran en OSLog. XLSX/PDF, genealogía, comparación perceptual y motor de IA no implementados.
