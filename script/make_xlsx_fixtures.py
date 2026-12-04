#!/usr/bin/env python3
"""Own OOXML controls. No Excel calculation, no private workbooks."""
from pathlib import Path
from xml.sax.saxutils import escape, quoteattr
import json, sys, zipfile

destination=Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).resolve().parent.parent/'Tests/AstarothTests/Fixtures'
destination.mkdir(parents=True,exist_ok=True)
s='http://schemas.openxmlformats.org/spreadsheetml/2006/main'
r='http://schemas.openxmlformats.org/officeDocument/2006/relationships'
p='http://schemas.openxmlformats.org/package/2006/relationships'
def write(name,parts):
    with zipfile.ZipFile(destination/(name+'.xlsx'),'w') as z:
        for key,value in parts.items():
            info=zipfile.ZipInfo(key,date_time=(2026,12,3,0,0,0));info.compress_type=zipfile.ZIP_DEFLATED
            z.writestr(info,value.encode() if isinstance(value,str) else value)
def make(variant):
    offset=3 if variant in ['shifted','repeat-shifted'] else 0
    sheetname='Renombrada' if variant=='renamed' else 'Datos'
    a,b,c=1+offset,2+offset,3+offset
    first='Cambio independiente' if variant=='different' else '_x0041__x005F_x0042_' if variant=='escapes' else '_xD83D__xDE00_' if variant=='unicode' else '_X0041_' if variant=='uppercase' else '_xD800_' if variant=='surrogate' else 'Respuesta sintética'
    formula='A1*B1' if variant=='different' else f'A{a}+B{a}'
    cells=f'<row r="{a}"><c r="A{a}"><v>11</v></c><c r="B{a}"><v>29</v></c><c r="C{a}"><f>{formula}</f><v>40</v></c></row>'
    if variant in ['cache-empty','cache-text','cache-missing']:
        cached='<v/>' if variant=='cache-empty' else '<v>texto</v>' if variant=='cache-text' else ''
        cells=cells.replace('<c r="C1"><f>A1+B1</f><v>40</v></c>','<c r="C1" t="str"><f>IF(A1=11,"","texto")</f>'+cached+'</c>')
    cells+=f'<row r="{b}" hidden="1"><c r="A{b}" t="s"><v>0</v></c><c r="B{b}" t="inlineStr"><is><t>Otro texto</t></is></c><c r="C{b}" t="e"><v>#DIV/0!</v></c></row>'
    cells+=f'<row r="{c}"><c r="A{c}" s="1"><v>45000</v></c><c r="B{c}"><f>SUM(A{a}:B{a})</f><v>40</v></c></row>'
    if variant in ['repeat-base','repeat-shifted']:
        extra=4+offset
        cells+=f'<row r="{extra}"><c r="C{extra}"><f>A{extra}+B{extra}</f><v>40</v></c></row>'
    if variant=='edge':
        cells+='<row r="9"><c r="A9"><f t="shared" si="0" ref="A9:A10">A1+B1</f><v>40</v></c></row><row r="10"><c r="A10"><f t="shared" si="0"/><v>40</v></c><c r="B10" t="s"><v>999</v></c></row>'
    if variant=='duplicate':cells+='<row r="1"><c r="A1"><v>999</v></c></row>'
    if variant=='invalid-address':cells+='<row r="2"><c r="XFE2"><v>7</v></c></row>'
    if variant=='dimension':dimension='A1:XFD1048576'
    else:dimension=f'A{a}:C{c}'
    doc=f'<worksheet xmlns="{s}"><dimension ref="{dimension}"/><cols><col min="2" max="2" hidden="1"/></cols><sheetData>{cells}</sheetData><mergeCells count="1"><mergeCell ref="E1:F1"/></mergeCells></worksheet>'
    parts={
      '[Content_Types].xml':f'<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/><Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/><Override PartName="/xl/worksheets/sheet2.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/><Override PartName="/xl/sharedStrings.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sharedStrings+xml"/><Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/></Types>',
      '_rels/.rels':f'<Relationships xmlns="{p}"><Relationship Id="main" Type="{r}/officeDocument" Target="xl/workbook.xml"/><Relationship Id="core" Type="{p}/metadata/core-properties" Target="docProps/core.xml"/></Relationships>',
      'xl/workbook.xml':f'<workbook xmlns="{s}" xmlns:r="{r}"><workbookPr date1904="1"/><sheets><sheet name="{sheetname}" sheetId="1" r:id="sheet1"/><sheet name="Oculta" sheetId="2" state="veryHidden" r:id="sheet2"/></sheets><definedNames><definedName name="RangoControl">Datos!$A$1:$B$1</definedName></definedNames></workbook>',
      'xl/_rels/workbook.xml.rels':f'<Relationships xmlns="{p}"><Relationship Id="sheet1" Type="{r}/worksheet" Target="worksheets/sheet1.xml"/><Relationship Id="sheet2" Type="{r}/worksheet" Target="worksheets/sheet2.xml"/><Relationship Id="strings" Type="{r}/sharedStrings" Target="sharedStrings.xml"/><Relationship Id="styles" Type="{r}/styles" Target="styles.xml"/></Relationships>',
      'xl/sharedStrings.xml':f'<sst xmlns="{s}" count="1" uniqueCount="1"><si><r><t>{escape(first)}</t></r><r><t> de control</t></r><rPh sb="0" eb="1"><t>NO_INCLUIR_FONÉTICA</t></rPh></si></sst>',
      'xl/styles.xml':f'<styleSheet xmlns="{s}"><fonts count="1"><font><sz val="11"/><name val="Calibri"/></font></fonts><fills count="2"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill></fills><borders count="1"><border/></borders><cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs><cellXfs count="2"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/><xf numFmtId="14" fontId="0" fillId="0" borderId="0"/></cellXfs></styleSheet>',
      'xl/worksheets/sheet1.xml':doc,
      'xl/worksheets/sheet2.xml':f'<worksheet xmlns="{s}"><sheetData><row r="1"><c r="A1" t="b"><v>1</v></c></row></sheetData></worksheet>',
      'docProps/core.xml':'<cp:coreProperties xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" xmlns:dc="http://purl.org/dc/elements/1.1/"><dc:creator>Autor sintético</dc:creator></cp:coreProperties>',
    }
    visual=Path(__file__).resolve().parent.parent/'Tests/AstarothTests/Fixtures/visual-base.docx'
    if visual.exists():
        with zipfile.ZipFile(visual) as z:
            parts['xl/media/control.png']=z.read('word/media/sample.png')
        parts['[Content_Types].xml']=parts['[Content_Types].xml'].replace('</Types>','<Default Extension="png" ContentType="image/png"/></Types>')
    if variant=='missing-image':
        parts['xl/worksheets/_rels/sheet1.xml.rels']=f'<Relationships xmlns="{p}"><Relationship Id="image" Type="{r}/image" Target="../media/missing.png"/></Relationships>'
    if variant in ['custom-a','custom-b','custom-copy','vector-a','vector-b','cache-empty','cache-text','cache-missing']:
        name='Sección' if variant=='custom-b' else 'Asignatura'
        parts['_rels/.rels']=parts['_rels/.rels'].replace('</Relationships>',f'<Relationship Id="custom" Type="{r}/custom-properties" Target="docProps/custom.xml"/></Relationships>')
        parts['docProps/custom.xml']=f'<Properties xmlns="http://schemas.openxmlformats.org/officeDocument/2006/custom-properties" xmlns:vt="http://schemas.openxmlformats.org/officeDocument/2006/docPropsVTypes"><property fmtid="{{D5CDD505-2E9C-101B-9397-08002B2CF9AE}}" pid="2" name="{name}"><vt:lpwstr>A</vt:lpwstr></property></Properties>'
    if variant in ['vector-a','vector-b','cache-empty','cache-text','cache-missing']:
        values=['AB','C'] if variant=='vector-a' else ['A','BC']
        value='<vt:vector baseType="lpwstr" size="2">'+''.join('<vt:lpwstr>'+text+'</vt:lpwstr>' for text in values)+'</vt:vector>'
        parts['docProps/custom.xml']=parts['docProps/custom.xml'].replace('<vt:lpwstr>A</vt:lpwstr>',value)
    if variant=='budget':
        parts['xl/sharedStrings.xml']=f'<sst xmlns="{s}"><si><t>'+('X'*1024)+'</t></si></sst>'
        rows=''.join(f'<row r="{i}"><c r="A{i}" t="s"><v>0</v></c></row>' for i in range(1,31))
        parts['xl/worksheets/sheet1.xml']=f'<worksheet xmlns="{s}"><sheetData>{rows}</sheetData></worksheet>'
    if variant=='reference':
        parts['xl/worksheets/sheet1.xml']=f'<worksheet xmlns="{s}"><sheetData><row r="1"><c r="A1"><v>11</v></c><c r="B1"><v>29</v></c></row></sheetData></worksheet>'
    if variant=='dtd':parts['xl/worksheets/sheet1.xml']='<!DOCTYPE worksheet [<!ENTITY x "unsafe">]>'+doc
    if variant=='unsafe':parts['xl/_rels/workbook.xml.rels']=parts['xl/_rels/workbook.xml.rels'].replace('worksheets/sheet1.xml','%2E%2E/%2E%2E/escape.xml')
    if variant=='external':
        parts['xl/worksheets/_rels/sheet1.xml.rels']=f'<Relationships xmlns="{p}"><Relationship Id="link" Type="{r}/hyperlink" Target="https://example.invalid/control" TargetMode="External"/></Relationships>'
    return parts
for variant in ['base','copy','shifted','different','renamed','reference','edge','duplicate','invalid-address','dimension','dtd','unsafe','external','escapes','unicode','uppercase','surrogate','missing-image','repeat-base','repeat-shifted','custom-a','custom-b','custom-copy','budget','vector-a','vector-b','cache-empty','cache-text','cache-missing']:
    parts=make(variant)
    if variant=='copy':parts['docProps/core.xml']=parts['docProps/core.xml'].replace('Autor sintético','Otro autor sintético')
    write('xlsx-'+variant,parts)
(destination/'xlsx-protocol.json').write_text(json.dumps({'synthetic':True,'generator':'script/make_xlsx_fixtures.py','controls':['base','copy with different declared author','translated local formulas','different formula/text','renamed sheet','reference constants','shared formulas and invalid string index','duplicate cell','out-of-bounds address','large declared dimension','DTD','unsafe encoded relation','external hyperlink'],'limits':'Programmatic OOXML, not new Excel-authored documents; no recalculation or broad editor validation.'},indent=2)+'\n')

base=Path(__file__).resolve().parent.parent/'Tests/AstarothTests/Fixtures/a.docx'
if base.exists():
    import re
    with zipfile.ZipFile(base) as z:
        parts={name:z.read(name) for name in z.namelist()}
    rels=parts['_rels/.rels'].decode()
    parts['_rels/.rels']=re.sub(r'\sId="[^"]*"','',rels)
    types=parts['[Content_Types].xml'].decode()
    item=re.search(r'<Override[^>]+/>',types).group(0)
    parts['[Content_Types].xml']=types.replace('</Types>',item+'</Types>')
    with zipfile.ZipFile(destination/'legacy-lax.docx','w') as z:
        for name,value in parts.items():
            info=zipfile.ZipInfo(name,date_time=(2026,12,3,0,0,0));info.compress_type=zipfile.ZIP_DEFLATED
            z.writestr(info,value.encode() if isinstance(value,str) else value)

protocol=destination/'xlsx-protocol.json'
payload=json.loads(protocol.read_text());payload['fixtures']=sorted(path.name for path in destination.glob('xlsx-*.xlsx'));payload['additionalControls']='ST_Xstring, Unicode surrogate rejection, per-occurrence formula provenance, named custom properties, bounded repeated SST and legacy lax DOCX restoration'
protocol.write_text(json.dumps(payload,indent=2)+'\n')
