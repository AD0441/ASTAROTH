# Estado · 0.2.1 build 3 · 2026-12-02

Entrega local preliminar. Fase 0 documentada y MVP DOCX compilable. **No certifica todos los requisitos P0 ni una distribución de producción.**

| ID | Estado | Evidencia y alcance |
|---|---|---|
| MVP-01 | Verificado en integración | Dos sujetos y referencia, adquisición estable, hash, original intacto y mutación sintética rechazada. Selección UI completa por panel pendiente. |
| MVP-02 | Verificado con corpus sintético | 27 fixtures, incluidos traversal, absoluto, duplicado, enlace, cifrado, CRC, truncado, XML malformado/DTD UTF-8/UTF-16, profundidad y expansión. Sin fuzzing exhaustivo. |
| MVP-03 | Implementado parcialmente frente al estándar | Texto actual/inserciones/eliminaciones/oculto explícito; propiedades/IDs/recursos/bloques soportados con fuentes. Estilos/numeración solo atributos declarados; notas y visibilidad heredada no soportadas. App/custom properties leídas por relaciones, sin corpus amplio de editores. |
| MVP-04 | Implementado; UI parcialmente validada | Inspector capturado con valores disponibles y ausentes; estados restantes verificados en modelos. No auditoría integral de accesibilidad. |
| MVP-05 | Verificado en pruebas | SHA-256, Jaccard n=3, propiedades/IDs/media exactos, estructura y diferencias de párrafo. Sin síntesis global o LCS. |
| MVP-06 | Verificado | Bruto 1/3 frente a ajustado 0/2, exclusiones y fuentes preservadas. No exclusión de estilos, recursos o identificadores. |
| MVP-07 | Implementado; revisión UI parcial | Hallazgos con hashes, ubicaciones, valores, método, denominador/cobertura y límites. Rango tardío y Unicode probados; recorrido completo de clic a fuente pendiente de control UI fiable. |
| MVP-08 | Motor verificado; cierre UI pendiente de aceptación | Escritura atómica, reapertura con validación de bytes/modelo/resultados y cancelación probadas. Protección de cierre/salida implementada con puente estrecho AppKit; diálogo automatizado no quedó confirmado. |
| MVP-09 | Verificado en integración | JSON/CSV coherentes; prefijos clásicos de fórmula y comillas probados. Exportación desde NSSavePanel no comprobada de punta a punta. |
| MVP-10 | Verificado bajo este entorno | Pruebas de resultados sin IDs/fechas de adquisición y 3 ejecuciones Release con huella determinista idéntica. No garantía universal entre versiones de Unicode/OS. |
| MVP-11 | Parcialmente verificado | ZIP extraído con firma estricta, icono ICNS y recursos; arranque, carga de proyecto por Finder, comparación desde menú, vistas claro/oscuro y tamaño mínimo capturadas. Instalación y firma verificadas en 0.2.0; recorrido completo de paneles pendiente. |
| MVP-12 | Verificado dentro del alcance registrado | 37 pruebas en 6 suites Debug y Release; logs, benchmark, paquete, límites y decisiones conservados. Modelo de presentación cubierto por seis pruebas adicionales. |

## Mejoras visuales 0.2.0
Dashboard con métricas reales y cobertura; siete pestañas por dimensión; fragmentos A/B y origen; ayudas «?» con explicaciones sencillas, ejemplos y límites. El modelo de presentación no modifica el motor ni vuelve a analizar los documentos al navegar.

Tras desbloquear la sesión se inspeccionaron ocho capturas válidas de 0.2.1: dashboard claro en dos tamaños, ayuda, diferencias textuales, metadatos, recursos, edición y origen. Revisión independiente: ship, sin hallazgos materiales dentro de ese alcance. Estructura e Identificadores: revisión estática. No aceptación integral de VoiceOver, teclado, paneles de exportación o cierre. Se descartaron todas las capturas negras o mal nombradas.

## Entrega
`dist/Astaroth-0.2.1.zip` es el paquete durable. La app fue copiada a `/Applications/Astaroth.app`, con firma estricta verificada y carga del ejemplo confirmada por el título de su ventana. Firma ad hoc, sin notarización. Repositorio público [AD0441/ASTAROTH](https://github.com/AD0441/ASTAROTH), creado por autorización expresa. [Versión preliminar recomendada 0.2.1](https://github.com/AD0441/ASTAROTH/releases/tag/v0.2.1). CI Swift 6.2.4 en macOS Intel: Debug, Release, construcción del archivo, firma tras reextracción y subida del artefacto correctos. El paquete publicado para Apple Silicon se construyó y verificó en M1.

## Compatibilidad 0.2.1
La CI inicial con Swift 6.2.4 detectó una expresión CSV demasiado compleja para el compilador. Se dividió en valores tipados, conservando el formato. La versión 0.2.0 compilada localmente con Swift 6.4.2 queda como antecedente; 0.2.1 incorpora esta corrección.

La corrección adicional de setters explícitos evita un fallo interno de Swift 6.2.4 al generar la conexión de nombre del proyecto. La [CI final](https://github.com/AD0441/ASTAROTH/actions/runs/46961378658) pasa sobre el código 3cfe76e.
