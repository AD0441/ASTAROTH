# Changelog
## 0.2.1 · 2026-12-02 · Compatibilidad
- Expresión CSV dividida y tipada para compilar con Swift 6.2.4 además de Swift 6.4.2, sin cambiar el formato ni el método.
- Cierres explícitos en el nombre del proyecto evitan un fallo interno de IRGen de Swift 6.2 al convertir métodos aislados.
- CI Swift 6.2.4 completa y revisión visual independiente aprobadas dentro del alcance registrado.
- Se conserva 0.2.0 como entrega preliminar histórica; la descarga recomendada pasa a 0.2.1.

## 0.2.0 · 2026-12-02 · Preliminar
- Dashboard con similitud bruta/ajustada, referencia y cobertura por dimensión.
- Pestañas Resumen, Texto, Estructura, Metadatos, Identificadores, Recursos y Edición.
- Fragmentos A/B con contexto y acceso a la fuente; tablas de propiedades, marcas y recursos exactos.
- Botones «?» con explicaciones sencillas, ejemplos y límites en análisis e inspector/evidencias.
- Cola nativa de apertura de archivos, instalador que conserva un respaldo y ejemplo público sintético.
- 37 pruebas en 6 suites Debug/Release; CI y presentación de la familia.
- Firma ad hoc. Revisión visual final limitada por sesión macOS bloqueada; no notarización.

## 0.1.0 · 2026-12-02 · Preliminar local
- Adquisición DOCX de solo lectura, hashes y límites de contenedor/XML.
- Inspección con procedencia de texto/revisiones/oculto explícito, propiedades, identificadores, bloques y recursos soportados.
- Comparación determinista por dimensiones, ajuste textual con referencia y evidencias localizables.
- Proyecto autocontenido atómico, validación al reabrir y exportación JSON/CSV.
- Interfaz SwiftUI nativa, marca reproducible, apariencia adaptativa y scripts Run/test/build.
- Protección de cierre/salida, contexto para tokens en párrafos largos, límites visibles y progreso indeterminado cuando no hay fracción conocida.
- Empaquetado ZIP fuera de metadatos del Escritorio sincronizado; firma ad hoc verificada al reextraer.
- 31 pruebas Debug/Release y benchmark sintético en M1 8 GB; alcance de UI parcial registrado.
- Propuesta de dashboard, pestañas y evolución visual documentada, todavía sin implementar.
