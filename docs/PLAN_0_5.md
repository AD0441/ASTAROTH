# ASTAROTH 0.5 · Excel y propuesta de resumen global

Estado al 2026-12-03: Excel/XLSX autorizado por el usuario. El usuario autorizó continuar con Excel y el dashboard propuesto. No se introducen pesos o umbrales de plagio. La implementación 0.5 está terminada y en validación; la instalación y publicación se registran en STATUS/VALIDATION. Este documento conserva el alcance acordado.

## Excel: alcance aceptado

Adquirir XLSX en solo lectura y conservar bytes/hash; inspeccionar hojas y celdas, valores, texto, fórmulas guardadas, estructura, estilos, rangos, hojas ocultas, metadatos e imágenes incorporadas. Hallazgos trazables a libro, hoja y celda/rango, con anotaciones y exportación PDF/JSON. Incorporar controles sintéticos y validar guardado/reapertura sin alterar el comportamiento DOCX de esquemas anteriores.

Separar fórmula guardada y resultado almacenado: un resultado en caché puede estar desactualizado. La inspección no ejecuta fórmulas ni abre vínculos externos. Fórmulas exactas y similitud de texto/datos tienen métodos y denominadores propios. Comparar fórmulas desplazadas se propone como método adicional, con sintaxis soportada declarada y pruebas específicas; no se deduce equivalencia por semejanza textual.

Integración: el modelo actual ParsedDocument es DOCX y el dashboard actual muestra el par activo. Añadir una representación tipada de libro/hoja/celda y formato de fuente, manteniendo valores originales y compatibilidad de proyectos. El parser XLSX debe validar contenido OPC, relaciones y XML acotado con los límites existentes; no basta la extensión del nombre. Comparaciones entre formatos solo mostrarán dimensiones compatibles; no disponible nunca se sustituye por cero. El análisis visual raster puede reutilizar el índice sobre recursos verificados.

## Resumen global propuesto

Entrada principal con alcance del corpus y acceso al detalle. Mantener superficies semánticas, petróleo adaptativo y controles nativos de la familia. No se requiere una nueva identidad visual.

| Área | Contenido y acción |
|---|---|
| Corpus y cobertura | Documentos por formato, pares comparables, pares calculados/pendientes, análisis parciales y errores. Filtrar DOCX/XLSX. |
| Coincidencias observadas | Por par: identidad binaria, texto bruto/ajustado por referencia; en XLSX, valores y fórmulas con sus propios denominadores; candidatos visuales por separado. |
| Cola de revisión | Tabla ordenable por una métrica elegida y por estado manual. Razón visible: archivos idénticos, pasaje compartido, fórmula coincidente, imagen candidata. Abrir el par y la evidencia en un clic. |
| Referencia y elementos comunes | Mostrar qué coincidencias textuales explica la referencia y qué elementos aparecen en muchos archivos. Frecuencia no implica rareza, culpa ni descuento automático. |
| Avance manual | Última anotación por contexto vigente, marcadores y estados manuales. Mantener los históricos separados; contar registros no equivale a contar revisiones completadas. |
| Informe | Resumen ejecutivo, cobertura, detalles relevantes y enlace a fuentes; documento PDF con resultados y anotaciones diferenciados. |

## Indicador: propuesta de significado

Mostrar coincidencia por método y una prioridad/estado de revisión comprensible. Un indicador de atención debe declarar sus reglas; no se presenta como probabilidad o porcentaje de plagio. Inicialmente ordenar por la métrica elegida y marcar manualmente la prioridad evita introducir umbrales opacos o sin calibrar.

Identidad de bytes es una observación factual. Un porcentaje textual es una medida con un denominador explícito. La distancia visual no es un porcentaje. Estos resultados no se promedian en una cifra global de culpabilidad. Una conclusión sobre copia/plagio pertenece a la evaluación manual del revisor y debe quedar identificada como tal, con su nota, autor declarado y fuentes.

Estados siempre distinguibles: pendiente, calculado, parcial, no disponible/error y revisión manual. Un estado sin coincidencias detectadas no afirma ausencia de plagio. Metadatos o fechas aislados tampoco establecen dirección de copia.

## Detalles Excel que aportan valor

- Diferenciar mismo resultado de misma fórmula guardada.
- Comparar hojas/rangos con nombres cambiados sin perder las ubicaciones originales.
- Proponer fórmulas desplazadas solo tras definir y verificar una normalización acotada de referencias.
- Mostrar celdas ocultas, combinadas y errores almacenados como hechos con contexto, sin asignar fuerza probatoria automática.
- Contrastar el trabajo con la plantilla/referencia de Excel usando reglas específicas, sin reutilizar el descuento DOCX de forma implícita.

## Orden de entrega

1. Modelo y extracción XLSX acotada, fuentes, fixtures y persistencia compatible.
2. Comparación y vistas Excel con anotaciones e informe.
3. Resumen global acordado sobre resultados reales, con estados de cobertura y navegación a evidencia.
4. Validación completa de la versión, revisión independiente, instalación y GitHub según la autorización persistente del usuario.

Este plan no altera la distribución 0.4 ni da por aceptados pesos, umbrales o una nueva métrica global.
