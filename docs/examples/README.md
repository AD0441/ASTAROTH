# Ejemplo público sintético

Todos los documentos, textos, fechas, autores, revisiones y recursos de este ejemplo son artificiales. No representan trabajos de estudiantes ni validan detección de plagio.

A/B comparten una referencia y fragmentos controlados, e incluyen diferencias, IDs y un recurso binario común. La referencia contiene tres párrafos de guía. La tabla y los rastros se conservan para inspección; el ajuste solo descuenta 3-gramas textuales.

Regenerar DOCX: `python3 script/make_public_example.py`. Generar proyecto y reportes: `swift run AstarothBench --example docs/examples/source-docx docs/examples/Revision-documental.astaroth`.

## Corpus de 0.3

Abre `Corpus-sintetico.astaroth`: siete sujetos, una referencia, 21 pares y dos eventos de una anotación artificial. Incluye plantilla compartida, copia con cambio de posición, texto independiente, formato, limpieza y dos ZIP con el mismo raster propio. Todo es sintético.

Regenerar: `python3 script/make_controlled_fixtures.py` y `swift run -c release AstarothBench --corpus-example Tests/AstarothTests/Fixtures docs/examples/Corpus-sintetico.astaroth`. Los JSON/CSV contiguos muestran las exportaciones. No incluyen los documentos de Word creados localmente. El ejemplo anterior `Revision-documental.astaroth` se conserva como compatibilidad histórica.

## Revisión visual e informe 0.4

`Revision-visual-sintetica.astaroth` contiene cuatro sujetos y seis pares: una imagen propia base, un recorte central, JPEG y otro patrón. El par activo conserva un candidato visual y una nota artificial. El PDF contiguo reúne los resultados legibles; JSON conserva los modelos y CSV la matriz. La coincidencia textual 100 % se debe al pequeño texto de control idéntico en los cuatro archivos, no a sus imágenes.

Regenerar los controles: `python3 script/make_visual_docx.py`. Crear proyecto y tres informes: `swift run -c release AstarothBench --review-example Tests/AstarothTests/Fixtures docs/examples/Revision-visual-sintetica.astaroth`. Es un control programático de recursos, sin autoría Word ni calibración estadística. Las firmas pueden depender del decodificador y arquitectura; se verifican al abrir, sin promesa universal entre sistemas.

## Excel y Resumen global 0.5

Abre `Corpus-Excel-sintetico.astaroth`: cuatro XLSX, dos DOCX y una referencia XLSX. Quince pares: siete compatibles (seis Excel y uno Word), ocho de formatos distintos. El par activo conserva valores compartidos, fórmulas desplazadas tres filas, un recurso PNG idéntico y una nota de contraste artificial. La métrica de valores puede coincidir aunque la fórmula guardada sea distinta; las tres medidas se presentan por separado. `xlsx-copy` fue generado de forma independiente con el mismo contenido lógico; su nombre no afirma identidad de bytes ZIP.

[PDF del ejemplo](Corpus-Excel-sintetico.pdf), JSON y CSV contiguos incluyen resumen global, métodos, denominadores, hojas/celdas y últimas notas. Son controles OOXML programáticos propios, sin atribuir autoría Microsoft Excel ni compatibilidad amplia con todos los editores. Los resultados guardados de fórmulas son cachés artificiales; ASTAROTH no los recalcula. El recurso de control se inventaría en `xl/media` sin afirmar su colocación visual en una hoja.

Regenerar: `python3 script/make_xlsx_fixtures.py` (requiere los controles DOCX/visuales existentes), después `swift run AstarothBench --xlsx-example Tests/AstarothTests/Fixtures docs/examples/Corpus-Excel-sintetico.astaroth`. Los ejemplos históricos se conservan.

## Revisión localizada 0.6

[Revision-06-Word.astaroth](Revision-06-Word.astaroth): tres sujetos y una referencia. El par activo comparte 18/18 palabras en A (100 %) y 18/20 en B (90 %). Excluir nueve palabras de referencia por lado deja 9/9 (100 %) y 9/11 (81,82 %). Jaccard tiene otra base. Las dos palabras de párrafos cortos en B cuentan en su denominador, sin generar grupos comparables.

[Revision-06-Excel.astaroth](Revision-06-Excel.astaroth): cuatro XLSX, dos DOCX y referencia XLSX. El par activo compara A1:C3 con A4:C6: ocho valores guardados iguales y una posición sin valores por lado, con fórmulas desplazadas y nota artificial. No se recalculan fórmulas ni se demuestra equivalencia matemática. Controles OOXML programáticos propios, sin atribuir autoría Excel.

PDF, JSON y CSV contiguos. Todos sus textos, personas, fechas, documentos y notas son sintéticos; no contienen trabajos académicos privados ni validan detección de plagio. Regenerar desde los controles del repositorio:

```sh
swift run AstarothBench --review-workspace-examples Tests/AstarothTests/Fixtures /private/tmp/astaroth-v06-examples
```

Los ejemplos anteriores se conservan para compatibilidad histórica.

## PDF y Word/PDF · 0.7

[Revision-07-PDF.astaroth](Revision-07-PDF.astaroth) reúne dos PDF con texto compartido desplazado de página y otro sin texto extraíble. La matriz muestra N/D para este último. [Revision-07-Word-PDF.astaroth](Revision-07-Word-PDF.astaroth) compara el DOCX programático de control con su frase compartida en PDF. Su paginación no se interpreta como una edición del contenido.

Ambos incluyen una referencia PDF con una página sin texto: el ajuste se identifica como parcial. Conservan página, texto y rangos exactos, además de una anotación artificial. PDF, JSON y CSV contiguos. Son controles propios generados por programa, sin atribuir autoría Word o Excel. No contienen trabajos privados ni validan detección de plagio.

Regenerar:

```sh
xcrun swift script/make_pdf_fixtures.swift
swift run AstarothBench --pdf-examples Tests/AstarothTests/Fixtures /private/tmp/astaroth-v07-examples
```

Las copias originales de controles creados en Office permanecen locales; la evidencia pública solo conserva versión, hash y resultados derivados.
