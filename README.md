<p align="center"><img src="Resources/Brand/app-icon.png" width="128" alt="Icono de ASTAROTH"></p>

# ASTAROTH

**Document Forensics & Provenance Analysis**

Aplicación nativa macOS para inspeccionar DOCX, comparar texto y rastros internos y revisar evidencias desde sus fuentes. Procesamiento local, sin IA ni servicios externos.

**0.1.0 · build 1 · entrega local preliminar.** Fase 0 y MVP DOCX. No se presenta como detector de plagio calibrado, reconstrucción de versiones completas ni distribución notarizada.

## Uso
Crear proyecto → incorporar dos DOCX → añadir referencia opcional → inspeccionar → comparar → revisar evidencias → guardar/exportar. La referencia descuenta solo 3-gramas textuales; conserva resultado bruto y ajustado.

El paquete durable está en `dist/Astaroth-0.1.0.zip`. `dist/Astaroth.app` enlaza a una copia temporal verificada fuera del Escritorio sincronizado; si macOS limpia esa copia, vuelve a ejecutar el script o extrae el ZIP fuera de iCloud. El proyecto guardado contiene copias completas, texto y metadatos sensibles; elige dónde conservarlo. JSON exporta fuentes y hallazgos; CSV resume métricas y neutraliza prefijos clásicos de fórmulas.

## Construir y ejecutar
Requiere macOS 14+ y toolchain Swift 6.2+. Verificado en M1, macOS 27.3, Swift 6.4.2 y Xcode 27.2. La primera resolución de ZIPFoundation necesita internet durante desarrollo; el producto no descarga recursos.

```sh
./script/test.sh
./script/test.sh -c release
./script/build_and_run.sh --build-only
./script/build_and_run.sh
```

`--build-only` compila, firma ad hoc una copia temporal y crea el ZIP en dist sin instalar ni abrir. Así evita que File Provider añada FinderInfo a los bundles firmados del Escritorio. `RELEASE=1` genera el binario optimizado. Ejecución normal abre el bundle de desarrollo sin sustituir instalaciones. Soporta --verify, --debug, --logs y --telemetry. Acción Run de Codex incluida.

## Capacidades y límites
| Capacidad | Alcance |
|---|---|
| Adquisición | Solo lectura, SHA-256, verificación de estabilidad observable; copias autocontenidas. |
| DOCX | OPC por relaciones, texto actual/revisión/oculto explícito, propiedades, IDs, bloques y recursos exactos soportados. |
| Comparación | Identidad binaria, Jaccard 3-gramas, referencia textual, coincidencias exactas y diferencias localizables. |
| Revisión | Inspector por propiedades/texto/estructura/cobertura y evidencias con fuente; no render de Word. |
| Continuidad | Proyecto JSON versionado y atómico; reapertura verifica hash, extracción y resultados. |
| Seguridad | Límites, CRC, rutas/enlaces/cifrado/DTD rechazados; sin extracción de archivos al disco ni ejecución de contenido. |
| Aplazado | XLSX, PDF/OCR, corpus masivo, matriz, genealogía, índice multicriterio e informes PDF. |

Una coincidencia no establece copia, autoría, intención o infracción. Metadatos e identificadores pueden proceder de plantillas o generadores; las ausencias no prueban manipulación.

## Documentación
- [Estado y cobertura](docs/STATUS.md) · [Validación](docs/VALIDATION.md) · [Pruebas](docs/TESTING.md)
- [Método](docs/FORENSIC_METHODOLOGY.md) · [Requisitos](docs/REQUIREMENTS.md) · [Arquitectura](docs/ARCHITECTURE.md)
- [Propuesta de dashboard y pestañas](docs/UX_ANALYSIS.md) · [Roadmap](docs/ROADMAP.md)
- [Marca](docs/BRAND.md) · [Familia](docs/FAMILY.md) · [Límites](docs/LIMITATIONS.md)
- [Privacidad](docs/PRIVACY.md) · [Seguridad](SECURITY.md) · [Licencias de terceros](THIRD_PARTY_LICENSES.md)

**Simplicidad con impacto. Concéntrate en lo que vale la pena.**

**Creado por Sebastián Pastén F.** · [Apoyar en Ko-fi](https://ko-fi.com/C0C51WQ1T0)
