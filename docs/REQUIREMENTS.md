# Requisitos y aceptación · 0.1.0
Alcance contractual: encargo 2026-12-02; Fase 0 + MVP DOCX. Estado verificable en STATUS.
| ID | Aceptación y prueba prevista |
|---|---|
| MVP-01 | Adquirir dos documentos y referencia, hash exacto, originales iguales antes/después; rechazo de cambios durante adquisición. |
| MVP-02 | ZIP limitado, CRC, nombres seguros, cifrado y enlaces rechazados; DTD/entidades prohibidas. |
| MVP-03 | Texto actual/inserciones/eliminaciones/oculto separados; propiedades, IDs y recursos con parte y ruta. Relaciones resuelven el documento principal. |
| MVP-04 | Inspector muestra valores originales y estados disponible/ausente/no soportado/no legible/error. |
| MVP-05 | Igualdad binaria, Jaccard de 3-gramas, metadatos/IDs/media exactos y estructura soportada; sin índice global. |
| MVP-06 | Una referencia DOCX descuenta solo 3-gramas compartidos; bruto y ajustado + exclusiones conservados. |
| MVP-07 | Fuentes con hash, ubicaciones, valores, algoritmo, cobertura y explicaciones alternativas. |
| MVP-08 | Guardado atómico versionado con copias originales, reapertura verificada y cancelación transaccional. |
| MVP-09 | JSON completo y CSV resumen con neutralización de fórmulas; consistencia con UI. |
| MVP-10 | Mismos bytes/configuración → resultados deterministas idénticos; tiempos/adquisición separados. |
| MVP-11 | App bundle, icono y sello propios, claro/oscuro/sistema; recorrido real por comprobar. |
| MVP-12 | Tests Debug/Release, validación paquete y medición sintética; cobertura y límites honestos. |
Límites iniciales: 32 MiB por original; 2048 entradas; 16 MiB por entrada, 8 MiB XML; 128 MiB descomprimidos; profundidad XML 64; namespace/nombre de elemento 1024 bytes, ruta canónica 16 KiB y suma de rutas 32 MiB por XML; 200000 nodos; 100000 tokens por documento; 60 s cooperativos por importación; 3 documentos (2 sujetos y 1 referencia). Guardado máximo 160 MiB. Son presupuestos revisables, no umbrales universales.

## Ampliación autorizada 0.3
Ver contrato en RELEASE_0_3.md. Hasta 40 sujetos y una referencia, 64 MiB adquiridos, 128 MiB de modelos extraídos cuando hay más de tres archivos, 500000 tokens indexados, 2000 eventos manuales y 8 MiB serializados de cuaderno. Proyectos de dos sujetos y referencia del esquema 1 conservan el presupuesto histórico de fuentes; la conversión no elimina evidencias. Guardado máximo 160 MiB, con reserva antes de publicar resultados. Los límites por DOCX/XML originales siguen vigentes.

## Ampliación autorizada 0.4
Comparación visual raster e informe PDF, contrato en [RELEASE_0_4](RELEASE_0_4.md). Originales intactos, identidad binaria separada, cobertura parcial explícita, notas manuales y fuentes trazables. La entrada permanece DOCX.

## Ampliación autorizada 0.7
Entrada PDF seleccionable y visor A/B, contrato [RELEASE_0_7](RELEASE_0_7.md). Texto DOCX/PDF comparable; XLSX separado. Esquema 4, páginas y rangos UTF-16 verificables, cobertura parcial y N/D explícitos. OCR y nuevas inferencias aplazados.
