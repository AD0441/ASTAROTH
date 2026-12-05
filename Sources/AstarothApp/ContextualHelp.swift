import SwiftUI
import AstarothAnalysis

enum HelpTopic: String, CaseIterable {
    case pdf, wordCoverage, ranges, global, spreadsheet, visual, report, matrix, notebook, overview, text, structure, metadata, identifiers, resources, editing, identity, reference, coverage, differences, evidence
    var title: String {
        switch self {
        case .pdf: "¿Qué puedo revisar en un PDF?"
        case .wordCoverage: "¿Cuánto texto comparte cada documento?"
        case .ranges: "¿Cómo comparo dos rangos Excel?"
        case .global: "¿Cómo leo el resumen global?"
        case .spreadsheet: "¿Qué compara Excel?"
        case .visual: "¿Cómo se busca parecido visual?"
        case .report: "¿Qué incluye el informe PDF?"
        case .matrix: "¿Cómo leo la matriz?"
        case .notebook: "¿Para qué sirve el cuaderno?"
        case .overview: "¿Qué me muestra este resumen?"
        case .text: "¿Qué significa la similitud textual?"
        case .structure: "¿Qué es la estructura de un documento?"
        case .metadata: "¿Qué son los metadatos?"
        case .identifiers: "¿Qué son los identificadores internos?"
        case .resources: "¿Qué compara Recursos?"
        case .editing: "¿Qué son los rastros de edición?"
        case .identity: "¿Qué significa que dos archivos sean idénticos?"
        case .reference: "¿Para qué sirve la referencia común?"
        case .coverage: "¿Qué significa la cobertura?"
        case .differences: "¿Qué significa una diferencia de texto?"
        case .evidence: "¿Cómo reviso una evidencia?"
        }
    }
    var explanation: String {
        switch self {
        case .pdf: "La app lee el texto seleccionable de cada página y señala los pasajes compartidos sobre una copia de la página original. Puedes recorrer las coincidencias con Anterior y Siguiente."
        case .wordCoverage: "Cuenta las palabras que forman parte de grupos de tres presentes en ambos documentos. Cada posición cuenta una vez, aunque los grupos se solapen. A y B tienen su propio total de palabras."
        case .ranges: "Elige una hoja y un rango en cada libro. Se comparan la primera celda de A con la primera de B, y así sucesivamente. Puedes desplazar un rango si los datos están en otra posición."
        case .global: "Reúne los documentos, pares calculados y pendientes, cobertura y anotaciones. Elige una métrica para ordenar los pares y abre sus fuentes. La atención manual viene de tus notas marcadas como requiere contraste."
        case .spreadsheet: "Compara valores guardados, fórmulas exactas y patrones de referencias locales. Conserva la hoja y celda de cada coincidencia. Un resultado guardado puede venir de un cálculo anterior."
        case .visual: "Busca imágenes que podrían ser versiones de otra, aunque cambie el tamaño, la compresión o una parte recortada. Presenta candidatos para que compares las miniaturas y abras sus fuentes."
        case .report: "Reúne el par revisado, sus pasajes completos, fuentes, resultados visuales, matriz y últimas anotaciones guardadas en un documento que puedes compartir."
        case .matrix: "Cada fila y columna es un documento. Una celda muestra las coincidencias entre dos archivos según el método elegido: texto DOCX/PDF, valores o fórmulas Excel. Pulsa la celda para revisar sus evidencias."
        case .notebook: "Guarda tus notas, estados y marcadores sobre un pasaje o hallazgo. Cada guardado añade un registro al historial, separado de los resultados que calcula la app."
        case .overview: "Reúne lo que la app pudo revisar en los dos documentos. Puedes elegir un análisis y abrir los fragmentos o datos que sustentan cada hallazgo."
        case .text: "Busca grupos de tres palabras seguidas presentes en ambos documentos y los reúne en pasajes consecutivos. El porcentaje compara los grupos compartidos con los grupos diferentes encontrados."
        case .structure: "Es la manera en que se organiza el archivo: párrafos, tablas y algunos estilos indicados en él. Dos textos distintos pueden tener la misma organización."
        case .metadata: "Son datos que el archivo guarda sobre sí mismo, como un nombre de autor, una fecha o el programa que lo creó. Se muestran tal como quedaron registrados."
        case .identifiers: "Son pequeñas marcas que Word y otros editores guardan dentro del archivo. A veces se conservan al reutilizar una plantilla o una copia del documento."
        case .resources: "Compara los datos de las imágenes y otros recursos incorporados que la app puede inspeccionar. Permite ver si un recurso está guardado exactamente igual en ambos archivos."
        case .editing: "Algunos archivos conservan inserciones, texto eliminado, comentarios o texto marcado como oculto. Aquí puedes revisar los rastros que todavía están guardados."
        case .identity: "La app calcula una huella a partir de todos los datos del archivo. Si las huellas coinciden, los archivos adquiridos contienen exactamente los mismos datos, aunque sus nombres sean distintos."
        case .reference: "Es una guía, plantilla o documento base que ambos trabajos podrían compartir. La app muestra cómo cambian las coincidencias al quitar elementos presentes en esa referencia: grupos de palabras en DOCX/PDF y valores o fórmulas en Excel."
        case .coverage: "Indica qué se pudo revisar y qué quedó sin comprobar. Disponible: se obtuvo el dato. Ausente: se buscó y no se encontró. No soportado: esta versión no lo revisa. No legible o error: no se pudo obtener con seguridad."
        case .differences: "Se encontró un párrafo que no tiene un equivalente textual exacto en el cuerpo del otro documento, después de aplicar las reglas de comparación."
        case .evidence: "Es un registro de algo observado en los archivos, con acceso a su fuente. En el cuaderno puedes añadir un estado, una nota y un marcador; son tu revisión y se guardan aparte del resultado calculado."
        }
    }
    var example: String {
        switch self {
        case .pdf: "Un mismo párrafo puede aparecer en Word y en la página 2 de un PDF. El resaltado señala su ubicación en el PDF."
        case .wordCoverage: "Si A tiene 100 palabras y B tiene 200, un tramo común de 30 palabras ocupa el 30 % de A y el 15 % de B. Es un ejemplo ilustrativo."
        case .ranges: "A1:C3 y A4:C6 tienen el mismo tamaño. A1 se compara con A4, B1 con B4 y C1 con C4. La app muestra por separado valores, fórmulas y patrones locales."
        case .global: "Puedes ordenar por fórmulas Excel y abrir el par que deseas revisar. Un porcentaje textual de DOCX no se mezcla con el parecido de imágenes."
        case .spreadsheet: "A1+B1 en C1 y A4+B4 en C4 comparten el mismo patrón de desplazamiento. A1*B1 utiliza otro operador. Las fórmulas se leen, no se ejecutan."
        case .visual: "Una fotografía guardada de nuevo como JPEG puede conservar un aspecto parecido aunque sus datos ya sean distintos."
        case .report: "Puedes entregar los fragmentos A/B con su ubicación y tu comentario de revisión, sin depender de capturas de pantalla."
        case .matrix: "Un guion indica un par pendiente; N/D significa que no había grupos suficientes para calcular el porcentaje. Un error de lectura no se convierte en cero."
        case .notebook: "Puedes marcar un pasaje como explicado por la referencia y anotar qué parte de la guía lo explica."
        case .overview: "Empieza por Texto; después comprueba si la referencia explica parte de las coincidencias."
        case .text: "«revisión de documentos» puede coincidir aunque el resto del párrafo sea diferente."
        case .structure: "Dos trabajos pueden conservar la misma tabla vacía entregada por el docente."
        case .metadata: "Un nombre de autor puede haberse heredado del equipo o de la plantilla."
        case .identifiers: "Dos archivos creados desde una misma plantilla pueden conservar algunas marcas iguales."
        case .resources: "El mismo logotipo institucional puede aparecer legítimamente en muchos trabajos."
        case .editing: "Una frase tachada mediante control de cambios puede seguir guardada en el archivo."
        case .identity: "Cambiar solo el nombre del archivo no cambia su huella. Editar su contenido sí puede cambiarla."
        case .reference: "Si todos recibieron la misma introducción, la referencia ayuda a separar esa parte del resto del texto."
        case .coverage: "Que no se haya encontrado un autor no significa que alguien lo haya borrado."
        case .differences: "Cambiar una palabra o escribir una conclusión distinta puede producir un párrafo diferente."
        case .evidence: "Pulsa «Origen» para abrir la parte del archivo o el fragmento que se ha señalado."
        }
    }
    var limitation: String {
        switch self {
        case .pdf: "Sin OCR, sin reconstruir columnas ni corregir guiones. Una página sin texto extraíble reduce la cobertura. El resaltado no prueba plagio; enlaces y acciones no se ejecutan."
        case .wordCoverage: "La base incluye todo el cuerpo actual; párrafos de menos de tres palabras no generan grupos. Al excluir referencia se retiran sus posiciones de palabras tanto de la coincidencia como de la base. No mide plagio, no usa pasajes recortados ni equivale al Jaccard."
        case .ranges: "Hasta 20 filas y 20 columnas. La alineación la eliges tú; no prueba que las hojas correspondan. No ejecuta fórmulas, no ajusta por referencia y distingue vacíos de valores no legibles."
        case .global: "Las métricas no son una probabilidad de plagio. Pendiente, parcial, error y N/D son estados distintos. Una anotación revisada no da por terminado todo el par."
        case .spreadsheet: "La firma local soporta una sintaxis acotada; excluye cadenas, nombres definidos, referencias a otras hojas, tablas y fórmulas compartidas o matriciales. No prueba equivalencia matemática ni autoría."
        case .visual: "La distancia cuenta diferencias entre dos firmas de 63 bits. Un número menor indica parecido dentro de este método; no es un porcentaje ni prueba copia. Los recortes se buscan solo en regiones fijas, marcadas en la miniatura."
        case .report: "Hasta 200 páginas y 16 MiB de texto. Si se supera el límite, no se guarda un PDF incompleto: exporta JSON. El historial completo del cuaderno queda en el proyecto y JSON."
        case .matrix: "La intensidad no mide culpabilidad. Un elemento frecuente puede venir de una plantilla o de otra fuente compartida; no se descuenta automáticamente."
        case .notebook: "El estado es tu interpretación. El nombre del revisor es declarado y el historial local no verifica una identidad ni una cadena de custodia legal."
        case .overview: "No hay una nota global de culpabilidad. Los hallazgos deben revisarse por separado."
        case .text: "No detecta por sí solo paráfrasis ni demuestra quién escribió el texto. Cero y «No disponible» son resultados diferentes."
        case .structure: "Una estructura común no demuestra copia. La app no reproduce el diseño completo de Word."
        case .metadata: "Un dato declarado no verifica la identidad de una persona ni cuenta toda la historia del documento."
        case .identifiers: "Compartir una marca no demuestra quién copió a quién ni que haya existido una infracción."
        case .resources: "Las miniaturas muestran imágenes raster compatibles. El modo «Mismos bytes» compara datos exactos; «Parecido visual» requiere una búsqueda adicional y revisión humana."
        case .editing: "No recupera todas las versiones anteriores ni todos los cambios que ocurrieron."
        case .identity: "La igualdad del archivo no identifica a su autor ni explica por qué dos personas lo tienen."
        case .reference: "El ajuste usa una referencia del mismo formato y el método elegido. No descuenta automáticamente estilos, imágenes ni marcas internas."
        case .coverage: "Una ausencia o un error de lectura no prueban manipulación. Un análisis parcial tiene límites."
        case .differences: "No indica qué versión fue primero ni demuestra que ese párrafo sea original o añadido."
        case .evidence: "Un hallazgo ayuda a investigar; no sustituye la revisión humana ni establece una infracción académica."
        }
    }
    static func dimension(_ dimension: ReviewDimension) -> Self {
        switch dimension {
        case .spreadsheet: .spreadsheet
        case .overview: .overview
        case .text: .text
        case .structure: .structure
        case .metadata: .metadata
        case .identifiers: .identifiers
        case .resources: .resources
        case .editing: .editing
        }
    }
    static func finding(_ dimension: String) -> Self {
        switch dimension {
        case "Valores Excel", "Fórmulas Excel", "Referencias Excel": .spreadsheet
        case "Texto": .text
        case "Diferencias textuales": .differences
        case "Estructura": .structure
        case "Metadatos": .metadata
        case "Identificadores": .identifiers
        case "Recursos": .resources
        case "Rastros de edición": .editing
        case "Identidad binaria": .identity
        default: .evidence
        }
    }
}
struct HelpButton: View {
    let topic: HelpTopic
    @State private var presented = false
    var body: some View {
        Button { presented.toggle() } label: { Label(topic.title, systemImage: "questionmark.circle").labelStyle(.iconOnly) }
            .buttonStyle(.borderless)
            .help(topic.title)
            .accessibilityLabel(topic.title)
            .popover(isPresented: $presented, arrowEdge: .top) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(alignment: .top) {
                        Text(topic.title).font(.headline)
                        Spacer()
                        Button { presented = false } label: { Image(systemName: "xmark") }.buttonStyle(.plain).accessibilityLabel("Cerrar ayuda").keyboardShortcut(.cancelAction)
                    }
                    Text(topic.explanation)
                    Text("Por ejemplo").font(.subheadline).fontWeight(.medium)
                    Text(topic.example).foregroundStyle(.primary)
                    Divider()
                    Text(topic.limitation).font(.callout)
                }.padding(20).frame(width: 350).fixedSize(horizontal: false, vertical: true).textSelection(.enabled)
            }
    }
}
