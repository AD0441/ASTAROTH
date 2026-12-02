# Modelo
DocumentSnapshot: identidad UUID de adquisición, nombre, rol sujeto/referencia, bytes y hash, fecha de adquisición y atributos de archivo separados; parsed con versión, propiedades, segmentos, IDs, media, partes y cobertura. Los valores originales se conservan; normalizaciones son derivadas.
Location: parte + ruta canónica namespace-qualified y ordinales; tokenStart/tokenCount para coincidencias textuales. No representa coordenadas de Word.
Comparison: fuentes por hash/índice de lado, configuración versionada, métricas bruta/ajustada y hallazgos deterministas. Finding: ID estable, dimensión, valores originales, ubicaciones por lado, método, regla factual, cobertura y límites. Resultados sin UUID/fecha variables; ejecución fechada en Project separadamente.
MetadataValue: original opcional y estado available/absent/unsupported/unreadable/error. Ausente solo tras inspección correcta; no soportado no equivale a ausente.
Proyecto schema 1: snapshots, configuración, errores de importación y comparación. Reapertura acotada verifica bytes, snapshot y resultados contra el parser/motor actual.
