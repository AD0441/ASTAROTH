#!/usr/bin/env python3
"""Own synthetic controls; ImageIO output can vary across macOS versions."""
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import zipfile

root = Path(__file__).resolve().parent.parent
destination = Path(sys.argv[1]) if len(sys.argv) > 1 else root / 'Tests/AstarothTests/Fixtures'
destination.mkdir(parents=True, exist_ok=True)
with tempfile.TemporaryDirectory(prefix='astaroth-visual-') as temporary:
    env = dict(os.environ, DEVELOPER_DIR=os.environ.get('DEVELOPER_DIR', '/Applications/Xcode.app/Contents/Developer'))
    subprocess.run(['swift', str(root / 'script/make_visual_fixtures.swift'), temporary], check=True, env=env)
    for variant in ['base', 'scaled', 'jpeg', 'cropped', 'different', 'flat', 'invalid', 'missing', 'hyperlink']:
        ext = 'jpg' if variant == 'jpeg' else 'png'
        parts = {
            '[Content_Types].xml': '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/></Types>',
            '_rels/.rels': '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="main" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/></Relationships>',
            'word/document.xml': '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:body><w:p><w:r><w:t>Imagen sintética de control visual</w:t></w:r></w:p></w:body></w:document>',
            'word/media/sample.' + ext: b'invalid image' if variant == 'invalid' else (Path(temporary) / (('base' if variant in ['missing', 'hyperlink'] else variant) + '.' + ext)).read_bytes(),
        }
        if variant == 'missing':
            parts['word/_rels/document.xml.rels'] = '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="missing" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/missing.png"/></Relationships>'
        if variant == 'hyperlink':
            parts['word/_rels/document.xml.rels'] = '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="link" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/hyperlink" Target="https://example.invalid/control" TargetMode="External"/></Relationships>'
        with zipfile.ZipFile(destination / ('visual-' + variant + '.docx'), 'w') as archive:
            for name, value in parts.items():
                info = zipfile.ZipInfo(name, date_time=(2026, 12, 3, 0, 0, 0))
                info.compress_type = zipfile.ZIP_DEFLATED
                archive.writestr(info, value.encode() if isinstance(value, str) else value)
protocol = {
    'synthetic': True, 'generator': 'script/make_visual_docx.py -> make_visual_fixtures.swift',
    'base': 'own deterministic gradient/shapes 512x384', 'scaled': '256x192',
    'jpeg': 'quality 0.65', 'cropped': 'center 384x288, x64/y48',
    'different': 'different generated layout', 'flat': 'flat gray 64x64',
    'invalid': 'invalid raster bytes', 'missing': 'one valid raster plus one missing related image', 'hyperlink': 'valid raster plus external hyperlink that is never opened',
    'editor': 'programmatic OOXML media inventory, not Word-authored or layout-rendering control',
    'limits': 'ImageIO encoder/decoder and DCT arithmetic can differ across OS/architecture; no statistical calibration or universal crop guarantee',
}
(destination / 'visual-protocol.json').write_text(json.dumps(protocol, indent=2) + '\n')
