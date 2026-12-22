import Foundation
import XCTest
@testable import IPhotoAdmin

final class IPhotoAdminTests: XCTestCase {
    func testScansOriginalFilesAndSizes() throws {
        let library = temporaryLibrary()
        defer { try? FileManager.default.removeItem(at: library) }
        let folder = library.appendingPathComponent("Masters/2020", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try Data([1, 2, 3]).write(to: folder.appendingPathComponent("photo.jpg"))
        try Data([1]).write(to: folder.appendingPathComponent("video.mov"))

        let items = try LibraryScanner.scan(library).sorted { $0.name < $1.name }
        XCTAssertEqual(items.map(\.name), ["2020/photo.jpg", "2020/video.mov"])
        XCTAssertEqual(items.map(\.size), [3, 1])
        XCTAssertEqual(items.sorted { $0.size < $1.size }.map(\.name), ["2020/video.mov", "2020/photo.jpg"])
    }

    func testUsesOlderOriginalsFolder() throws {
        let library = temporaryLibrary()
        defer { try? FileManager.default.removeItem(at: library) }
        let originals = library.appendingPathComponent("Originals", isDirectory: true)
        try FileManager.default.createDirectory(at: originals, withIntermediateDirectories: true)
        try Data([1]).write(to: originals.appendingPathComponent("photo.jpg"))

        XCTAssertEqual(try LibraryScanner.scan(library).map(\.name), ["photo.jpg"])
    }

    func testDoesNotDuplicateMastersAndOriginals() throws {
        let library = temporaryLibrary()
        defer { try? FileManager.default.removeItem(at: library) }
        for folder in ["Masters", "Originals"] {
            let url = library.appendingPathComponent(folder, isDirectory: true)
            try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
            try Data([1]).write(to: url.appendingPathComponent("photo.jpg"))
        }

        XCTAssertEqual(try LibraryScanner.scan(library).count, 1)
    }

    func testRejectsFolderWithoutOriginals() throws {
        let library = temporaryLibrary()
        defer { try? FileManager.default.removeItem(at: library) }
        try FileManager.default.createDirectory(at: library, withIntermediateDirectories: true)

        XCTAssertThrowsError(try LibraryScanner.scan(library))
    }

    private func temporaryLibrary() -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    }
}
