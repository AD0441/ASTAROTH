#!/usr/bin/env python3
"""Synthetic OOXML corpus. No private files; all expected text is authored here."""
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_STORED, ZIP_DEFLATED
from xml.sax.saxutils import escape
import io, struct, warnings
R=Path(__file__).resolve().parent.parent/'Tests/AstarothTests/Fixtures'
W='http://schemas.openxmlformats.org/wordprocessingml/2006/main'
REL='http://schemas.openxmlformats.org/package/2006/relationships'
OREL='http://schemas.openxmlformats.org/officeDocument/2006/relationships/'
def package(text='uno dos tres cuatro', prefix='w', main='word/document.xml', rich=False):
 p=prefix
 doc=f'<{p}:document xmlns:{p}="{W}" xmlns:x="http://schemas.microsoft.com/office/word/2010/wordml"><{p}:body><{p}:p {p}:rsidR="00112233" x:paraId="ABCDEF01"><{p}:r><{p}:t>{escape(text)}</{p}:t></{p}:r></{p}:p>'
 if rich:
  doc+=f'<{p}:tbl><{p}:tr><{p}:tc><{p}:p><{p}:r><{p}:t>celda sintética</{p}:t></{p}:r></{p}:p></{p}:tc></{p}:tr></{p}:tbl>'
  doc+=f'<{p}:p><{p}:r><{p}:t>actual </{p}:t></{p}:r><{p}:ins {p}:author="Autor sintético" {p}:date="2026-01-02T03:04:05Z"><{p}:r><{p}:t>insertado</{p}:t></{p}:r></{p}:ins><{p}:del {p}:author="Editor sintético"><{p}:r><{p}:delText>borrado antiguo</{p}:delText></{p}:r></{p}:del><{p}:r><{p}:rPr><{p}:vanish/></{p}:rPr><{p}:t>oculto intencional</{p}:t></{p}:r></{p}:p>'
 doc+=f'</{p}:body></{p}:document>'
 rootrels=f'<Relationships xmlns="{REL}"><Relationship Id="r0" Type="{OREL}officeDocument" Target="{main}"/>'
 rootrels+=f'<Relationship Id="r1" Type="http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties" Target="docProps/core.xml"/></Relationships>'
 core='<cp:coreProperties xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" xmlns:dc="http://purl.org/dc/elements/1.1/" xmlns:dcterms="http://purl.org/dc/terms/"><dc:creator>Autor sintético</dc:creator><cp:lastModifiedBy>Editor sintético</cp:lastModifiedBy><dcterms:created>2026-01-01T00:00:00Z</dcterms:created></cp:coreProperties>'
 parts={'[Content_Types].xml':f'<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Override PartName="/{main}" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/></Types>', '_rels/.rels':rootrels, main:doc, 'docProps/core.xml':core}
 if rich:
  rels=''.join(f'<Relationship Id="r{i}" Type="{OREL}{kind}" Target="{target}"/>' for i,(kind,target) in enumerate([('comments','comments.xml'),('header','header1.xml'),('footer','footer1.xml'),('settings','settings.xml'),('styles','styles.xml'),('numbering','numbering.xml'),('image','media/sample.bin')]))
  parts['word/_rels/document.xml.rels']=f'<Relationships xmlns="{REL}">{rels}<Relationship Id="external" Type="{OREL}hyperlink" TargetMode="External" Target="https://example.invalid/never-fetch"/></Relationships>'
  for name,root,body in [('comments','comments',f'<w:comment w:author="Revisor sintético" w:id="1"><w:p><w:r><w:t>comentario sintético</w:t></w:r></w:p></w:comment>'),('header1','hdr','<w:p><w:r><w:t>encabezado sintético</w:t></w:r></w:p>'),('footer1','ftr','<w:p><w:r><w:t>pie sintético</w:t></w:r></w:p>'),('settings','settings','<w:rsids><w:rsid w:val="77665544"/></w:rsids>'),('styles','styles','<w:style w:styleId="Personalizado" w:type="paragraph"/>'),('numbering','numbering','<w:num w:numId="1"/>')]:
   parts[f'word/{name}.xml']=f'<w:{root} xmlns:w="{W}">{body}</w:{root}>'
  parts['word/media/sample.bin']=b'SYNTHETIC RESOURCE 2026'
 return parts
def save(name, parts, compression=ZIP_DEFLATED):
 out=io.BytesIO()
 with ZipFile(out,'w',compression=compression) as z:
  for key,val in parts.items():
   info=ZipInfo(key, date_time=(2026,1,1,0,0,0));info.compress_type=compression;info.create_system=3;info.external_attr=0o100644<<16
   z.writestr(info,val)
 raw=out.getvalue();(R/(name+'.docx')).write_bytes(raw);return raw
R.mkdir(parents=True,exist_ok=True)
save('a',package());save('b',package('uno dos tres cinco'));save('reference',package('uno dos tres'))
save('equivalent-prefix',package(prefix='v'));save('relocated',package(main='custom/main.xml'))
save('independent',package('cinco palabras totalmente distintas hoy'));save('empty',package(''));save('short',package('uno dos'))
save('unicode',package('ÁRBOL café niño'));save('unicode-decomposed',package('A\u0301RBOL cafe\u0301 nin\u0303o'))
save('rich',package(rich=True));save('malformed', {**package(),'word/document.xml':'<broken>'})
parts=package();parts['word/document.xml']=f'<!DOCTYPE w:document [<!ENTITY x SYSTEM "file:///private/tmp/astaroth-xxe-sentinel">]><w:document xmlns:w="{W}"><w:body><w:p><w:r><w:t>&x;</w:t></w:r></w:p></w:body></w:document>'
save('xxe',parts);parts['word/document.xml']=parts['word/document.xml'].encode('utf-16');save('xxe-utf16',parts)
parts=package();parts['word/document.xml']=f'<w:document xmlns:w="{W}">'+'<w:p>'*70+'<w:r><w:t>profundo</w:t></w:r>'+'</w:p>'*70+'</w:document>';save('deep',parts)
save('traversal',{**package(),'../outside':'never written'});save('absolute',{**package(),'/outside':'never written'})
save('bomb',{**package(),'big.bin':b'x'*(17*1024*1024)})
parts=package(rich=True);del parts['word/comments.xml'];save('missing-optional',parts)
parts=package(rich=True);parts['word/comments.xml']='<w:comments';save('broken-optional',parts)
raw=bytearray(save('crc',package(),ZIP_STORED));pos=raw.find(b'uno dos tres cuatro');raw[pos]=ord('U');(R/'crc.docx').write_bytes(raw)
raw=bytearray(save('encrypted',package()));start=0
while True:
 i=raw.find(b'PK\x01\x02',start)
 if i<0:break
 struct.pack_into('<H',raw,i+8,struct.unpack_from('<H',raw,i+8)[0]|1);start=i+4
(R/'encrypted.docx').write_bytes(raw)
out=io.BytesIO()
with ZipFile(out,'w') as z:
 for key,val in package().items():z.writestr(ZipInfo(key, (2026,1,1,0,0,0)),val)
 info=ZipInfo('word/link');info.create_system=3;info.external_attr=0o120777<<16;z.writestr(info,'/private/tmp/astaroth-xxe-sentinel')
(R/'symlink.docx').write_bytes(out.getvalue())
out=io.BytesIO()
with warnings.catch_warnings():
 warnings.simplefilter('ignore')
 with ZipFile(out,'w') as z:
  for key,val in package().items():z.writestr(ZipInfo(key, (2026,1,1,0,0,0)),val)
  z.writestr(ZipInfo('word/document.xml', (2026,1,1,0,0,0)),package()['word/document.xml'])
(R/'duplicate.docx').write_bytes(out.getvalue())
(R/'truncated.docx').write_bytes(b'PK\x03\x04broken')
(R/'README.md').write_text('Corpus sintético generado por script/make_fixtures.py. Fechas ZIP constantes. Sin documentos reales. A/B: dos 3-gramas cada uno, 1 compartido y unión 3; referencia excluye ese 3-grama y produce 0/2. Rich contiene revisión, texto oculto explícito, tabla, comentario, encabezado, pie, estilos, numeración, RSID y recurso artificial. Casos hostiles nunca se extraen ni ejecutan.\n')

# Larger synthetic workload: 5000 paragraphs, 50000 tokens, mostly unique 3-grams.
parts=package()
paragraphs=[' '.join(['revisión', 'sintética']+[f'{word}{i}' for word in ['párrafo','dato','resultado','muestra','contexto','evidencia','fuente','registro']]) for i in range(5000)]
def large_xml(lines):
 return f'<w:document xmlns:w="{W}"><w:body>'+''.join(f'<w:p><w:r><w:t>{escape(line)}</w:t></w:r></w:p>' for line in lines)+'</w:body></w:document>'
parts['word/document.xml']=large_xml(paragraphs);save('large-a',parts)
paragraphs[2500]=paragraphs[2500].replace('resultado2500','alternativa2500')
parts['word/document.xml']=large_xml(paragraphs);save('large-b',parts)

print(len(list(R.glob('*.docx'))),'fixtures sintéticos')
