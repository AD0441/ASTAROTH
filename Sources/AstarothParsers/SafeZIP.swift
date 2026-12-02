import Foundation
import ZIPFoundation
import AstarothCore

struct SafeZIP {
    struct Record { let crc: UInt32; let size: Int }
    static func read(_ data: Data, limits: Limits, deadline: ContinuousClock.Instant) throws -> [String: Data] {
        guard data.count <= limits.archiveBytes else { throw AstarothError.limit("32 MiB de original") }
        let records = try preflight(data, limits: limits)
        let archive: Archive
        do { archive = try Archive(data: data, accessMode: .read) }
        catch { throw AstarothError.invalid("contenedor ZIP dañado o no admitido") }
        var parts: [String: Data] = [:]
        var names = Set<String>(), total = 0, count = 0
        for entry in archive {
            try Task.checkCancellation()
            guard ContinuousClock.now < deadline else { throw AstarothError.limit("tiempo de análisis") }
            count += 1
            let path = entry.path
            guard safePath(path), names.insert(path).inserted, count <= limits.entries else { throw AstarothError.invalid("ruta ZIP insegura o duplicada") }
            guard entry.type != .symlink else { throw AstarothError.invalid("enlace ZIP prohibido") }
            let record = records[count - 1]
            guard entry.uncompressedSize == record.size, record.size <= limits.entryBytes else { throw AstarothError.limit("tamaño de entrada ZIP") }
            if entry.type == .directory { continue }
            var output = Data()
            let crc = try archive.extract(entry, bufferSize: 32 * 1024) { chunk in
                try Task.checkCancellation()
                guard ContinuousClock.now < deadline else { throw AstarothError.limit("tiempo de análisis") }
                guard output.count + chunk.count <= limits.entryBytes, total + chunk.count <= limits.expandedBytes else { throw AstarothError.limit("bytes descomprimidos") }
                output.append(chunk); total += chunk.count
            }
            guard output.count == record.size, crc == record.crc, crc == entry.checksum else { throw AstarothError.invalid("CRC o tamaño ZIP incorrecto") }
            parts[path] = output
        }
        guard count == records.count else { throw AstarothError.invalid("entradas ZIP ilegibles, cifradas o incompletas") }
        return parts
    }
    static func safePath(_ path: String) -> Bool {
        guard path.isEmpty == false, path.utf8.count <= 1024, path.hasPrefix("/") == false,
              path.contains("\\") == false, path.contains(":") == false, path.contains("%") == false,
              path.unicodeScalars.allSatisfy({ $0.value >= 32 }) else { return false }
        let p = path.hasSuffix("/") ? String(path.dropLast()) : path
        let bits = p.split(separator: "/", omittingEmptySubsequences: false)
        return bits.count <= 64 && bits.allSatisfy { $0.isEmpty == false && $0 != "." && $0 != ".." }
    }
    // Validate all central records before the dependency's iterator can skip an unsupported entry.
    private static func preflight(_ data: Data, limits: Limits) throws -> [Record] {
        func u16(_ p: Int) -> Int { Int(data[p]) | Int(data[p + 1]) << 8 }
        func u32(_ p: Int) -> Int { u16(p) | u16(p + 2) << 16 }
        guard data.count >= 22 else { throw AstarothError.invalid("ZIP truncado") }
        let minOffset = max(0, data.count - 65_557)
        guard let end = stride(from: data.count - 22, through: minOffset, by: -1).first(where: { u32($0) == 0x06054b50 && $0 + 22 + u16($0 + 20) == data.count }) else { throw AstarothError.invalid("directorio ZIP ausente") }
        let count = u16(end + 10), offset = u32(end + 16), size = u32(end + 12)
        guard u16(end + 4) == 0, u16(end + 6) == 0, u16(end + 8) == count,
              count != 65535, offset != 0xffffffff, size != 0xffffffff else { throw AstarothError.invalid("ZIP64 o ZIP multivolumen no admitido") }
        guard count <= limits.entries else { throw AstarothError.limit("número de entradas ZIP") }
        guard offset + size == end, offset >= 0 else { throw AstarothError.invalid("directorio ZIP incoherente") }
        var p = offset, expanded = 0, result: [Record] = []
        for _ in 0..<count {
            try Task.checkCancellation()
            guard p + 46 <= end, u32(p) == 0x02014b50 else { throw AstarothError.invalid("cabecera ZIP dañada") }
            let flags = u16(p + 8), method = u16(p + 10), length = u16(p + 28), extra = u16(p + 30), comment = u16(p + 32)
            let compressed = u32(p + 20), unpacked = u32(p + 24), local = u32(p + 42)
            let mode = (u32(p + 38) >> 16) & 0xf000
            guard flags & 0x41 == 0, method == 0 || method == 8, u16(p + 34) == 0,
                  mode == 0 || mode == 0x8000 || mode == 0x4000 else { throw AstarothError.invalid("cifrado, enlace o método ZIP no admitido") }
            guard unpacked <= limits.entryBytes, expanded + unpacked <= limits.expandedBytes else { throw AstarothError.limit("expansión ZIP declarada") }
            expanded += unpacked
            guard p + 46 + length + extra + comment <= end, local + 30 <= offset,
                  u32(local) == 0x04034b50, u16(local + 6) == flags, u16(local + 8) == method else { throw AstarothError.invalid("cabecera local ZIP incoherente") }
            let localName = u16(local + 26), localExtra = u16(local + 28)
            guard localName == length, local + 30 + localName + localExtra + compressed <= offset,
                  data.subdata(in: (local + 30)..<(local + 30 + length)) == data.subdata(in: (p + 46)..<(p + 46 + length)) else { throw AstarothError.invalid("nombre o rango ZIP incoherente") }
            result.append(Record(crc: UInt32(u32(p + 16)), size: unpacked))
            p += 46 + length + extra + comment
        }
        guard p == end else { throw AstarothError.invalid("entradas ZIP incompletas") }
        return result
    }
}
