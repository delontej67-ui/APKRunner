import Foundation
import SwiftUI

struct APKItem: Identifiable {
    let id: UUID
    let name: String
    let fileName: String
    let importedAt: Date
    let fileURL: URL
}

@MainActor
final class APKLibrary: ObservableObject {
    @Published private(set) var items: [APKItem] = []
    private let folder: URL

    init() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        folder = docs.appendingPathComponent("ImportedAPKs", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        reload()
    }

    func importAPK(from source: URL) throws {
        guard source.pathExtension.lowercased() == "apk" else {
            throw NSError(domain: "APKRunner", code: 1, userInfo: [NSLocalizedDescriptionKey: "Choose an APK file."])
        }
        let access = source.startAccessingSecurityScopedResource()
        defer { if access { source.stopAccessingSecurityScopedResource() } }
        let destination = folder.appendingPathComponent(UUID().uuidString + "-" + source.lastPathComponent)
        try FileManager.default.copyItem(at: source, to: destination)
        reload()
    }

    func remove(_ item: APKItem) {
        try? FileManager.default.removeItem(at: item.fileURL)
        reload()
    }

    private func reload() {
        let urls = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: [.creationDateKey])) ?? []
        items = urls.filter { $0.pathExtension.lowercased() == "apk" }.map { url in
            let date = (try? url.resourceValues(forKeys: [.creationDateKey]).creationDate) ?? Date()
            return APKItem(id: UUID(), name: url.deletingPathExtension().lastPathComponent,
                           fileName: url.lastPathComponent, importedAt: date, fileURL: url)
        }.sorted { $0.importedAt > $1.importedAt }
    }
}
