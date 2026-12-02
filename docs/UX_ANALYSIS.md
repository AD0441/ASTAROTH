# Análisis visual y estado de implementación · 2026-12-02

## Estado y fuente
Análisis solicitado durante la construcción del MVP. En 0.2.0 se implementaron dashboard, pestañas por dimensión, fragmentos A/B y ayudas contextuales. Las propuestas de matriz y genealogía siguen aplazadas. La revisión visual acotada de 0.2.1 y sus límites se registran en VALIDATION.md; dictamen independiente ship dentro del alcance revisado. Fuente contextual: conversación [Generar revisor documental](chatgpt-conversation://6b0f8785-4374-83ea-96cf-cfb6df901b53), leída el 2026-12-02. Es un antecedente de ideación; el encargo vigente y el código son la autoridad de alcance.

La conversación propone dashboard, comparador, matriz, genealogía, filtros y búsqueda. Su ejemplo 87,4/100 y las ponderaciones ilustrativas no constituyen un índice validado. No se adoptan como reglas. RSID se representa como identificador observado, sin equipararlo a sesiones completas o dirección de copia.

## Decisión recomendada
Dos niveles: navegación estable por tarea y pestañas por dimensión dentro de Comparación. Cada elemento visual debe responder una pregunta, declarar cobertura y abrir la evidencia que lo sustenta. Usar datos ya producidos por el motor; no crear nuevas métricas para rellenar un panel.

```mermaid
flowchart LR
    P[Proyecto / Resumen] --> D[Documentos e inspector]
    P --> C[Comparación]
    C --> T[Texto · Estructura · Metadatos · IDs · Recursos · Edición]
    T --> E[Evidencia seleccionada]
    E --> O[Fragmento o parte original]
    E --> X[Exportación JSON / CSV]
```

## Resumen del proyecto
Una superficie operativa después de comparar, conservando el estado de preparación antes de comparar:
- Documentos A/B y referencia activa, estado de adquisición y última ejecución.
- Barras horizontales para Jaccard bruto y ajustado, escala fija 0–100 %, denominador visible para cada barra y número de 3-gramas excluidos. Unión vacía: «No disponible», sin barra de cero.
- Tabla por dimensión: qué se inspeccionó, estado disponible/ausente/no soportado/no legible/error, número de hallazgos registrados y acción Revisar.
- Problemas de lectura y configuración del método visibles; acceso a exportar.
- Sin indicador global de culpabilidad, semáforo de plagio o ranking de estudiantes. Un recuento de hallazgos no mide fuerza probatoria ni independencia de señales.

## Pestañas en Comparación
| Pestaña | Visualización útil | Soporte y límites |
|---|---|---|
| Resumen | A/B/referencia, bruto frente a ajustado, cobertura | Datos ya disponibles. Nueva composición propuesta. |
| Texto | Dos columnas sincronizadas por hallazgo, fragmentos señalados, rango de tokens y exclusión por referencia | Hay ubicaciones, coincidencias y diferencias de párrafo. Alineación completa/LCS no existe; no simularla. |
| Estructura | Listas de bloques en paralelo y primera divergencia, estilos explícitos | Hay bloques y primera divergencia. Sin equivalencia de estilos heredados ni fidelidad visual Word. |
| Metadatos | Tabla Campo / A / B / estado / parte fuente | Valores originales disponibles. Fechas sin normalización validada no se colocan en una cronología ordenada aparente. |
| Identificadores | Tabla de valores compartidos con clase, ocurrencias inspeccionadas y origen | RSID/paraId/textId disponibles. No atribuir rareza sin corpus ni reconstruir sesiones. |
| Recursos | Listas por hash exacto y ubicación; igualdad binaria separada de apariencia | Hashes disponibles. Miniaturas y comparación perceptual requieren extracción/decodificación segura adicional. |
| Edición | Texto actual, inserciones, eliminaciones, oculto explícito y autores declarados separados | Extracción disponible; no recuperación de versiones completas ni historia cronológica. |

«Evidencias» conserva el inventario transversal, filtros y búsqueda. No se duplican resultados: la pestaña cambia el filtro y la forma de revisar el mismo modelo Comparison/Finding. Compartir selección por ID estable entre resumen, pestañas, evidencia y origen.

## Visualizaciones para fases posteriores
| Elemento | Requisito antes de mostrarlo operativo |
|---|---|
| Mapa de calor de párrafos | Métrica por segmento definida, denominadores, muestreo y alineación verificables; la métrica de documento actual no se puede repartir entre páginas. |
| Matriz del corpus | Más de dos sujetos, comparación acotada de pares, persistencia, exclusión y cobertura por celda. Una celda abre la comparación exacta. |
| Grafo de relaciones | Motor experimental, evidencia por arista, manejo explícito de ambigüedad y sin dirección basada solo en fechas. |
| Cronología | Fechas normalizadas con ambigüedad y procedencia conservadas; distinguir declaraciones internas, atributos de archivo y adquisición. |
| Fórmulas / PDF | Analizadores y pruebas de sus respectivas fases. No mostrar pestañas funcionales vacías por anticipado. |

## Aplicación al código
Existente: WorkspaceSection/NavigationSplitView; DocumentInspector con Propiedades/Texto/Estructura/Cobertura; ComparisonView con métricas bruta/ajustada; EvidenceView con búsqueda/filtro; SourceView con parte y rango. Propuesto: ProjectSummaryView, ComparisonTab y vistas por dimensión sobre esos mismos modelos. Swift Charts solo para métricas cuantitativas definidas; tablas para correspondencias categóricas. Ningún nuevo módulo de motor ni dependencia de gráficos externos.

Primer lote propuesto: resumen accionable + selector de dimensiones que reutiliza los hallazgos actuales. Segundo lote: comparación de fragmentos en dos columnas con selección enlazada y exclusiones. Matriz/genealogía permanecen en roadmap. Esta secuencia es una propuesta para revisión, no una ampliación ejecutada automáticamente.

## Aceptación visual
1. Desde el resumen se puede abrir cualquier dimensión y llegar al origen en dos acciones.
2. UI, JSON y CSV muestran la misma configuración, referencia y denominadores.
3. Distinguir cero, no disponible, ausente y no soportado sin depender de color.
4. Todo color tiene etiqueta/texto, contraste semántico y alternativa tabular; navegación por teclado y VoiceOver.
5. Pestañas conservan la selección de A/B y del hallazgo; sin volver a analizar al cambiar de pestaña.
6. Listas perezosas y datos de presentación acotados; sin animación en reposo ni matrices completas sin presupuesto.
7. Capturas reales con fixtures sintéticos en claro/oscuro y tamaño mínimo, sin composiciones promocionales como prueba.

Referencias oficiales: [Apple · Sidebars](https://developer.apple.com/design/human-interface-guidelines/sidebars), [Apple · Charts](https://developer.apple.com/design/human-interface-guidelines/charts). Estas guías orientan presentación y accesibilidad; no validan el método forense.
