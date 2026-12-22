import Foundation
import Testing
@testable import IPhotoAdmin

struct IPhotoAdminTests {
    @Test func scansOriginalFilesAndSizes() throws {
        let library = temporaryLibrary()
        defer { try? FileManager.default.removeItem(at: library) }
        let folder = library.appendingPathComponent("Masters/2020", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try Data([1, 2, 3]).write(to: folder.appendingPathComponent("photo.jpg"))
        try Data([1]).write(to: folder.appendingPathComponent("video.mov"))
        try Data(repeating: 0, count: 100).write(to: library.appendingPathComponent("metadata.db"))

        let result = try LibraryScanner.scan(library)
        let items = result.items.sorted { $0.name < $1.name }
        #expect(items.map(\.name) == ["2020/photo.jpg", "2020/video.mov"])
        #expect(items.map(\.size) == [3, 1])
        #expect(items.sorted { $0.size < $1.size }.map(\.name) == ["2020/video.mov", "2020/photo.jpg"])
        #expect(result.totalSize == 4)
        #expect(try Data(contentsOf: items[0].url) == Data([1, 2, 3]))
        #expect(try Data(contentsOf: items[1].url) == Data([1]))
    }

    @Test func usesOlderOriginalsFolder() throws {
        let library = temporaryLibrary()
        defer { try? FileManager.default.removeItem(at: library) }
        let originals = library.appendingPathComponent("Originals", isDirectory: true)
        try FileManager.default.createDirectory(at: originals, withIntermediateDirectories: true)
        try Data([1]).write(to: originals.appendingPathComponent("photo.jpg"))

        let result = try LibraryScanner.scan(library)
        #expect(result.items.map(\.name) == ["photo.jpg"])
        #expect(result.totalSize == 1)
        #expect(try Data(contentsOf: result.items[0].url) == Data([1]))
    }

    @Test func doesNotDuplicateMastersAndOriginals() throws {
        let library = temporaryLibrary()
        defer { try? FileManager.default.removeItem(at: library) }
        for folder in ["Masters", "Originals"] {
            let url = library.appendingPathComponent(folder, isDirectory: true)
            try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
            try Data([1]).write(to: url.appendingPathComponent("photo.jpg"))
        }

        let result = try LibraryScanner.scan(library)
        #expect(result.items.count == 1)
        #expect(result.totalSize == 1)
    }

    @Test func reportsZeroSizeForEmptyLibrary() throws {
        let library = temporaryLibrary()
        defer { try? FileManager.default.removeItem(at: library) }
        try FileManager.default.createDirectory(
            at: library.appendingPathComponent("Masters", isDirectory: true),
            withIntermediateDirectories: true
        )

        let result = try LibraryScanner.scan(library)
        #expect(result.items.isEmpty)
        #expect(result.totalSize == 0)
    }

    @Test func rejectsFolderWithoutOriginals() throws {
        let library = temporaryLibrary()
        defer { try? FileManager.default.removeItem(at: library) }
        try FileManager.default.createDirectory(at: library, withIntermediateDirectories: true)

        #expect(throws: LibraryScanError.self) {
            try LibraryScanner.scan(library)
        }
    }

    private func temporaryLibrary() -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    }
}
