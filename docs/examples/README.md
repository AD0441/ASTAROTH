# Ejemplo público sintético

Todos los documentos, textos, fechas, autores, revisiones y recursos de este ejemplo son artificiales. No representan trabajos de estudiantes ni validan detección de plagio.

A/B comparten una referencia y fragmentos controlados, e incluyen diferencias, IDs y un recurso binario común. La referencia contiene tres párrafos de guía. La tabla y los rastros se conservan para inspección; el ajuste solo descuenta 3-gramas textuales.

Regenerar DOCX: `python3 script/make_public_example.py`. Generar proyecto y reportes: `swift run AstarothBench --example docs/examples/source-docx docs/examples/Revision-documental.astaroth`.

## Corpus de 0.3

Abre `Corpus-sintetico.astaroth`: siete sujetos, una referencia, 21 pares y dos eventos de una anotación artificial. Incluye plantilla compartida, copia con cambio de posición, texto independiente, formato, limpieza y dos ZIP con el mismo raster propio. Todo es sintético.

Regenerar: `python3 script/make_controlled_fixtures.py` y `swift run -c release AstarothBench --corpus-example Tests/AstarothTests/Fixtures docs/examples/Corpus-sintetico.astaroth`. Los JSON/CSV contiguos muestran las exportaciones. No incluyen los documentos de Word creados localmente. El ejemplo anterior `Revision-documental.astaroth` se conserva como compatibilidad histórica.
