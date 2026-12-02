# Entrega pública 0.2.0 · 2026-12-02

- Repositorio público: https://github.com/AD0441/ASTAROTH
- Release preliminar: https://github.com/AD0441/ASTAROTH/releases/tag/v0.2.0
- Código: tag v0.2.0, commit eb2b4db69b4a82d3e56e4856162c8dbbfed38e74.
- Instalación independiente: /Applications/Astaroth.app, versión 0.2.0 build 2.
- ZIP: Astaroth-0.2.0.zip, 987282 bytes.
- SHA-256 ZIP: `6bd1da9edf515e73d655e734824e545cbf45a72222e703f17d40908d03a05f6f` (coincide con digest de GitHub).
- SHA-256 ejecutable instalado y reextraído: `6d8e0d1b0e12eeecc73351efd4dc29f2a8ce0df0814aa76261bdddd80af8cd22`.
- `codesign --verify --deep --strict` correcto sobre instalación y ZIP reextraído fuera del Escritorio sincronizado.
- Firma ad hoc; solo app-sandbox y user-selected.read-write. Sin Developer ID ni notarización.
- Escaneo de patrones comunes de credenciales en archivos e historial previo: cero coincidencias; no equivale a auditoría exhaustiva de seguridad.
- Todos los ejemplos son sintéticos, sin rutas absolutas de usuario en el proyecto público.

Pruebas locales: 37 en seis suites, Debug y Release. Revisión independiente de código y documentación conservada en v02-review.md. Aceptación visual nueva pendiente por sesión bloqueada; no se incluyen capturas inválidas.

CI remota: https://github.com/AD0441/ASTAROTH/actions/runs/46957866897 — fallo de comprobación de tipos de una expresión CSV en Swift 6.2.4. Corregido en la actualización 0.2.1; no fallaron las pruebas locales con Swift 6.4.2.
