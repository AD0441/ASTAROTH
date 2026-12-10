# Revisión independiente de corrección de ASTAROTH 0.8

**Dictamen estático aprobado** para el commit `71e5b11cd0fc000257ea302b281b2f4c075c645f` respecto de `8df702461d5542c1bc6cb16b2ffc584478449166`. No quedan hallazgos críticos o requeridos en los recorridos revisados.

| Recorrido | Comprobación en el código final |
|---|---|
| Pasajes y notas | En ambos anchos, el detalle adopta la identidad del pasaje seleccionado. Al cambiar de pasaje se reinicia la página del texto. La selección explícita y los botones de navegación comprueban el guardado del borrador antes del cambio. |
| Intercambio de documentos | El botón de intercambio y la selección de B desde el menú A quedan deshabilitados al existir un rango Excel o un informe visual del par activo. El menú B ya excluye A. |
| Cobertura y referencia | Los indicadores de palabras A y B usan su base propia. Ante una causa de indisponibilidad del motor, la cabecera muestra N/D y ofrece la causa. La cabecera compacta identifica el ajuste aplicado. |
| Proyecto compacto | Las filas comparten los detalles y accesos a pasajes y recursos con la tabla amplia. En ambas, «Revisar» abre la evidencia del par activo en el orden guardado. La acción para otro par mantiene la ruta de comparación existente. |
| Documentos y estructura | El inspector conserva acceso al nombre completo con una ayuda. La revisión incluyó filtros, selección, cabeceras y navegación de los seis destinos. El diff deja intactos motor, parsers, esquema de almacenamiento y escritura de informes. |

Se verificaron las referencias Git y se leyeron los cambios y las rutas alcanzables en el modelo de la aplicación. No se modificó código de producto ni se ejecutaron pruebas en esta revisión. El equipo informó 140 pruebas aprobadas en Debug y Release para `00d8cfa`. La comprobación de barra lateral, cabeceras, controles y pie durante el redimensionamiento requiere evidencia nativa de la compilación final. El cierre visual se documenta por separado.

## Composición final de Comparación

**Aprobada en revisión estática.** Se revisaron los cambios de `ComparisonHeader.swift`, `ComparisonTabs.swift`, `PassageBrowser.swift` y `PassageViews.swift` sobre `71e5b11`. En el momento de la revisión aún figuraban en la copia de trabajo. La huella SHA-256 de `git diff 71e5b11 -- Sources/AstarothApp` fue `656bcb6bd5d6caf93cab17623493e15fc76dfd13425a76ccd37e557ec2fc7bc6`.

El contenedor decide la ubicación del origen. En el modo Pasajes muestra el inspector lateral desde 960 puntos de ancho y 640 de alto si hay un pasaje seleccionado. Cuando falta espacio, el detalle ofrece el origen en un desplegable. La tabla y el inspector usan el mismo filtro y la misma selección efectiva. El detalle conserva la identidad del pasaje al navegar. Los enlaces A/B construyen la fuente con el documento y la ubicación del lado respectivo. «Anotar en cuaderno» lleva al editor asociado al pasaje. Se mantienen las comprobaciones de guardado al navegar y los límites de las acciones Anterior/Siguiente.

Queda cerrado el hallazgo sobre la segunda regla de anchura del inspector. Esta revisión adicional cubre el código. La disposición efectiva y la interacción se comprueban en el recorrido nativo del equipo.

## Dictamen del código de entrega

**Aprobado en revisión estática el commit `95b62b54638d584cdedb236173d56e80df214a26`.** El diff de código hasta su padre `571b080` reproduce exactamente la huella de la composición revisada. El último commit fija la altura de la tabla de pasajes en 80 puntos en el modo compacto y 128 en el amplio, y coloca la explicación de las coincidencias después de las columnas A/B. No añade rutas de selección, cambios de datos o lógica de cálculo. La huella SHA-256 de `git diff 71e5b11 95b62b5 -- Sources/AstarothApp` es `14758a9572197136e6a1c2848b5a59e3744b5140cc93d73562890bde5abb9122`. La evidencia de ejecución y la aceptación visual corresponden a sus comprobaciones independientes.
