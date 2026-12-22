import Foundation

struct LibraryItem: Identifiable {
    let name: String
    let url: URL
    let size: Int64

    var id: String { name }
}

struct LibraryScanResult {
    let items: [LibraryItem]
    let totalSize: Int64
}

enum LibraryScanError: LocalizedError {
    case missingOriginals

    var errorDescription: String? {
        switch self {
        case .missingOriginals:
            return "The selected library does not contain a Masters or Originals folder."
        }
    }
}

enum LibraryScanner {
    static func scan(_ library: URL) throws -> LibraryScanResult {
        let manager = FileManager.default
        let originals = ["Masters", "Originals"]
            .map { library.appendingPathComponent($0, isDirectory: true) }
            .first { url in
                var isDirectory: ObjCBool = false
                return manager.fileExists(atPath: url.path, isDirectory: &isDirectory)
                    && isDirectory.boolValue
            }
        guard let originals else { throw LibraryScanError.missingOriginals }

        var enumerationError: Error?
        guard let enumerator = manager.enumerator(
            at: originals,
            includingPropertiesForKeys: [.isRegularFileKey, .isSymbolicLinkKey, .fileSizeKey],
            options: [.skipsHiddenFiles],
            errorHandler: { _, error in
                enumerationError = error
                return false
            }
        ) else {
            throw CocoaError(.fileReadUnknown)
        }

        var items: [LibraryItem] = []
        var totalSize: Int64 = 0
        for case let url as URL in enumerator {
            let values = try url.resourceValues(forKeys: [.isRegularFileKey, .isSymbolicLinkKey, .fileSizeKey])
            guard values.isRegularFile == true, values.isSymbolicLink != true else { continue }
            guard let size = values.fileSize else { throw CocoaError(.fileReadUnknown) }
            // The enumerator may normalize the root path, such as /var to /private/var.
            let name = url.pathComponents.suffix(enumerator.level).joined(separator: "/")
            items.append(LibraryItem(name: name, url: url, size: Int64(size)))
            totalSize += Int64(size)
        }
        if let enumerationError { throw enumerationError }
        return LibraryScanResult(items: items, totalSize: totalSize)
    }
}
