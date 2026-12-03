#!/usr/bin/env python3
"""Controlled synthetic OOXML transformations, not files authored in Microsoft Word."""
from pathlib import Path
from zipfile import ZipFile,ZipInfo,ZIP_DEFLATED,ZIP_STORED
from xml.sax.saxutils import escape
import json,struct,zlib
R=Path(__file__).resolve().parent.parent/'Tests/AstarothTests/Fixtures'
W='http://schemas.openxmlformats.org/wordprocessingml/2006/main'
REL='http://schemas.openxmlformats.org/package/2006/relationships'
OREL='http://schemas.openxmlformats.org/officeDocument/2006/relationships/'
guide='Guía común para revisar los documentos y sus fuentes'
body='El análisis local conserva los datos originales del documento'
def paragraph(text,bold=False):return '<w:p w:rsidR="00112233"><w:r>'+('<w:rPr><w:b/></w:rPr>' if bold else '')+'<w:t>'+escape(text)+'</w:t></w:r></w:p>'
def parts(content,metadata=True):
 root=f'<Relationships xmlns="{REL}"><Relationship Id="main" Type="{OREL}officeDocument" Target="word/document.xml"/>'
 if metadata:root+='<Relationship Id="core" Type="http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties" Target="docProps/core.xml"/>'
 output={'[Content_Types].xml':'<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/></Types>', '_rels/.rels':root+'</Relationships>','word/document.xml':f'<w:document xmlns:w="{W}"><w:body>{content}</w:body></w:document>'}
 if metadata:output['docProps/core.xml']='<cp:coreProperties xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" xmlns:dc="http://purl.org/dc/elements/1.1/"><dc:creator>Autor sintético de control</dc:creator></cp:coreProperties>'
 return output
def save(name,data,stored=False,reverse=False):
 with ZipFile(R/(name+'.docx'),'w') as z:
  for key,val in (list(data.items())[::-1] if reverse else data.items()):
   info=ZipInfo(key,(2026,12,2,12,0,0));info.compress_type=ZIP_STORED if stored else ZIP_DEFLATED;info.create_system=3;info.external_attr=0o100644<<16;z.writestr(info,val)
base=parts(paragraph(guide)+paragraph(body))
save('control-base',base)
save('control-reference',parts(paragraph(guide)))
save('control-independent',parts(paragraph(guide)+paragraph('Esta respuesta desarrolla argumentos propios sobre paisajes y biodiversidad')))
save('control-copy',parts(paragraph(guide)+paragraph('Contexto adicional')+paragraph(body)))
retained='<w:p><w:r><w:t>base </w:t></w:r><w:ins w:author="Revisor sintético" w:date="2026-12-02T12:00:00Z"><w:r><w:t>añadido</w:t></w:r></w:ins><w:del w:author="Revisor sintético"><w:r><w:delText>suprimido</w:delText></w:r></w:del></w:p>'
save('control-retained',parts(retained))
save('control-accepted',parts(paragraph('base añadido')))
save('control-rejected',parts(paragraph('base suprimido')))
save('control-clean',parts(paragraph(guide)+paragraph(body),False))
save('control-format',parts(paragraph(guide,True)+paragraph(body,True)))
save('control-repacked',base,stored=True,reverse=True)
def chunk(kind,data):return struct.pack('!I',len(data))+kind+data+struct.pack('!I',zlib.crc32(kind+data)&0xffffffff)
# Original deterministic 32x16 raster fixture, no external image or private media.
raw=b''.join(b'\x00'+bytes([35,74,96])*16+bytes([232,230,217])*16 for _ in range(16))
png=b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('!IIBBBBB',32,16,8,2,0,0,0))+chunk(b'IDAT',zlib.compress(raw))+chunk(b'IEND',b'')
img=parts(paragraph(body));img['word/media/control.png']=png
save('control-image',img)
save('control-image-repacked',img,stored=True,reverse=True)
invalid=dict(img);invalid['word/media/control.png']=b'not an image';save('control-image-invalid',invalid)
protocol={'synthetic':True,'generator':'script/make_controlled_fixtures.py','editor':'programmatic OOXML; not Microsoft Word','controls':{'base/reference/independent':'same template text and RSID; adjusted text intersection zero','copy':'exact body paragraph retained at a different position','retained/accepted/rejected':'explicit change markup vs synthetic accepted/rejected current views','clean':'core properties removed; body and IDs unchanged','format':'bold markup added; current text preserved','repacked':'ZIP order/compression changed; XML bytes preserved','image':'own deterministic raster 32x16; invalid variant tests decoder failure'}}
(R/'controlled-protocol.json').write_text(json.dumps(protocol,ensure_ascii=False,indent=2)+'\n')
