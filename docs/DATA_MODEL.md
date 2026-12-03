# Modelo
DocumentSnapshot: identidad UUID de adquisición, nombre, rol sujeto/referencia, bytes y hash, fecha de adquisición y atributos de archivo separados; parsed con versión, propiedades, segmentos, IDs, media, partes y cobertura. Los valores originales se conservan; normalizaciones son derivadas.
Location: parte + ruta canónica namespace-qualified y ordinales; tokenStart/tokenCount para coincidencias textuales. No representa coordenadas de Word.
Comparison: fuentes por hash/índice de lado, configuración versionada, métricas bruta/ajustada y hallazgos deterministas. Finding: ID estable, dimensión, valores originales, ubicaciones por lado, método, regla factual, cobertura y límites. Resultados sin UUID/fecha variables; ejecución fechada en Project separadamente.
MetadataValue: original opcional y estado available/absent/unsupported/unreadable/error. Ausente solo tras inspección correcta; no soportado no equivale a ausente.
Proyecto schema 1: snapshots, configuración, errores de importación y comparación. Reapertura acotada verifica bytes, snapshot y resultados contra el parser/motor actual.

## Esquema 2
Project añade activePair (IDs A/B, Comparison y PassageReport), corpus (IDs/hashes, IDs indexados, resúmenes y frecuencias) y reviewEvents opcionales. El archivo persistido guarda documentos adquiridos sin duplicar ParsedDocument; reconstruye esos modelos desde sus bytes al abrir. Si recibe un modelo extraído de un sobre anterior, lo coteja. El esquema 1 mantiene el modelo requerido y su comprobación.

Cada ReviewEvent enlaza el predecesor inmediato de su contexto dirigido: IDs, hashes A/B, hash de referencia o ausencia y targetID. Estado/nota/autor declarado/marcador/fecha son interpretación manual y no entran en las métricas. Historiales con segundas raíces o ramas se rechazan; documentos retirados conservan las notas históricas. Sin firma o sellado criptográfico del revisor.
