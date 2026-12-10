# ASTAROTH 0.8 · rediseño de la revisión

Ampliación visual autorizada el 2026-12-10: toda la aplicación sigue la maqueta elegida por el usuario. Contrato y referencia aprobada en `.impeccable/briefs/redesign-v08.md` y `.impeccable/mocks/v08/approved.png`. Los valores ilustrativos de la maqueta no sustituyen resultados reales.

## Alcance

- Navegación de seis destinos, marca superior, autoría discreta y exportación visible.
- Proyecto: resumen, filtros, referencia y pares; lista compacta al reducir la ventana, con accesos a evidencias ya calculadas.
- Comparación: selección A/B, referencia visible, cobertura por palabras y similitud por grupos independientes; tabla de pasajes, lectura A/B e inspector de origen.
- Documentos: búsqueda por nombre/formato e inspector; Evidencias: filtros y detalle; Cuaderno: lista de notas y lectura con historial; Matriz: controles y cuadrícula desplazable.
- Apariencia semántica clara/oscura/sistema; controles y atajos nativos.

No se cambia el motor, parsers, esquema de proyecto, normalización, métodos, presupuestos ni formatos de informes. PDF continúa sin OCR; Word muestra texto extraído, nunca páginas inventadas. Excel conserva valores guardados, fórmulas y rangos sin ejecutar cálculos. No se añade índice ni veredicto de plagio.

## Protecciones

La lectura se reinicia al cambiar de pasaje; las anotaciones se confirman antes de navegar. Se impide invertir un par con rango Excel o informe visual guardados, tanto con el botón como desde el selector A, para no descartar esos resultados. Abrir el par activo desde Proyecto conserva orientación y evidencia, sin recalcular. N/D usa las causas declaradas por el motor; se identifica el ajuste bruto/por referencia.

## Validación

140 pruebas / 21 suites Debug y Release locales para el código funcional `95b62b5`. La [CI final Swift 6.2.4](https://github.com/AD0441/ASTAROTH/actions/runs/48566653653) verifica además construcción y firma estricta del ZIP reextraído; su conclusión queda en el registro de evidencia. La revisión estática independiente aprobó ese código tras corregir paginación estrecha, inversión con resultados, consumidores de N/D y la decisión de disposición adaptable.

El usuario aportó una captura con desplazamiento vertical de sidebar/cabecera en Matriz: se acotó el contenedor común a su área real. El arnés nativo verificó los límites de marca, navegación, título y exportación en la ventana mínima observada de 940 × 692 pt, correspondiente a contenido mínimo 940 × 640 más chrome. El usuario confirmó que veía el arreglo correctamente. Se capturaron los seis destinos, apariencia oscura, PDF/PDF, Word/PDF, Excel con rango guardado y proyecto vacío. La copia QA comparte UUID y las 40 secciones Mach-O respaldadas por archivo con el binario empaquetado; cambia su identificador y firma para aislar sus preferencias.

Se comprobó el cambio de pasaje con actualización de página PDF y la conservación de una nota sintética tras navegar, visible en Cuaderno. La nota se ejerció en `571b080`; el último cambio solo ajusta alturas y el orden de la explicación. Esto no constituye una suite automatizada completa de interfaz ni certificación de VoiceOver.

La primera revisión de acabado pidió reconstruir Comparación. Se alineó el inspector desde las métricas, se agruparon referencia y parcialidad, se diferenció el menú de lectura del análisis y se situaron origen/anotación y texto A/B antes de la explicación. Las 17 vistas se recapturaron en `95b62b5`, incluida una ayuda inicialmente inválida por seleccionar una ventana auxiliar invisible. [Capturas y procedencia](screenshots/v08-provenance.md).

La comparación automática mantiene 59,6 % y el gate hero abierto después de la reconstrucción. La aceptación de cabecera y pie no se interpreta como aceptación del espacio completo. Tras mostrar el resultado y explicar el estado pendiente, el usuario ordenó «inslala y termina» el 2026-12-10. Esa instrucción autoriza instalar y entregar la adaptación mostrada; no se presenta como coincidencia exacta de píxeles ni como un pase automático.

La revisión independiente completa final de las 17 capturas devuelve `disposition: fix` exclusivamente por esa recepción y el cierre del registro. Declara resuelta la reconstrucción material y no pide más código, capturas ni recursos. [Informe](../.impeccable/review/v08/finish-review.md). El pase posterior registra autorización de entrega y cierre administrativo parcial: el CLI rechazó avanzar con esa frase, por lo que se conserva abierto y `forced=null`. La instrucción del usuario de instalar y terminar prevalece sobre ese procedimiento de la skill; no se fabrica un recibo ni se vuelve a pedir confirmación. [Dictamen y límite](../.impeccable/review/v08/finish-verdict.md). DESIGN.md y su sidecar se actualizaron independientemente desde la implementación final.

La versión 0.8.0 build 9 está instalada en `/Applications/Astaroth.app`; firma estricta válida y ejecutable idéntico al ZIP reextraído, según [registro](evidence/v08-package.json). Se conserva respaldo 0.7. Firma ad hoc; sin notarización. No se certifica accesibilidad integral ni compatibilidad amplia con editores.

[Entrega publicada](https://github.com/AD0441/ASTAROTH/releases/tag/v0.8.0), PR #6 fusionado y apertura instalada observada. Los ocho archivos descargados de GitHub están verificados; permanecen únicamente las distribuciones 0.8 y 0.7. [Cierre y evidencia](VALIDATION.md).
