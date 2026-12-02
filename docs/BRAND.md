# Marca ASTAROTH · 0.1.0 · 2026-12-02

Descriptor: **Document Forensics & Provenance Analysis**. Autoría literal: **Creado por Sebastián Pastén F.** Apoyo: **Apoyar en Ko-fi**, [destino de familia](https://ko-fi.com/C0C51WQ1T0), abierto solo por clic. Filosofía: **Simplicidad con impacto. Concéntrate en lo que vale la pena.** No se fija un eslogan promocional propio definitivo.

## Referencias leídas
Solo lectura de `/Users/sebastian/Desktop/CODEX/`:
- NABERIUS/docs/FAMILY.md: revisión de familia 2026-11-01 y serie fotográfica 2026-11-02.
- NABERIUS/docs/BRAND.md: sello simplificado 0.3.0; BRAND_AUDIT.md: revisión 2026-10-29.
- NABERIUS/DESIGN.md (registro 0.2.0 revisado 2026-10-30) y METATRON/DESIGN.md: superficies semánticas, acento y pie discreto.
- PAIMON/docs/BRAND.md, VAPULA/docs/BRAND.md y RAZIEL/docs/BRAND.md: variantes propias, incluida identidad monocroma. No se uniforman ni modifican.
Se inspeccionó el PNG oficial de NABERIUS junto al icono generado de ASTAROTH. No se usaron sus símbolos como base de geometría.

## Procedencia del símbolo
Se consultaron [The Goetia, lámina 29 de Mathers/Crowley (1904), en FromOldBooks](https://www.fromoldbooks.org/Mathers-Goetia/pages/029-Seal-of-Astaroth/) y la [ficha Commons con revisión 1279191450](https://commons.wikimedia.org/w/index.php?title=File:29-astaroth-sigilo-ars-goetia.svg&oldid=1279191450). Ambas identifican la edición de 1904; Commons la cataloga como dominio público y publicación anterior a 1931 en EE.UU. El escaneo y el vector ajeno se consultaron como referencia, sin redistribuirlos.

La construcción nueva conserva estrella de cinco puntas, dos astas con terminales circulares y eje inferior con barra. Omite anillos exteriores, letras, puntos y volutas. Es una interpretación geométrica original, no facsímil histórico ni atribución de geometría nueva a la fuente antigua.

## Fuente única y reproducción
`Sources/AstarothApp/BrandGeometry.swift` produce el CGPath que usa SwiftUI y el generador. `script/make_brand.swift` exporta SVG editable, PNG transparentes claros/oscuros, maestro 1024, tamaños 16/32/64/128/256/512/1024 e iconset. `iconutil` crea Resources/AppIcon.icns.

```sh
swiftc Sources/AstarothApp/BrandGeometry.swift script/make_brand.swift -o /tmp/astaroth-make-brand
/tmp/astaroth-make-brand "$PWD"
iconutil -c icns Resources/AppIcon.iconset -o Resources/AppIcon.icns
```

A tamaños de 16/32 se omiten los terminales inferiores y el círculo central, con trazo reforzado de 4,2 unidades; tamaños grandes usan 2,8 unidades. La UI compacta aplica la misma reducción geométrica. No se reescala el PNG grande para obtener los tamaños pequeños.

Baldosa 874×874 en campo 1024, margen 75 y radio 194. Fuente de tinta: navy #111B26, marfil #E8E6D9; símbolo claro #234A60, oscuro marfil. Interfaz: acento adaptativo #234A60/#82B4C4, superficies y avisos del sistema. El icono no usa raster generado por IA ni recursos remotos.

Inclusión ICNS y CFBundleIconFile se verifican en el bundle. Resolver un icono con NSWorkspace no equivale a observarlo instalado en Finder/Dock. En 0.2.0 se instaló un bundle independiente con firma ad hoc. No hay notarización. Se creó una portada fotográfica promocional 2:1 mediante generación de imagen; su procedencia se registra en docs/assets/promo/photographic-cover.md. El icono de la app sigue siendo vectorial y reproducible.
