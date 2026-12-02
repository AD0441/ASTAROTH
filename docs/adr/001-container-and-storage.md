# ADR 001 · 2026-12-02 · Adoptado para MVP
## Contenedor
Foundation/XMLParser no ofrece un contenedor ZIP general. Compression trabaja con streams, no OPC. libarchive no expone cabeceras en el SDK local. Se elige ZIPFoundation 0.9.20 exacta, MIT, con extracción a consumidores en memoria, nunca a disco. Límites y CRC a cargo de ASTAROTH + biblioteca. Fuente y revisión fijadas en Package.resolved. El motor no descarga nada. Requiere validación contra entradas hostiles y empaquetar su manifest de privacidad.
## Persistencia
Se evaluaron SQLite y SwiftData: aportan consultas/migración incremental pero añaden complejidad para tres documentos y un resultado. MVP usa sobre JSON atómico autocontenido con esquema 1 y bytes adquiridos. Mantiene portabilidad y evita acceso persistente al original. Reabrir valida hash y recalcula con motor actual; versión incompatible se rechaza. Si crece el corpus, reevaluar SQLite; no se incorpora un segundo almacén.
## Concurrencia
Swift 6.2+ y NonisolatedNonsendingByDefault. UI MainActor; bibliotecas sin aislamiento global. @concurrent en operaciones costosas por requisito explícito de archivos no confiables, con cancelación. No GPU/Metal para hashing/parsing.
