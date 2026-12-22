#if os(macOS)
import AppKit
import SwiftUI

@main
struct IPhotoAdmin: App {
    var body: some Scene {
        WindowGroup {
            LibraryView()
        }
    }
}

struct LibraryView: View {
    @State private var items: [LibraryItem] = []
    @State private var sortOrder = [KeyPathComparator(\LibraryItem.name)]
    @State private var status = "Choose an iPhoto library to scan its original files."
    @State private var isScanning = false

    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Button("Choose iPhoto Library…", action: chooseLibrary)
                    .disabled(isScanning)
                if isScanning {
                    ProgressView().controlSize(.small)
                }
                Text(status)
                    .foregroundColor(.secondary)
                    .textSelection(.enabled)
            }
            Table(items, sortOrder: $sortOrder) {
                TableColumn("Item", value: \.name)
                TableColumn("Size", value: \.size) { item in
                    Text(ByteCountFormatter.string(fromByteCount: item.size, countStyle: .file))
                }
            }
            .onChange(of: sortOrder) { order in
                items.sort(using: order)
            }
        }
        .padding()
        .frame(minWidth: 650, minHeight: 400)
    }

    private func chooseLibrary() {
        let panel = NSOpenPanel()
        panel.message = "Choose an iPhoto library."
        panel.canChooseFiles = true
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        guard panel.runModal() == .OK, let url = panel.url else { return }

        items = []
        isScanning = true
        status = "Scanning \(url.lastPathComponent)…"
        Task {
            do {
                let result = try await Task.detached {
                    try LibraryScanner.scan(url)
                }.value
                items = result.sorted(using: sortOrder)
                status = "\(items.count) items in \(url.lastPathComponent)"
            } catch {
                status = "Could not scan library: \(error.localizedDescription)"
            }
            isScanning = false
        }
    }
}
#else
import Foundation

@main
struct IPhotoAdmin {
    static func main() {
        print("IPhotoAdmin requires macOS.")
    }
}
#endif
