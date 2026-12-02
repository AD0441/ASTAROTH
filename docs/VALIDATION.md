# Validación · 0.1.0 build 1 · 2026-12-02

## Entorno
Apple M1, MacBookPro17,1, 8 GiB; macOS 27.3 (26C5047e), Swift 6.4.2, Xcode 27.2 (27B52). Deployment target macOS 14; ejecución en macOS 14 no comprobada.

## Xcode
Xcode completo ya estaba instalado en /Applications/Xcode.app. `xcodebuild -version`, `-checkFirstLaunchStatus` y ubicación de xctrace funcionaron usando DEVELOPER_DIR. Selector global continúa en CommandLineTools porque el cambio requiere contraseña de administrador; los scripts seleccionan Xcode localmente, sin descarga duplicada.

## Compilación y pruebas
Debug y Release: 31 pruebas / 5 suites sin fallos. Release build de Astaroth correcto; logs en evidence/. El manifiesto de ZIPFoundation 0.9.20 emite advertencia por watchOS v4 de la dependencia, ajena al target macOS. No se ocultó ni modificó el checkout.

## Medición sintética
Tres ejecuciones secuenciales Release: adquirir/extraer dos DOCX de 50000 tokens y una referencia, comparar y obtener resultado. Cada sujeto tiene 5000 párrafos; tamaños comprimidos [108212, 108240, 1163]; unión de 3-gramas 40003.

Tiempos: 3.046, 2.677, 1.846 s. Mediana **2.677 s**. Pico residente del proceso **54.0 MiB**. Las tres huellas deterministas coinciden. Datos: evidence/benchmark-m1.json.

Una medición acotada en este M1; no mide batería, CPU en reposo, GPU, arranque ni un máximo universal. No se probaron M2/M3 ni corpus reales de estudiantes. Reproducir con `swift run -c release AstarothBench Tests/AstarothTests/Fixtures`.

## Bundle y paquete
Firma ad hoc con app-sandbox y user-selected.read-write; sin permisos de red. ZIP extraído fuera del Escritorio pasó `codesign --verify --deep --strict`. Incluye ICNS y exactamente los bundles de recursos de App y ZIPFoundation, sin tests/fixtures. NSWorkspace resolvió el icono (system-app-icon.png); no se observó una instalación en Finder o Dock.

File Provider añadió FinderInfo a los sub-bundles al moverlos al Escritorio sincronizado y la verificación posterior falló. Se corrigió el empaquetador: copia firmada temporal en /private/tmp, ZIP durable sin recursos extendidos en dist y enlace local al bundle temporal. La verificación final se hace sobre el ZIP reextraído. No instalación automática, notarización, Developer ID o aceptación de Mac App Store.

## Interfaz
Capturas reales en .impeccable/review/: proyecto y comparación claros, comparación/inspector/evidencias oscuros y ventana mínima. Se inspeccionó cada captura conservada para comprobar su contenido; se descartaron capturas mal nombradas tomadas antes de actualizar la UI. La carga por Finder del proyecto sintético y Comparar desde menú mostraron 1/3 bruto y 0/2 ajustado. Las capturas de evidencia preceden al ajuste de «Coincidencia factual» a «Observación factual» para incluir diferencias.

CUA y Node REPL no arrancan por un enlace simbólico en la raíz del workspace. Se usaron AppleScript/AX y capturas exclusivamente de ventanas ASTAROTH identificadas por PID/CGWindowID. La captura de escritorio completo fue rechazada por revisión automática por contenido privado ajeno y no se ejecutó; se reemplazó por capturas de la ventana de la app.

Importación/exportación completas desde paneles, diálogo de cierre/salida, arrastre, VoiceOver y navegación integral por teclado: pendientes de aceptación UI fiable. La protección de cierre se añadió tras revisión independiente de código; no se certifica por compilar.
