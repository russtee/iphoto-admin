import Foundation

struct LibraryItem: Identifiable {
    let name: String
    let size: Int64

    var id: String { name }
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
    static func scan(_ library: URL) throws -> [LibraryItem] {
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
        for case let url as URL in enumerator {
            let values = try url.resourceValues(forKeys: [.isRegularFileKey, .isSymbolicLinkKey, .fileSizeKey])
            guard values.isRegularFile == true, values.isSymbolicLink != true else { continue }
            guard let size = values.fileSize else { throw CocoaError(.fileReadUnknown) }
            let name = String(url.path.dropFirst(originals.path.count + 1))
            items.append(LibraryItem(name: name, size: Int64(size)))
        }
        if let enumerationError { throw enumerationError }
        return items
    }
}
