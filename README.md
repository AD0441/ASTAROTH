<p align="center"><img src="Resources/Brand/app-icon.png" width="128" alt="Icono de ASTAROTH"></p>
<h1 align="center">ASTAROTH</h1>
<p align="center"><strong>Document Forensics &amp; Provenance Analysis</strong><br>Simplicidad con impacto. Concéntrate en lo que vale la pena.</p>
<p align="center">
<img alt="macOS 14 o posterior" src="https://img.shields.io/badge/macOS-14%2B-234A60">
<img alt="Swift 6.2" src="https://img.shields.io/badge/Swift-6.2-F05138">
<img alt="Procesamiento local" src="https://img.shields.io/badge/an%C3%A1lisis-local-234A60">
<a href="https://github.com/AD0441/ASTAROTH/releases/tag/v0.4.0"><img alt="Versión preliminar 0.4.0" src="https://img.shields.io/badge/versi%C3%B3n-0.4.0_preliminar-234A60"></a>
</p>
<p align="center"><a href="https://github.com/AD0441/ASTAROTH/releases/download/v0.4.0/Astaroth-0.4.0.zip">Descargar para Apple Silicon</a> · <a href="docs/examples/README.md">Probar con un ejemplo</a> · <a href="docs/FORENSIC_METHODOLOGY.md">Conocer el método</a></p>

![Portada promocional de ASTAROTH](docs/assets/promo/photographic-cover.png)

ASTAROTH permite a docentes y revisores examinar un corpus de documentos DOCX y consultar las coincidencias desde sus fuentes. Reúne texto, estructura, datos del archivo, identificadores y rastros de edición en una aplicación nativa para Mac. Procesa los documentos en tu equipo, sin cuentas, IA ni servicios externos. Los pasajes se agrupan antes de acotar su visualización; el cuaderno conserva las interpretaciones por separado de los hechos observados.

**Versión 0.4.0 · build 5 · preliminar.** Los resultados orientan una revisión humana. Una coincidencia no establece copia, autoría, intención ni infracción académica. La portada es una pieza promocional generada; su [procedencia](docs/assets/promo/photographic-cover.md) está documentada.

## Una revisión que puedes comprobar

Crea un proyecto, incorpora hasta 40 DOCX y añade una guía o plantilla común si corresponde. Elige un par para revisar sus evidencias o calcula la matriz del corpus. El resumen muestra la similitud textual bruta y ajustada, los denominadores y la cobertura de cada análisis. Desde allí puedes revisar cada hallazgo y abrir su origen.

| Pestaña | Qué permite revisar |
|---|---|
| Resumen | Documentos, referencia, métricas reales y cobertura por dimensión. |
| Texto | Pasajes consecutivos A/B, texto original, referencia visible y lectura por páginas. |
| Estructura | Párrafos, tablas y estilos explícitos en su orden de aparición. |
| Metadatos | Valores registrados en ambos archivos, estados y fuentes. |
| Identificadores | Marcas internas compartidas y número de apariciones. |
| Recursos | Identidad exacta y candidatos de parecido visual para reescalado, JPEG y algunos recortes; miniaturas, región probada y origen. |
| Edición | Inserciones, eliminaciones, comentarios y texto oculto explícito conservados. |
| Cuaderno | Notas, estados y marcadores manuales con historial, ligados al par y a la referencia. |
| Matriz | Métricas brutas/ajustadas por par y frecuencia de grupos en documentos indexados. |

Los botones **«?»** explican cada análisis y tipo de evidencia en palabras sencillas, con un ejemplo y su límite. Las ayudas se abren al pulsar; puedes cerrarlas con la cruz o Escape. Los términos y valores originales siguen disponibles en el inspector.

En Recursos, elige **Parecido visual → Buscar versiones de imágenes**. Los candidatos usan distancia de 63 bits, sin porcentaje de copia. Se prueban regiones fijas: no se cubre cualquier recorte o edición. Abre ambos orígenes y guarda tu revisión en el cuaderno. Desde **Guardar y exportar → Informe PDF…** puedes compartir el análisis. [Método y límites de 0.4](docs/RELEASE_0_4.md).

La referencia descuenta solo grupos de tres palabras del cuerpo actual. Conserva el resultado bruto y el ajustado; no elimina coincidencias de imágenes, estilos o identificadores. No hay una nota global de culpabilidad. [Alcance de la versión](docs/STATUS.md) · [Diseño del análisis visual](docs/UX_ANALYSIS.md).

## Capturas de la aplicación

Capturas finales de 0.4.0 con el corpus sintético: [pasajes y referencia](docs/screenshots/v03-passages-light.png), [ventana pequeña](docs/screenshots/v03-passages-minimum-light.png), [matriz](docs/screenshots/v03-matrix-light.png), [cuaderno](docs/screenshots/v03-notebook-light.png) y [miniaturas](docs/screenshots/v03-resources-light.png). El alcance de la comprobación está en [VALIDATION](docs/VALIDATION.md).

![Revisión visual de imágenes en ASTAROTH](docs/screenshots/v04-visual-wide-light.png)

## Descargar e instalar

1. Descarga el ZIP de la [versión preliminar](https://github.com/AD0441/ASTAROTH/releases/tag/v0.4.0) y descomprímelo.
2. Mueve **Astaroth.app** a **Aplicaciones**.
3. Abre la app y crea un proyecto, o usa el [ejemplo completamente sintético](docs/examples/README.md).

El paquete publicado está compilado para **Apple Silicon**. Requiere macOS 14 o posterior; la ejecución local se verificó en un M1 con macOS 27.3. Tiene firma **ad hoc**: no dispone de Developer ID ni notarización, por lo que macOS puede impedir la primera apertura de una descarga. Consulta la [guía de Apple para abrir apps de forma segura](https://support.apple.com/es-es/102445) antes de decidir si permites la apertura. No se modifica Gatekeeper.

Los proyectos `.astaroth` contienen copias completas de los documentos, texto y metadatos. Elige dónde guardarlos y con quién compartirlos. El esquema 2 conserva los originales y reconstruye el texto extraído al abrir; acepta proyectos del esquema 1. PDF reúne fuentes, pasajes completos, resultados del par, matriz y últimas notas, con límites explícitos. JSON exporta evidencias y todo el historial; CSV resume todos los pares calculados y el número de anotaciones; neutraliza prefijos clásicos de fórmulas.

## Construir desde el código

Requiere Xcode con Swift 6.2 o posterior. La primera resolución de ZIPFoundation necesita internet durante desarrollo; la aplicación no descarga recursos.

```sh
./script/test.sh
./script/test.sh -c release
RELEASE=1 ./script/build_and_run.sh --build-only
./script/install.sh
```

`--build-only` crea `dist/Astaroth-0.4.0.zip` y un enlace `dist/Astaroth.app` a una copia temporal verificada fuera del Escritorio sincronizado. Si esa copia se limpia, vuelve a construir o extrae el ZIP. El instalador copia a `/Applications/Astaroth.app`; si ya existe, exige cerrar la app y usar `./script/install.sh --replace`, que conserva la instalación anterior como respaldo. Para abrir una versión de desarrollo sin instalar: `./script/build_and_run.sh`.

**67 pruebas en 11 suites** pasan en Debug y Release en el entorno local registrado. La CI compila, prueba y verifica la firma del ZIP reextraído. Esto no equivale a una validación de detección de plagio ni a una auditoría completa de interfaz. [Validación y límites](docs/VALIDATION.md).

## Alcance y continuidad

Adquisición de solo lectura con SHA-256, límites de contenedor/XML, fuentes localizables, guardado atómico y verificación de bytes/resultados al reabrir. La comparación textual usa Jaccard de conjuntos de tres palabras dentro de párrafos; no comprende el significado ni detecta por sí sola paráfrasis.

Entrada PDF/OCR, XLSX, corpus masivos y genealogía siguen en el [roadmap](docs/ROADMAP.md). La app no reproduce el diseño completo de Word, recupera todas las versiones ni deduce quién copió a quién.

## Documentación

- [Estado](docs/STATUS.md) · [Validación](docs/VALIDATION.md) · [Pruebas](docs/TESTING.md) · [Cambios](CHANGELOG.md)
- [Método](docs/FORENSIC_METHODOLOGY.md) · [Requisitos](docs/REQUIREMENTS.md) · [Arquitectura](docs/ARCHITECTURE.md)
- [Marca](docs/BRAND.md) · [Familia](docs/FAMILY.md) · [Límites](docs/LIMITATIONS.md)
- [Privacidad](docs/PRIVACY.md) · [Seguridad](SECURITY.md) · [Licencias de terceros](THIRD_PARTY_LICENSES.md)

Creado por **Sebastián Pastén F.** · [Apoyar en Ko-fi](https://ko-fi.com/C0C51WQ1T0)

De la misma familia: [METATRON](https://github.com/AD0441/METATRON) · [NABERIUS](https://github.com/AD0441/NABERIUS) · [PAIMON](https://github.com/AD0441/PAIMON) · [VAPULA](https://github.com/AD0441/VAPULA) · [RAZIEL](https://github.com/AD0441/RAZIEL).
