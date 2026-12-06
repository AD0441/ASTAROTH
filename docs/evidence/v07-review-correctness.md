# Revisión independiente 0.7

Fuente funcional final: ebeb11ef873821fa9c10b5ab7201224b04de92bf. Revisor review_v07_core, GPT-6.2 Astra, contexto separado. Revisión estática en incrementos; no se atribuyen al revisor las ejecuciones del agente principal.

Se corrigieron N/D ante PDF sin texto, diferencias falsas por paginación, referencias parciales, intervalos UTF-16 de gramas/referencias, proporciones del resumen, apertura de página independiente del presupuesto de comparación, cobertura e identidad de referencia en CSV y verificación de PDFSelection.string. El último ajuste propaga al CSV la cobertura parcial de sujetos también en el ajuste con referencia completa. Regresiones para ambos sentidos de cobertura parcial.

El revisor aprobó también el cambio final de recepción de lotes PDF/XLSX y la etiqueta «Fichas de texto» para PDF. Respuesta final: «Aprobado». El último hallazgo queda cerrado por revisión estática. Debug/Release, arnés nativo y aceptación visual se registran por separado.
