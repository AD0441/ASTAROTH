# Validación

## Entrega 0.8 · 2026-12-10

Código funcional `95b62b54638d584cdedb236173d56e80df214a26`: 140 pruebas / 21 suites Debug y Release locales y en [CI Swift 6.2.4](https://github.com/AD0441/ASTAROTH/actions/runs/48566653653). La CI final construye y verifica firma estricta tras reextraer el ZIP. [Registro](evidence/v08-ci.json). Los commits posteriores solo actualizan documentación y evidencia; no cambian el ejecutable probado.

Revisión estática independiente aprobada. Se conservan motor, parsers, almacenamiento, informes y pruebas de 0.7. La primera revisión visual pidió reconstruir Comparación: se alineó el inspector con las métricas, se agruparon referencia/parcialidad, se diferenció el menú de lectura y se hicieron visibles texto A/B y accesos a origen/anotación. Las 17 capturas finales de seis destinos, claro/oscuro, mínimo, ayuda, vacío y tres formatos son válidas. [Procedencia](screenshots/v08-provenance.md). La ayuda inicialmente vacía se recapturó eligiendo el popover visible y no una ventana auxiliar invisible de SwiftUI; no se alteró la app para corregir la captura.

El arnés comprueba los límites de marca, navegación, título y exportación en ventana mínima 940 × 692 pt. Se comprobó el cambio de pasaje/página y una nota conservada en Cuaderno en `571b080`; los cambios posteriores solo ajustan alturas y orden explicativo. La copia QA de `95b62b5` coincide en UUID y las 40 secciones Mach-O respaldadas por archivo con producción. [Equivalencia](evidence/v08-qa-code-equivalence.json). No es una suite completa de interfaz, teclado, paneles o VoiceOver.

La revisión completa final declara resuelta la reconstrucción material, sin más cambios de código, capturas ni recursos. Conserva `disposition: fix` por recepción/cierre administrativo. El usuario ordenó «inslala y termina» después de ver la versión construida y su estado pendiente. Se entrega conforme a esa instrucción; el CLI no aceptó esa frase como degradación explícita de la maqueta y conserva 59,57 %, hero abierto y `forced=null`. No se presenta como pase automático ni se fabrica recepción de navegador. [Revisión](../.impeccable/review/v08/finish-review.md) y [pase de dictamen](../.impeccable/review/v08/finish-verdict.md).

Instalada 0.8.0 build 9 en `/Applications/Astaroth.app`; firma estricta válida y SHA del ejecutable `b963d65089d2d63af76dcd8ed2e200d8672afac8b8c5ecef93cb65f807fa7f99`, idéntico al ZIP reextraído. Archivo Apple Silicon SHA-256 `bfd3f267f7e724abb09e121f0e80a36769f1d9204e9767186067149f880216b3`. Se conserva respaldo 0.7. [Paquete e instalación](evidence/v08-package.json).

Firma ad hoc; sin Developer ID ni notarización. Persisten aceptación amplia de editores reales, rendimiento de corpus máximos y accesibilidad integral. PDF sin OCR y Word sin paginación inventada. No se añade indicador ni calibración de plagio.

Cierre de entrega: [PR #6 fusionado](https://github.com/AD0441/ASTAROTH/pull/6), tag `v0.8.0` sobre `995478b650ea47549d5115602ba9fd08de360e9d`, [publicación preliminar 0.8](https://github.com/AD0441/ASTAROTH/releases/tag/v0.8.0). Se descargaron los ocho assets publicados: ZIP/checksum y tres proyectos sintéticos con sus informes PDF. Hashes coincidentes con originales locales, checksum válido y ejecutable reextraído idéntico al instalado con firma estricta válida. [Prueba de descarga](evidence/v08-published-assets.json). Apertura de la app instalada observada, sin atribuirle otra aceptación de accesibilidad: [registro de ejecución](evidence/v08-installation-runtime.json).

Retención completada: entregas y etiquetas 0.8/0.7, ZIPs locales 0.8/0.7, app 0.8 y respaldo 0.7. Retirados entrega/etiqueta 0.6, ZIP y respaldo instalable de esa versión; historia del código, ramas, ejemplos y documentación preservados. [Registro de retención](evidence/v08-retention.json).

## Evidencia actual 0.4

Apple M1 / 8 GiB, macOS 27.3, Xcode 27.2, Swift 6.4.2. 82 pruebas / 13 suites Debug y Release locales. La CI final [47041842723](https://github.com/AD0441/ASTAROTH/actions/runs/47041842723) sobre `dce0168` pasa Debug, Release, construcción, firma del ZIP reextraído y artefacto Intel con Swift 6.2.4. La primera CI detectó una expresión de varianza demasiado compleja para Swift 6.2; se dividió en pasos aritméticos equivalentes. La descarga Apple Silicon se compila localmente; no se confunde con el artefacto Intel.

Nueve controles OOXML programáticos propios: base, reescalado, JPEG, recorte central, patrón distinto, imagen plana, bytes inválidos, imagen interna ausente e hipervínculo externo. Los controles de transformación encuentran candidatos; el patrón distinto no coincide en este ejemplo. Plano/inválido quedan no disponibles; la identidad de bytes sigue comprobándose. Una imagen interna ausente marca cobertura parcial; un hipervínculo no reduce por sí solo la cobertura de imágenes incorporadas. No hay validación estadística, nuevos documentos Word o promesa sobre cualquier recorte.

Se invirtió temporalmente el umbral visual: fallaron los tres controles de reescalado/JPEG/recorte; se restauró antes de las suites completas. La persistencia reconstruye el resultado desde los originales y rechaza alteraciones. Puede fallar una verificación si cambia la decodificación entre macOS/arquitecturas; no se promete portabilidad universal de firmas.

El PDF se prueba mediante PDFKit: conserva inicio/centro/final de ambos pasajes de 1801 palabras, Unicode, hashes, contexto histórico, últimas notas, fuentes con nombres repetidos y pasajes reconstruidos de un proyecto real de esquema 1. Superar límites o cancelar conserva un destino previo. Se renderizaron e inspeccionaron las cinco páginas del ejemplo público; el rasterizador nativo confirma tinta de encabezado en cada página. No se acredita accesibilidad PDF etiquetada o compatibilidad de todos los lectores.

Un arnés MainActor con Workspace.swift real verifica conservación del resultado visual al repetir el par y abrir una ficha textual, ausencia de herencia al cambiar de par, retorno dirigido desde el cuaderno y cancelación atómica. Fuente y resultado en v04-workspace-*. No equivale a aceptación exhaustiva de controles gráficos.

La revisión independiente de código corrigió conservación del resultado visual, renovación de miniaturas, pasajes de esquema 1, fuentes homónimas y cobertura; su dictamen final resuelve los hallazgos reportados. Se capturaron y abrieron cinco vistas finales: claro, oscuro, ventana mínima, ayuda y cuaderno. QA usa preferencias/identificador separados; UUID y 40 secciones compiladas coinciden con producción, según v04-qa-code-equivalence.json. Los primeros intentos negros o con estado incorrecto se descartaron. La revisión visual independiente devolvió `disposition: ship` en las cinco vistas y las cinco páginas del ejemplo, sin hallazgos materiales. Informe completo en .impeccable/review/v04/finish-review.md; el primer agente no llegó a revisar por límite de uso y se reintentó una vez con contexto nuevo.

La app 0.4.0 / build 5 está instalada en /Applications/Astaroth.app; se conservó respaldo de 0.3. El ejecutable instalado coincide con el paquete local y su ZIP reextraído, todos verificados con firma estricta. Hashes y commit fuente en v04-package.json. SHA-256 del ZIP: `b23419f38e67ae4338dea586c6fc99a775b92bfd761a904dd49fc769b8581f52`.

El documentador independiente comparó capturas, PDF, vistas y registros de paquete: extensión compatible sin tokens nuevos. Preservó DESIGN.md y dejó separada la deuda anterior de documentación (incluido el sidecar ausente). Informe: .impeccable/review/v04/documentation-review.md.

Paneles de guardado/exportación, teclado y VoiceOver integrales, rendimiento de corpus máximos, más versiones de macOS, Developer ID y notarización siguen fuera de la aceptación comprobada. Firma ad hoc, sin entitlement de red. Las notas son manuales; ningún candidato atribuye copia o autoría.

## Registro histórico 0.3

### 0.3.0 build 4 · 2026-12-03

## Evidencia actual

Apple M1 de 8 GiB, macOS 27.3, Xcode 27.2 y Swift 6.4.2. 67 pruebas / 11 suites pasan en Debug y Release. La condición de predecesor del historial se invirtió temporalmente: su regresión falló; el código se restauró antes de las suites completas. Registros en docs/evidence/v03-*.txt.

Tres controles sintéticos nuevos guardados por Microsoft Word 16.107: referencia compartida, respuesta base y respuesta independiente. Siete grupos de tres palabras comunes en bruto, cero tras referencia. Se verificaron los tres hashes después de cerrar exclusivamente esos archivos; no se publican sus propiedades ni los DOCX locales. Informe v03-word-controls.json. No prueba cambios retenidos reales o compatibilidad amplia entre editores. Los primeros intentos agotaron el tiempo; el guardado funcionó usando rutas HFS nativas.

El corpus público de siete sujetos y referencia genera 21 pares, un par detallado y dos eventos de una nota artificial. Se verificaron guardado, reapertura y JSON/CSV. Una ejecución directa del benchmark Release tardó 0.32 s de pared y registró 10.2 MiB de RSS máximo, en este caso muy pequeño; incluye adquisición, parsing, par/pasajes, matriz, guardado/reapertura y exportación. No mide un corpus máximo, batería, arranque o uso cotidiano. Registro v03-corpus-time.txt; el benchmark de 50000 tokens de 0.1 es histórico.

Revisión de código por otro modelo: resueltos normalización histórica/Unicode, rangos de referencia, persistencia redundante y límites, cambios atómicos, contexto dirigido A/B, referencia histórica, denominadores, exclusiones desconocidas, historial y descarte de borradores. Dictamen estático, no batería de UI.

CI [47004448643](https://github.com/AD0441/ASTAROTH/actions/runs/47004448643) completa y correcta sobre 1731bc1: Swift 6.2.4 / macOS Intel, Debug/Release 67 pruebas / 11 suites, construcción, firma del ZIP reextraído y carga del artefacto. La primera CI señaló una expresión de presupuesto costosa para Swift 6.2; dividirla en enteros tipados conservó su significado. La descarga Apple Silicon se construye localmente, separada del artefacto Intel de CI.

Un arnés temporal compila Workspace.swift real con módulos Debug sobre MainActor, sin ventanas. Verificó cancelación conservando proyecto/selección, rechazo de edición con clave ajena, guardado de nota, rechazo y descarte de un borrador mayor que 8 MiB y guardado/reapertura conservando los eventos previos. Fuente y resultado en v03-workspace-check.swift y v03-workspace-result.txt. No aumenta el recuento de 67 pruebas ni acredita controles gráficos.

CI final [47034568081](https://github.com/AD0441/ASTAROTH/actions/runs/47034568081) correcta sobre 104da62, incluyendo la corrección de contraste: Swift 6.2.4, 67 pruebas / 11 suites en Debug y Release, construcción, firma del ZIP reextraído y artefacto Intel. Registro resumido v03-ci.txt. La app Apple Silicon instalada y el ZIP local final tienen el ejecutable SHA-256 1fc29382365e58a576eaf7f9d7422d74070317a5c4d89f8345d7cef7c130fd52.

## Paquete e instalación 0.3

ZIP Apple Silicon reextraído y verificado con codesign estricto. Sandbox y user-selected.read-write, sin entitlement de red. Ejecutable instalado en /Applications/Astaroth.app idéntico al ZIP; versión 0.3.0 / build 4. El instalador conservó la versión anterior como respaldo. Hashes y commit fuente en v03-package.json. Firma ad hoc, sin Developer ID o notarización.

## Revisión visual · confirmación del 2026-12-03

Tras el nuevo desbloqueo se capturaron e inspeccionaron ocho archivos finales: pasajes claro/oscuro, ventana 1000×680 con texto apilado, editor de anotación, cuaderno, matriz clara/oscura y miniaturas. Todas muestran el corpus sintético y el último plegado de referencias/cobertura. Una captura previa del compositor no correspondía a la candidata y fue descartada; no se utilizó para aprobar el resultado.

Se usó una copia QA temporal con bundleID y firma ad hoc separados para evitar mutaciones en proyectos del usuario. Se verificó que su UUID compilado y las 40 secciones del MachO con datos son idénticos al ejecutable de producción instalado; solo difieren el identificador de envoltorio y su firma. Prueba: v03-qa-code-equivalence.json. La revisión completa del nuevo set pidió un ajuste de contraste claro. Se corrigió en 104da62 y se recapturaron las mismas ocho vistas. El verdict pass resolvió el único hallazgo: pasaje 11.58:1 claro / 8.18:1 oscuro, matriz 11.58:1 y cuaderno 12.45:1. Disposición ship al alcance del fix; no aprobación exhaustiva de la interfaz. El intento previo bloqueado devolvió recapture y no sustenta este resultado.

La revisión automática rechazó Nuevo proyecto en la app instalada por el riesgo de sustituir cambios sin guardar. No se ejecutó esa acción; se continuó con el corpus aislado de QA. No se tocaron proyectos del usuario. La escritura de notas mediante AX no quedó confirmada; su lógica se verificó con el arnés MainActor. Paneles de guardado/exportación, cierre completo, VoiceOver y teclado integral siguen sin aceptación exhaustiva. No hay notarización.

## Registro histórico de 0.2 y 0.1

### Registro de versiones anteriores

## Entorno
Apple M1, MacBookPro17,1, 8 GiB; macOS 27.3 (26C5047e), Swift 6.4.2, Xcode 27.2 (27B52). Deployment target macOS 14; ejecución en macOS 14 no comprobada.

## Xcode
Xcode completo ya estaba instalado en /Applications/Xcode.app. `xcodebuild -version`, `-checkFirstLaunchStatus` y ubicación de xctrace funcionaron usando DEVELOPER_DIR. Selector global continúa en CommandLineTools porque el cambio requiere contraseña de administrador; los scripts seleccionan Xcode localmente, sin descarga duplicada.

## Compilación y pruebas
Debug y Release: 37 pruebas / 6 suites sin fallos. Release build de Astaroth correcto; logs en evidence/. El manifiesto de ZIPFoundation 0.9.20 emite advertencia por watchOS v4 de la dependencia, ajena al target macOS. No se ocultó ni modificó el checkout.

## Medición sintética
Tres ejecuciones secuenciales Release: adquirir/extraer dos DOCX de 50000 tokens y una referencia, comparar y obtener resultado. Cada sujeto tiene 5000 párrafos; tamaños comprimidos [108212, 108240, 1163]; unión de 3-gramas 40003.

Tiempos: 3.046, 2.677, 1.846 s. Mediana **2.677 s**. Pico residente del proceso **54.0 MiB**. Las tres huellas deterministas coinciden. Datos: evidence/benchmark-m1.json.

Una medición acotada en este M1; no mide batería, CPU en reposo, GPU, arranque ni un máximo universal. No se probaron M2/M3 ni corpus reales de estudiantes. Reproducir con `swift run -c release AstarothBench Tests/AstarothTests/Fixtures`.

## Bundle y paquete
Firma ad hoc con app-sandbox y user-selected.read-write; sin permisos de red. ZIP extraído fuera del Escritorio pasó `codesign --verify --deep --strict`. Incluye ICNS y exactamente los bundles de recursos de App y ZIPFoundation, sin tests/fixtures. NSWorkspace resolvió el icono (system-app-icon.png); no se observó una instalación en Finder o Dock.

File Provider añadió FinderInfo a los sub-bundles al moverlos al Escritorio sincronizado y la verificación posterior falló. Se corrigió el empaquetador: copia firmada temporal en /private/tmp, ZIP durable sin recursos extendidos en dist y enlace local al bundle temporal. La verificación final se hace sobre el ZIP reextraído. En 0.2.0 se añadió instalación explícita con copia de respaldo. Sin notarización, Developer ID o aceptación de Mac App Store.

## Interfaz
Capturas reales en .impeccable/review/: proyecto y comparación claros, comparación/inspector/evidencias oscuros y ventana mínima. Se inspeccionó cada captura conservada para comprobar su contenido; se descartaron capturas mal nombradas tomadas antes de actualizar la UI. La carga por Finder del proyecto sintético y Comparar desde menú mostraron 1/3 bruto y 0/2 ajustado. Las capturas de evidencia preceden al ajuste de «Coincidencia factual» a «Observación factual» para incluir diferencias.

CUA y Node REPL no arrancan por un enlace simbólico en la raíz del workspace. Se usaron AppleScript/AX y capturas exclusivamente de ventanas ASTAROTH identificadas por PID/CGWindowID. La captura de escritorio completo fue rechazada por revisión automática por contenido privado ajeno y no se ejecutó; se reemplazó por capturas de la ventana de la app.

Importación/exportación completas desde paneles, diálogo de cierre/salida, arrastre, VoiceOver y navegación integral por teclado: pendientes de aceptación UI fiable. La protección de cierre se añadió tras revisión independiente de código; no se certifica por compilar.

## Cambios y comprobaciones 0.2.0
Seis pruebas nuevas verifican filtros por dimensión, unión de propiedades sin perder estados/valores, recuento de identificadores, igualdad exacta de recursos, prioridad de errores frente a ausencias y selección del segmento original. Debug y Release: 37 pruebas / 6 suites. Registros específicos `evidence/v02-debug-tests.txt` y `evidence/v02-release-tests.txt`.

Bundle Release 0.2.0 build 2 instalado en `/Applications/Astaroth.app` y verificado con `codesign --verify --deep --strict`. El ejemplo sintético se cargó mediante `open -a /Applications/Astaroth.app ...`; CGWindow informó el título «Revisión documental sintética». Se incorporó cola nativa de apertura de archivos antes de que la vista esté disponible. La aceptación de cierre/exportación sigue pendiente.

La sesión estaba bloqueada (`CGSSessionScreenIsLocked=1`) durante la nueva revisión visual. Las capturas negras, vacías o de una sección incorrecta se descartaron. No se certifica la apariencia final, los popovers ni la navegación por teclado de 0.2.0 por haber compilado. La revisión independiente debe registrar este límite.

## Compatibilidad y paquete 0.2.1
La primera CI en macOS 15.8.2/Swift 6.2.4 encontró una expresión CSV que excedía el presupuesto de comprobación de tipos; se separó en variables tipadas. La salida CSV del ejemplo se regeneró y `cmp` confirmó igualdad byte a byte con 0.2.0. Debug y Release locales vuelven a pasar 37 pruebas / 6 suites (evidence/v021-debug-tests.txt y v021-release-tests.txt).

0.2.1 build 3 fue instalada y comparada con el ZIP reextraído: ejecutables idénticos y firma estricta válida. Las limitaciones visuales y de notarización siguen vigentes. Resultado CI remoto registrado en la evidencia de entrega 0.2.1.

El siguiente intento CI Intel compiló el motor y las pruebas, pero Swift 6.2.4 abortó en IRGen del dashboard al generar una conversión de setter aislado. Se sustituyeron las referencias a workspace.rename por cierres explícitos en ambos campos de nombre, sin cambiar interfaz, aislamiento o persistencia. La compilación Release local volvió a pasar.

## Cierre de entrega 0.2.1
CI 46961378658 correcta: macOS Intel/Swift 6.2.4, 37 pruebas en seis suites en Debug y Release, empaquetado, firma estricta tras reextraer ZIP y artefacto CI. Código 3cfe76e698b85931dd04a9365021ce1345f62579. El artefacto de CI es Intel; la descarga de release es el paquete Apple Silicon construido localmente, cuyo binario coincide con la instalación.

El usuario desbloqueó macOS. Se conservaron ocho capturas reales correctamente identificadas en `screenshots/`, con el ejemplo público sintético. El revisor visual fresco devolvió `ship`, sin hallazgos materiales en el alcance observado: dashboard claro en tamaño amplio/mínimo, ayuda, diferencias, metadatos, recursos, edición y visor de origen. Estructura e Identificadores solo se inspeccionaron estáticamente. CUA no estuvo disponible; la automatización nativa de menús/AX resultó parcial con varias instancias y hojas abiertas. Se descartó cada captura incorrecta; no constituye una batería completa de UI.

El documentador confirmó continuidad del sistema vigente y DESIGN.md preservado. No se certifican VoiceOver, recorrido integral por teclado, exportación mediante panel, diálogo de cierre/salida ni todos los formatos DOCX. Firma ad hoc; no notarización. Las limitaciones anteriores sobre la sesión bloqueada describen el primer intento, no impiden estas comprobaciones posteriores.

## Validación 0.5 · Excel y Resumen global

Código funcional final: `bd2178a2741ec01938c39b156d2a8c9055b14448`. El último cambio reduce solo mínimos de cinco columnas del dashboard. 108 pruebas / 17 suites Debug y Release locales en M1/macOS 27.3, Swift 6.4.2. Los controles nuevos cubren direcciones A1, SST/rich text/escapes, cachés y fórmulas sin ejecución, fuentes por ocurrencia, nombres de propiedades, XML/OPC adversario y presupuesto de expansión lógica antes de JSON. 32 MiB de modelo estimado, cobro conservador UTF-8×6 por ocurrencia. Retirar el cargo SST hizo fallar la regresión del presupuesto; código restaurado y suite verde. Registro resumido en `evidence/v05-mutation.txt`.

La revisión independiente encontró y permitió corregir expansión SST, atribución de fórmulas por celda, propiedades personalizadas, compatibilidad DOCX histórica, estados de matriz y acceso desde el resumen a evidencias activas. También se excluyen explícitamente propiedades compuestas de la coincidencia escalar, conservando XML. Los cambios finales de compatibilidad de compilador conservan el resultado de `definedNames` y usan un setter MainActor explícito.

Arnés contra `Workspace.swift` real: adquisición XLSX esquema 3, cambio Excel→DOCX con elección compatible de B, nota dirigida, preservación visual al abrir evidencia activa, cancelación sin publicar resultados y guardado/reapertura. Fuente y resultado en `evidence/v05-workspace-*`. No sustituye aceptación completa de paneles o VoiceOver.

El ejemplo público `Corpus-Excel-sintetico` se guarda, reabre y exporta PDF/JSON/CSV. Se inspeccionaron las 14 páginas raster del PDF: resumen, hashes, métodos separados, hojas/celdas, fórmulas originales, inventario visual, quince pares y una nota artificial. Controles programáticos propios; no se afirma autoría Excel ni compatibilidad amplia con editores. No se modificaron originales académicos.

CI Swift 6.2.4 detectó un timeout del comprobador de tipos en extracción de nombres y un fallo IRGen al pasar `workspace.rename` como setter. Se separó la expresión y se usó un cierre explícito; resultados definitivos de CI, capturas finales y distribución se añaden al cerrar la entrega. Persisten las limitaciones de auditoría completa de teclado/VoiceOver, paneles y otros sistemas; firma ad hoc sin notarización.

Capturas finales en `screenshots/v05-*`: dashboard amplio/mínimo, Excel claro/oscuro, celdas, ayuda y matriz. Se usó QA aislada sobre el corpus público sintético; UUID y 40 secciones Mach-O respaldadas por archivo idénticas al paquete final (identificador y firma QA diferentes). Se reemplazó una captura parcial antes del handoff. Las capturas inspeccionadas no certifican recorrido completo por teclado, VoiceOver ni paneles de archivo.

El finisher inspeccionó ocho capturas y catorce páginas PDF, devolviendo `fix` por el recorte de «Revisar» al ancho mínimo. `bd2178a` reduce 50 pt la suma de mínimos, conservando el botón de 65 pt y los anchos ideales. Recapturas mínimo/amplio del último paquete para puntuación; las otras superficies conservan sus capturas de `c6c6aa9`, anterior únicamente a ese ajuste de columnas.

La puntuación del finisher devolvió `resolved` y `disposition: ship` para el único arreglo, sin regresiones materiales en las recapturas. Documentador confirmó sistema preservado. Informes completos en `.impeccable/review/v05/`; no es certificación de accesibilidad completa.

Paquete final Apple Silicon instalado en `/Applications/Astaroth.app`, versión 0.5.0/build 6, con respaldo de la versión previa. Se verificaron firma estricta, ZIP reextraído y SHA-256 de ejecutable instalado idéntico al paquete. SHA del ZIP y binario en `evidence/v05-package.json`. Firma ad hoc, no Developer ID/notarización; no se modifica Gatekeeper.

La CI [47169257499](https://github.com/AD0441/ASTAROTH/actions/runs/47169257499) de `c6c6aa9` completó Debug/Release, archivo y firma tras reextracción en macOS Intel/Swift 6.2.4. La CI final de `bd2178a` comprueba además las cinco constantes de ancho mínimo. El artefacto de CI es Intel; el paquete distribuido e instalado es Apple Silicon local.

CI final [47171026929](https://github.com/AD0441/ASTAROTH/actions/runs/47171026929), fuente `bd2178a2741ec01938c39b156d2a8c9055b14448`: **success**. 108 pruebas / 17 suites en Debug y Release, construcción y firma estricta tras extraer ZIP, artefacto Intel subido. Registro `evidence/v05-ci.json`. Los commits posteriores son exclusivamente documentación/evidencia y no cambian Sources, Tests, script, Package ni CI.

Entrega 0.5: [release](https://github.com/AD0441/ASTAROTH/releases/tag/v0.5.0), ZIP Apple Silicon/checksum y proyecto/PDF completamente sintéticos. Se conservan las limitaciones de firma ad hoc, controles programáticos, sintaxis acotada de fórmulas y aceptación de accesibilidad/paneles.

## Validación 0.6 · revisión localizada

Fuente funcional final `a5109a8b68ebd4f4a989e1687c69944155c735db`. 130 pruebas / 20 suites Debug y Release locales (M1, 8 GiB, macOS 27.3, Xcode 27.2, Swift 6.4.2). [CI 47183801554](https://github.com/AD0441/ASTAROTH/actions/runs/47183801554): success con Swift 6.2.4/macOS Intel; 130 pruebas Debug y Release, paquete, firma estricta tras extracción y artefacto. La distribución Apple Silicon se construyó localmente. Evidencia en `evidence/v06-{debug-tests,release-tests}.txt` y `v06-ci.json`.

Cobertura de posiciones: solapamientos/repeticiones, referencia que afecta numerador y base, párrafos cortos, Unicode, independencia del límite de 500 pasajes, cancelación, tiempo y tokens. Quitar temporalmente la exclusión de referencia del numerador hizo fallar dos expectativas; se restauró antes de las suites completas. Rangos: límites, hojas, formas, tipos, fórmulas no soportadas, duplicados, ausencia/caché vacía y persistencia alterada. No se amplía el lenguaje de fórmulas ni se recalculan resultados.

La revisión independiente aprobó las correcciones de caché de texto vacía y carga tipada de fuentes (`v06-review-correctness.md`). El arnés de Workspace real comprobó preferencias compartidas, referencias compatibles, conservación del rango/visual al repetir, cancelación atómica, cambio a Word, notas, guardado/reapertura y rechazo de fuentes antiguas durante carga/error (`v06-workspace-*`). No sustituye aceptación completa por UI.

Los ejemplos `Revision-06-Word` y `Revision-06-Excel` son íntegramente sintéticos. Word: cobertura bruta A18/18 y B18/20; ajustada A9/9 y B9/11. Excel: A1:C3 frente a A4:C6; ocho valores iguales y una posición sin valores en ambos lados. Se reabrieron con verificación de integridad. JSON/CSV/PDF conservan métodos y bases separados. Se rasterizaron las 14 páginas Word y 17 Excel; la inspección visual es por muestra, no todas las páginas. El agente principal inspeccionó Word02 y Excel02/03/04/17, incluidas fuentes de fórmula y nota manual final. Los límites PDF de 200 páginas/16 MiB y truncado declarado de campos permanecen vigentes.

Capturas finales en `screenshots/v06-*`, solo ventanas de QA con documentos sintéticos, por PID/CGWindowID. Se inspeccionaron dashboard amplio/mínimo/claro/oscuro, fuentes A/B, rangos amplio/mínimo/claro/oscuro, cobertura Word y ayuda de rangos. Se descartaron capturas auxiliares negras o mal identificadas. QA aislada: UUID y 40 secciones Mach-O respaldadas por archivo idénticas a distribución, identificador/firma distintos (`v06-qa-code-equivalence.json`). CUA/Node no arrancan por un enlace simbólico de la raíz configurada; se empleó AppKit/AX. No certifica VoiceOver, teclado integral, paneles de archivo, todos los editores ni otros sistemas.

Instalación 0.6.0/build 7 completada con respaldo de la app anterior en Aplicaciones. Firma estricta válida en ZIP reextraído e instalación; ejecutables SHA-256 idénticos. `evidence/v06-package.json` registra hashes y alcance. Firma ad hoc, sin Developer ID/notarización ni cambios a Gatekeeper.

Cierre visual independiente: `disposition: ship`, sin hallazgos materiales. Inspeccionó las nueve capturas requeridas y cuatro páginas PDF (Word02/14, Excel02/05); informe en `.impeccable/review/v06/finish-review.md`. Documentador confirmó continuidad del sistema y no cambió DESIGN.md; dejó explícita la deriva preexistente de navegación, sidecar y acento en `documentation-review.md`. No constituye una auditoría integral de accesibilidad.

Entrega 0.6: [release](https://github.com/AD0441/ASTAROTH/releases/tag/v0.6.0), ZIP Apple Silicon/checksum y dos proyectos/PDF sintéticos. Los commits posteriores a a5109a8 solo incorporan documentación, capturas, ejemplos y evidencia; no alteran Sources, Tests, script, Package ni CI ya validados.


## Validación 0.7 · PDF y aceptación nativa acotada

Fuente funcional final `ebeb11ef873821fa9c10b5ab7201224b04de92bf`. 140 pruebas / 21 suites Debug y Release locales; [CI 47561618413](https://github.com/AD0441/ASTAROTH/actions/runs/47561618413) correcta en Swift 6.2.4/macOS Intel con ambas configuraciones, construcción, firma estricta del ZIP reextraído y artefacto. La distribución Apple Silicon se construyó localmente. La primera CI detectó incompatibilidad de `@main` en `main.swift` al añadir un segundo archivo al benchmark; se renombró a `AstarothBenchmark.swift` sin cambiar su entrada. Evidencia en `evidence/v07-ci.json` y registros de pruebas.

Diez pruebas nuevas cubren PDF válido/cifrado/corrupto, presupuestos y cancelación interna, Unicode UTF-16, límites entre páginas, referencias parciales, PDF sin texto comparable (N/D), rangos exactos, ausencia de falsas diferencias por paginación, persistencia esquema 4 y rechazo de manipulación, PDF/JSON/CSV y disponibilidad de origen independiente del índice de comparación. Desactivar temporalmente la razón de indisponibilidad hizo fallar tres expectativas; se restauró antes de las suites finales. Revisión independiente estática aprobada tras corregir también consumidores de disponibilidad, procedencia en CSV y selección PDFKit exacta (`v07-review-correctness.md`).

Arnés de los objetos reales del ejecutable: visor de una página, selección exacta, aumento de zoom, error ante discrepancia y liberación; acciones/enlaces de PDF inertes; Workspace DOCX/PDF, referencia parcial, filtro compartido y cierre limpio. El delegado de aplicación recibe dos PDF y publica esquema 4. Un primer arnés encontró recursión al usar la vista como su propio delegado: se sustituyó por un objeto separado, y el arnés final pasa. PDFKit emite un diagnóstico durante la copia/liberación de página; las capturas muestran renderizado correcto. No se presenta como una auditoría integral de eventos por teclado o VoiceOver. Fuente/resultados en `evidence/v07-native-*`.

Word y Excel 16.107 se comprobaron instalados. Word produjo un DOCX sintético nuevo; el arnés verificó su marcador, diez grupos compartidos con PDF y conservación de bytes/hash. No es un PDF exportado por Word. Los intentos de guardado de Excel no produjeron un XLSX legible; ese control real queda pendiente, sin atribuir a Excel los fixtures programáticos. No se publican propiedades privadas del editor ni se modifican documentos originales del usuario (`v07-word-control.json`).

Los ejemplos `Revision-07-PDF` y `Revision-07-Word-PDF` son íntegramente sintéticos. Se guardaron y reabrieron verificando integridad; exportan PDF/JSON/CSV. El primero muestra dos pasajes, 90,91% Jaccard bruto, cobertura A24/24 y B24/28 y referencia parcial; el segundo un pasaje de nueve palabras, 7/27 grupos comunes, cobertura A9/18 y B9/24. Las bases y referencia se conservan por separado. Se rasterizaron 15 y 8 páginas respectivamente; el agente principal inspeccionó PDF02/15 y Word-PDF2/8, incluidas notas manuales y pares de la matriz. La inspección es por muestra, sin afirmar que se examinaron las 23 páginas.

Se utilizaron copias QA aisladas, solo corpus sintéticos y capturas nativas de sus ventanas por PID. La copia final conserva UUID y las 40 secciones Mach-O respaldadas por archivo idénticas a distribución; identificador y firma distintos (`v07-qa-code-equivalence.json`). La sesión bloqueada impidió un primer intento; se reanudó tras el desbloqueo del usuario. Guardado/reapertura mediante paneles produce un proyecto idéntico al ejemplo verificado y exportación PDF válida. El cierre con cambios muestra Guardar/Descartar/Cancelar; se comprobó Cancelar manteniendo el proyecto. No se certifica todo el flujo de descarte ni accesibilidad completa (`v07-file-panels.json`).

Instalada 0.7.0/build 8 en Aplicaciones, con respaldo de 0.6. Firma estricta válida tanto instalada como tras reextraer el ZIP; ejecutables SHA-256 idénticos (`v07-package.json`). Firma ad hoc, sin Developer ID ni notarización; no se cambia Gatekeeper.

Cierre visual del 2026-12-06: el revisor independiente devolvió `disposition: ship`, sin hallazgos materiales. Inspeccionó las nueve capturas finales y cinco páginas de informes PDF (PDF02/03/15 y Word-PDF2/8). Una captura negra de ayuda se reemplazó por el popover legible; el auxiliar de captura dejaba de cerrar el popover al elevar su ventana madre. No hubo cambios en el código de la app. Informes completos en `.impeccable/review/v07/`; documentador confirmó continuidad de DESIGN.md. El dictamen cubre el alcance visual revisado, sin certificar todos los eventos, accesibilidad ni todos los PDF existentes.

Entrega cerrada el 2026-12-06: [PR #5](https://github.com/AD0441/ASTAROTH/pull/5) fusionado en main (`c4c9b61cd08c881c03f9db996be00fa8c8fea6f2`) y [versión preliminar 0.7](https://github.com/AD0441/ASTAROTH/releases/tag/v0.7.0) publicada apuntando a ese commit. Se descargaron después de publicar los seis archivos y coincidieron byte a byte con los locales; firma estricta del ZIP reextraído válida y ejecutable idéntico al instalado (`evidence/v07-published-assets.json`). Un error temporal HTTP 502 al publicar se resolvió reintentando la misma entrega, sin duplicarla.

Retención solicitada: solo distribuciones 0.7 y 0.6 en GitHub, tags y dist; instalación 0.7 con respaldo 0.6 en Aplicaciones. Se eliminaron la entrega/tag 0.5, su ZIP/respaldo y artefactos locales más antiguos y duplicados. No se borra historial, documentación ni fixtures (`evidence/v07-retention.json`). La rama de función se conserva: la revisión automática rechazó incluir su borrado en la limpieza por exceder la retención autorizada; se retiró esa acción y se completó solo la limpieza de versiones.
