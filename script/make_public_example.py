#!/usr/bin/env python3
"""Public, synthetic example. All prose and metadata are authored demonstration material."""
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
from xml.sax.saxutils import escape
import base64
ROOT=Path(__file__).resolve().parent.parent/'docs/examples/source-docx'
ROOT.mkdir(parents=True,exist_ok=True)
W='http://schemas.openxmlformats.org/wordprocessingml/2006/main'
R='http://schemas.openxmlformats.org/package/2006/relationships'
O='http://schemas.openxmlformats.org/officeDocument/2006/relationships/'
common=[
 'Guía de revisión documental. Ejemplo sintético para explorar coincidencias y sus fuentes.',
 'Este documento utiliza una plantilla común de trabajo académico. Las coincidencias de la guía se conservan y se descuentan únicamente en el ajuste textual.',
 'La revisión humana debe distinguir hechos observados, métricas de comparación, limitaciones y explicaciones alternativas.'
]
a=common+[
 'La adquisición estable conserva los bytes del archivo original, calcula su huella SHA-256 y registra el momento de lectura.',
 'Se analizaron doce observaciones sintéticas y se registraron las condiciones de cada medición. La tabla resume los resultados del ejemplo.',
 'Un identificador compartido puede proceder de la plantilla. Un valor declarado por el editor no acredita la identidad de una persona.',
 'El análisis local permite revisar el documento sin enviarlo a un servicio externo. El informe enlaza cada coincidencia con su ubicación original.',
 'Las diferencias de redacción se revisan desde el fragmento extraído. El documento de origen permanece intacto durante el análisis.'
]
b=common+[
 'La adquisición estable conserva los bytes del archivo original, calcula su huella SHA-256 y registra el momento de lectura.',
 'Se analizaron dieciocho observaciones sintéticas y se registraron las condiciones de cada medición. La tabla resume los resultados del ejemplo.',
 'Los identificadores internos se comparan como datos observados. La plantilla y la aplicación generadora pueden explicar coincidencias legítimas.',
 'El análisis local permite revisar el documento sin enviarlo a un servicio externo. El informe enlaza cada coincidencia con su ubicación original.',
 'Este segundo documento incorpora una conclusión diferente. La revisión se apoya en las fuentes disponibles y no determina intención ni autoría.'
]
def write(name,lines,author,rich=True):
 paragraphs=[]
 for i,text in enumerate(lines):
  paragraphs.append(f'<w:p w:rsidR="00112233" xmlns:w14="http://schemas.microsoft.com/office/word/2010/wordml" w14:paraId="{i+1:08X}"><w:r><w:t>{escape(text)}</w:t></w:r></w:p>')
 if rich:
  paragraphs.append('<w:tbl><w:tr><w:tc><w:p><w:r><w:t>Muestra sintética</w:t></w:r></w:p></w:tc><w:tc><w:p><w:r><w:t>12</w:t></w:r></w:p></w:tc></w:tr></w:tbl>')
  paragraphs.append('<w:p><w:r><w:t>Registro de revisión: </w:t></w:r><w:ins w:author="Revisor de demostración" w:date="2026-11-30T10:00:00Z"><w:r><w:t>fuentes verificables</w:t></w:r></w:ins><w:del w:author="Revisor de demostración"><w:r><w:delText>conclusión preliminar</w:delText></w:r></w:del><w:r><w:rPr><w:vanish/></w:rPr><w:t>Nota oculta sintética para demostrar cobertura.</w:t></w:r></w:p>')
 main=f'<w:document xmlns:w="{W}"><w:body>'+''.join(paragraphs)+'</w:body></w:document>'
 props=f'<cp:coreProperties xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" xmlns:dc="http://purl.org/dc/elements/1.1/" xmlns:dcterms="http://purl.org/dc/terms/"><dc:title>Revisión documental sintética</dc:title><dc:creator>{author}</dc:creator><cp:lastModifiedBy>Editor de demostración</cp:lastModifiedBy><dcterms:created>2026-11-01T09:00:00Z</dcterms:created><dcterms:modified>2026-11-30T10:00:00Z</dcterms:modified><cp:revision>3</cp:revision></cp:coreProperties>'
 parts={'[Content_Types].xml':'<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/></Types>',
 '_rels/.rels':f'<Relationships xmlns="{R}"><Relationship Id="main" Type="{O}officeDocument" Target="word/document.xml"/><Relationship Id="core" Type="http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties" Target="docProps/core.xml"/></Relationships>',
 'word/document.xml':main,'docProps/core.xml':props}
 if rich:
  parts['word/_rels/document.xml.rels']=f'<Relationships xmlns="{R}"><Relationship Id="comments" Type="{O}comments" Target="comments.xml"/><Relationship Id="image" Type="{O}image" Target="media/synthetic.png"/></Relationships>'
  parts['word/comments.xml']=f'<w:comments xmlns:w="{W}"><w:comment w:author="Revisor de demostración" w:id="0"><w:p><w:r><w:t>Comprobar el efecto de la referencia y abrir las fuentes del hallazgo.</w:t></w:r></w:p></w:comment></w:comments>'
  parts['word/media/synthetic.png']=base64.b64decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=')
 with ZipFile(ROOT/name,'w') as z:
  for path,value in parts.items():
   info=ZipInfo(path,(2026,11,30,10,0,0));info.compress_type=ZIP_DEFLATED;info.create_system=3;info.external_attr=0o100644<<16;z.writestr(info,value)
write('a.docx',a,'Autor sintético A');write('b.docx',b,'Autor sintético B');write('reference.docx',common,'Referencia sintética',False)
(ROOT.parent/'README.md').write_text('# Ejemplo público sintético\n\nTodos los documentos, textos, fechas, autores, revisiones y recursos de este ejemplo son artificiales. No representan trabajos de estudiantes ni validan detección de plagio.\n\nA/B comparten una referencia y fragmentos controlados, e incluyen diferencias, IDs y un recurso binario común. La referencia contiene tres párrafos de guía. La tabla y los rastros se conservan para inspección; el ajuste solo descuenta 3-gramas textuales.\n\nRegenerar DOCX: `python3 script/make_public_example.py`. Generar proyecto y reportes: `swift run AstarothBench --example docs/examples/source-docx docs/examples/Revision-documental.astaroth`.\n')
