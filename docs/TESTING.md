# Pruebas

## Rediseño 0.8 · 2026-12-10

140 pruebas en 21 suites pasan localmente en Debug y Release para el código funcional `95b62b5`. Registros: [Debug](evidence/v08-debug-tests.txt), [Release](evidence/v08-release-tests.txt) y [CI final Swift 6.2.4](https://github.com/AD0441/ASTAROTH/actions/runs/48566653653), que también construye el paquete y verifica su firma tras reextraerlo; su conclusión está en el registro de evidencia. Las pruebas existentes no cambian: esta entrega modifica presentación y recorridos de revisión, sin alterar los métodos del motor.

Comprobaciones nativas adicionales con datos sintéticos: límites de navegación, título y exportación en ventana mínima; cambio de pasaje y página PDF; conservación de una nota al navegar; seis destinos y Excel con rango guardado. La copia QA comparte las 40 secciones Mach-O respaldadas por archivo con el binario de distribución. Véanse [equivalencia](evidence/v08-qa-code-equivalence.json), [límites de Matriz](evidence/v08-bounds-matrix.txt) y [transición de nota](evidence/v08-note-transition.txt). No equivalen a una suite XCTestUI completa ni a una certificación de accesibilidad. La fidelidad visual y sus pendientes se registran en [RELEASE_0_8](RELEASE_0_8.md).

## Antecedentes de 0.3 · 2026-12-02

**67 pruebas en 11 suites pasan en Debug y Release** con Swift 6.4.2. Ejecutar `./script/test.sh` y `./script/test.sh -c release`. Registros actuales: `docs/evidence/v03-debug-tests.txt` y `v03-release-tests.txt`.

La ampliación añade controles de transformaciones OOXML (copia conservada, referencia compartida, revisiones retenidas/aceptadas/rechazadas, limpieza de propiedades, formato, reempaquetado y raster propio), pasajes de más de 200 grupos y más de 12000 caracteres, posiciones repetidas, normalización U+2ADC, referencia en párrafos separados y límites de índice/modelos. Verifica igualdad matriz/par, frecuencia por documento, lectura de un proyecto real esquema 1, resultados alterados, historial con raíces/forks, notas invertidas y referencia cambiada, CSV con exclusiones desconocidas y decodificador raster inválido.

La prueba de historial incluye una cadena válida y ramas inválidas. Invertir su condición de predecesor provoca fallo; se restauró antes de las suites finales. Los fixtures programáticos no se presentan como archivos creados en Word.

Tres DOCX sintéticos recién creados con Microsoft Word 16.107 se adquirieron y compararon: 7 grupos comunes brutos, 0 ajustados. Se verificaron hashes después; permanecen locales para no publicar propiedades del editor. El informe limitado está en `docs/evidence/v03-word-controls.json`. No se probaron cambios retenidos en Word ni un conjunto amplio de editores reales.

No hay batería XCTestUI completa. Comprobaciones nativas de AX y capturas solo de ventanas ASTAROTH con datos sintéticos; alcance concreto y pendientes en VALIDATION.md. Las pruebas no calibran plagio, falsos positivos o autoría.

CI final sobre 104da62: [47034568081](https://github.com/AD0441/ASTAROTH/actions/runs/47034568081), Swift 6.2.4 / macOS Intel; mismas 67 pruebas / 11 suites en ambas configuraciones y paquete verificado. La corrección de contraste no altera el motor.

## Antecedentes de 0.2.1

### Registro histórico

Comandos: `./script/test.sh` y `./script/test.sh -c release`.
Resultado final: **37 pruebas en 6 suites, sin fallos**, en ambas configuraciones. Swift Testing 2403, Swift 6.4.2. Los casos parametrizados se informan dentro de esas pruebas; no confundir con 37 documentos o cobertura universal.

- Parsers: texto/propiedades, prefijos XML equivalentes, main part reubicado, revisiones/oculto/tablas/comentarios/encabezado/pie, recursos y estados opcionales.
- Seguridad: traversal/absoluto/enlaces/duplicados/cifrado, CRC/truncamiento, DTD UTF-8/UTF-16, profundidad, expansión, límites de XML/entradas y namespaces grandes.
- Adquisición: mutación de archivo durante lectura y conservación de bytes originales; cancelación determinista.
- Analysis: Jaccard calculado independientemente (1 compartido de unión 3), referencia (0/2), vacíos/cortos, NFC, identidad binaria separada de texto, IDs/media/rastros y diferencias localizables.
- Contexto: rango de tokens posterior al carácter 12 000 y conservación de puntuación/Unicode original.
- Storage: guardado/reapertura, bytes/resultados alterados, esquema futuro y cancelación sin reemplazar archivo previo.
- Reports: métricas/hallazgos equivalentes en JSON, CSV escapado y neutralización de prefijos clásicos.

Corpus: 27 DOCX sintéticos generados por script/make_fixtures.py. Fechas ZIP constantes, incluidos casos hostiles; no se extraen ni ejecutan. Los dos archivos grandes contienen 5000 párrafos / 50000 tokens por sujeto. No se incluyen fixtures en el bundle de producto.

Registros 0.2.1 tras simplificar la expresión CSV: evidence/v021-debug-tests.txt y evidence/v021-release-tests.txt. Igualdad del CSV sintético con el generado previamente confirmada mediante cmp.

Logs completos: evidence/debug-tests.txt y evidence/release-tests.txt. Hubo un primer fallo en la simulación de mutación: el fixture se extendía repetidamente y alcanzaba el timeout; se corrigió para una mutación única y la prueba final verifica changedSource. Un error de aislamiento del proxy ObjC se corrigió manteniéndolo no-Sendable y propiedad de su NSView principal, con precondición en el límite AppKit.

Las pruebas no calibran plagio, falsos positivos/negativos ni rendimiento sobre todo corpus. Modelo de presentación: seis pruebas específicas de agrupación, estados, filtros y ubicación de segmentos.

No XCTest UI automatizado completo; control visual CUA bloqueado por enlace simbólico del workspace. Comprobaciones UI acotadas con menús y capturas de ventana mediante herramientas nativas.

CI final: [46961378658](https://github.com/AD0441/ASTAROTH/actions/runs/46961378658), correcta en Swift 6.2.4/macOS Intel. Debug y Release: 37 pruebas / 6 suites. Revisión visual posterior al desbloqueo: ocho capturas válidas y dictamen independiente ship dentro del alcance registrado en VALIDATION.md.


## Pruebas 0.7

`./script/test.sh` y `./script/test.sh -c release`: 140 pruebas / 21 suites. Para reconstruir ejemplos sintéticos PDF/PDF y DOCX/PDF: `swift run AstarothBench --pdf-examples Tests/AstarothTests/Fixtures /private/tmp/astaroth-v07-examples`. El generador PDF es `script/make_pdf_fixtures.swift`. Las comprobaciones de paneles, visor nativo y controles Office tienen alcance limitado y resultados explícitos en [VALIDATION](VALIDATION.md); los fixtures programáticos no certifican compatibilidad con todos los editores.
