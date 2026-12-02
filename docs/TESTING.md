# Pruebas · 2026-12-02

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
