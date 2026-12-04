# Contrato 0.6 · revisión y comparación localizada

Ampliación autorizada por «Ok, avanza» tras propuesta 0.6: dashboard compacto, comparación A/B, cobertura textual por documento y rangos Excel. Mundo nativo existente, sin red ni dependencias nuevas, originales intactos. PDF/OCR, citas, diferencias semánticas y nuevas inferencias quedan en la hoja de ruta, no son parte de esta entrega.

## Método y compatibilidad

- `word-coverage-1`: para cada lado DOCX, unión de posiciones de palabras incluidas en grupos de tres compartidos dentro de párrafos del cuerpo actual. Denominador: todas las palabras normalizadas del cuerpo actual. Se informa cuántas pertenecen a párrafos de menos de tres palabras; si no hay ningún grupo comparable, N/D. Los grupos repetidos cuentan cada posición una vez, sin depender de los límites de pasajes/fichas.
- Con referencia DOCX: marcar todas sus apariciones por grupos de tres; excluir del numerador y denominador las posiciones de cada documento cubiertas por la referencia. Los solapamientos se resuelven por posición, no sumando grupos. Esta métrica de palabras es independiente del ajuste Jaccard de conjuntos. No es probabilidad de plagio. Campos y hashes explícitos; cancelación y límite de tiempo no publican resultados parciales.
- Rangos XLSX: dos hojas y rangos A1 explícitos del mismo tamaño, máximo 20 filas × 20 columnas / 400 posiciones. Alineación por posición relativa elegida por el revisor, sin inferir que hojas o posiciones corresponden. Distinguir ausencia, celda explícitamente vacía, valor no legible, fórmula exacta y patrón local soportado. Reutilizar el tipado de valores y las firmas A1 existentes; sin calcular fórmulas ni fechas.
- Conservar selecciones y resultados acotados del rango activo en el proyecto y JSON/PDF; comprobarlos contra originales al abrir. Campos nuevos opcionales en PairAnalysis; los proyectos 1/2/3 sin ellos siguen siendo verificables. No cambiar IDs de hallazgos históricos ni motores astaroth-1/text-1/passages-1/corpus-1.
- PDF/CSV incorporan métricas de palabras y el rango activo con denominadores propios. Límites de archivo, XML, modelos, proyecto, corpus y PDF vigentes.

## Interfaz

THESIS: encontrar y explicar la coincidencia desde su fuente. OWN-WORLD: macOS semántico, tipografía sistema, petróleo adaptativo y sello incumbente. STORY: corpus → par → fuentes A/B → revisión manual → informe. FIRST VIEWPORT: más pares visibles y comparación concreta antes de la procedencia técnica. FORM: tablas/listas/inspectores nativos; resumen y detalles técnicos plegables; A/B juntos al ancho suficiente y consecutivos compactos en estrecho.

Preferencias de método, ajuste y formato compartidas entre resumen y matriz, con referencia compatible explícita; N/D distinto de cero. Ayudas simples y texto completo accesible mediante inspector/lectura acotada. El rango es una cuadrícula propia de valores/fórmulas guardados, no render completo de Excel.

## Comprobaciones previstas

Regresiones de solapamiento, repetición, referencia, párrafos cortos/Unicode, lados de longitudes distintas, persistencia histórica/tamper, rangos desplazados y límites. Debug/Release, revisión de corrección independiente, mutación significativa, arnés Workspace y revisión nativa amplia/mínima/clara/oscura. Registrar solo resultados ejecutados antes de instalación/publicación autorizadas.
