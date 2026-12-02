# Siguientes etapas · después de 0.2.1

0.2.1 entrega el MVP DOCX con dashboard, siete pestañas y ayudas sencillas. La siguiente secuencia es una propuesta de priorización; no autoriza por sí sola su implementación.

1. **Cerrar la aceptación del MVP.** Comprobar importación, guardado, reapertura, exportación y protección de cierre mediante paneles reales; recorrido por teclado y VoiceOver; corpus sintético de distintos generadores de DOCX. Salida: pruebas reproducibles y problemas pendientes identificados. Mantener original intacto y trazabilidad.
2. **Lotes y matriz de coincidencias DOCX.** Incorporar varios trabajos y una referencia común, comparar pares y explorar una matriz navegable con resultados brutos/ajustados. Cada celda abre los hallazgos de ese par. Añadir frecuencia de elementos dentro del corpus para contextualizar plantillas y material común. Procesamiento acotado, cancelación y progreso; sin ranking de culpabilidad.
3. **XLSX.** Revisar celdas, hojas, fórmulas originales y su estructura relativa, estilos, nombres y propiedades. Distinguir valores guardados de fórmulas; no ejecutarlas. Incluir ejemplos y ayudas específicas de planillas.
4. **PDF y OCR local.** Extraer texto y recursos con localización por página; estudiar objetos/revisiones soportados. OCR Vision opcional para documentos escaneados, conservando qué procede del OCR y su incertidumbre. No tratar un fallo de extracción como ausencia de contenido.
5. **Genealogía experimental e informes.** Representar relaciones sustentadas entre archivos como hipótesis revisables. No deducir dirección de copia solo por IDs o fechas. Generar informes PDF con método, cobertura, fuentes y límites.
6. **Distribución y madurez.** Firma Developer ID/notarización si se dispone de credenciales, accesibilidad completa, inglés, auditoría y medición en más versiones de macOS y equipos. Puede avanzar en paralelo a las funciones anteriores.

## Próxima iteración recomendada
Cerrar primero la aceptación de uso completo de 0.2.1 y después abordar lotes/matriz DOCX. Es la ampliación más directa para revisar un curso y aprovecha el motor por pares existente. Requiere diseñar el modelo de corpus y su migración, no solo añadir una cuadrícula visual.

La hoja de ruta inicial situaba XLSX/PDF antes del corpus. Esta propuesta adelanta la matriz por el interés expresado en análisis visual y revisión de varios documentos. La secuencia final depende de la prioridad que confirme el usuario.
