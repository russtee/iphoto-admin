#if os(macOS)
import AppKit
import SwiftUI

@main
struct IPhotoAdmin: App {
    @NSApplicationDelegateAdaptor(ApplicationDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            LibraryView()
        }
    }
}

@MainActor
private final class ApplicationDelegate: NSObject, NSApplicationDelegate {
    func applicationWillFinishLaunching(_ notification: Notification) {
        // swift run launches an unbundled executable, which defaults to
        // prohibiting windows and application activation.
        NSApplication.shared.setActivationPolicy(.regular)
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        DispatchQueue.main.async {
            let app = NSApplication.shared
            for window in app.windows where window.canBecomeMain {
                window.makeKeyAndOrderFront(nil)
            }
            if #available(macOS 14.0, *) {
                app.activate()
            } else {
                app.activate(ignoringOtherApps: true)
            }
        }
    }
}

struct LibraryView: View {
    @State private var items: [LibraryItem] = []
    @State private var selectedItemID: LibraryItem.ID?
    @State private var totalSize: Int64?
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
                Spacer()
                if let totalSize {
                    VStack(alignment: .trailing) {
                        Text("Total originals")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(ByteCountFormatter.string(fromByteCount: totalSize, countStyle: .file))
                            .font(.headline)
                            .monospacedDigit()
                    }
                }
            }
            HSplitView {
                Table(items, selection: $selectedItemID, sortOrder: $sortOrder) {
                    TableColumn("Item", value: \.name)
                    TableColumn("Size", value: \.size) { item in
                        Text(ByteCountFormatter.string(fromByteCount: item.size, countStyle: .file))
                    }
                }
                .frame(minWidth: 350)
                .onChange(of: sortOrder) { order in
                    items.sort(using: order)
                }

                LibraryItemPreview(item: items.first { $0.id == selectedItemID })
                    .frame(minWidth: 280, idealWidth: 360)
            }
        }
        .padding()
        .frame(minWidth: 900, minHeight: 500)
    }

    private func chooseLibrary() {
        let panel = NSOpenPanel()
        panel.message = "Choose an iPhoto library."
        panel.canChooseFiles = true
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        guard panel.runModal() == .OK, let url = panel.url else { return }

        items = []
        selectedItemID = nil
        totalSize = nil
        isScanning = true
        status = "Scanning \(url.lastPathComponent)…"
        Task {
            do {
                let result = try await Task.detached {
                    try LibraryScanner.scan(url)
                }.value
                items = result.items.sorted(using: sortOrder)
                totalSize = result.totalSize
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
