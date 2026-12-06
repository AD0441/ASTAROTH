import Foundation
import Darwin
import AstarothCore

public enum StableAcquisition {
    // didRead is a synchronous observation seam for acquisition mutation tests; no state escapes.
    public static func read(_ url: URL, limits: Limits = Limits(), didRead: (Int) throws -> Void = { _ in }) throws -> (Data, Date) {
        let descriptor = open(url.path, O_RDONLY | O_NOFOLLOW | O_NONBLOCK)
        guard descriptor >= 0 else { throw AstarothError.invalid("archivo inaccesible o enlace simbólico") }
        let handle = FileHandle(fileDescriptor: descriptor, closeOnDealloc: false)
        defer { try? handle.close() }
        var before = stat(), after = stat(), pathAfter = stat()
        guard fstat(descriptor, &before) == 0, before.st_mode & S_IFMT == S_IFREG else { throw AstarothError.invalid("se requiere un archivo regular") }
        guard before.st_size <= limits.archiveBytes else { throw AstarothError.limit("tamaño del original") }
        let deadline = ContinuousClock.now.advanced(by: .seconds(limits.seconds))
        var data = Data()
        while true {
            try Task.checkCancellation()
            guard ContinuousClock.now < deadline else { throw AstarothError.limit("tiempo de adquisición") }
            let chunk = try handle.read(upToCount: 64 * 1024) ?? Data()
            if chunk.isEmpty { break }
            guard data.count + chunk.count <= limits.archiveBytes else { throw AstarothError.limit("tamaño adquirido") }
            data.append(chunk); try didRead(data.count)
        }
        guard fstat(descriptor, &after) == 0, lstat(url.path, &pathAfter) == 0,
              unchanged(before, after), unchanged(after, pathAfter), data.count == after.st_size else { throw AstarothError.changedSource }
        return (data, Date(timeIntervalSince1970: Double(before.st_mtimespec.tv_sec) + Double(before.st_mtimespec.tv_nsec) / 1e9))
    }
    private static func unchanged(_ a: stat, _ b: stat) -> Bool {
        a.st_dev == b.st_dev && a.st_ino == b.st_ino && a.st_size == b.st_size && a.st_mode == b.st_mode &&
        a.st_mtimespec.tv_sec == b.st_mtimespec.tv_sec && a.st_mtimespec.tv_nsec == b.st_mtimespec.tv_nsec &&
        a.st_ctimespec.tv_sec == b.st_ctimespec.tv_sec && a.st_ctimespec.tv_nsec == b.st_ctimespec.tv_nsec
    }
}
public enum DocumentImporter {
    @concurrent public static func acquire(_ url: URL, role: DocumentRole, limits: Limits = Limits()) async throws -> DocumentSnapshot {
        guard ["docx","xlsx","pdf"].contains(url.pathExtension.lowercased()) else { throw AstarothError.unsupported }
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        let (bytes, modified) = try StableAcquisition.read(url, limits: limits)
        let parsed = try DocumentParser.parse(bytes, limits: limits)
        try Task.checkCancellation()
        return DocumentSnapshot(name: url.lastPathComponent, role: role, bytes: bytes, acquiredAt: Date(), fileModifiedAt: modified, parsed: parsed)
    }
}
