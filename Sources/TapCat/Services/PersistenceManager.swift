import Foundation

final class PersistenceManager {
    static let shared = PersistenceManager()

    private let fileURL: URL
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder
    private var pendingSaveWorkItem: DispatchWorkItem?
    private let queue = DispatchQueue(label: "com.heiyunxi.TapCat.persistence", qos: .utility)

    private init() {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let directory = appSupport.appendingPathComponent("TapCat", isDirectory: true)
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        self.fileURL = directory.appendingPathComponent("state.json")

        let enc = JSONEncoder()
        enc.outputFormatting = [.prettyPrinted, .sortedKeys]
        self.encoder = enc
        self.decoder = JSONDecoder()
    }

    func load() -> SavedPetState {
        guard let data = try? Data(contentsOf: fileURL),
              let state = try? decoder.decode(SavedPetState.self, from: data) else {
            return SavedPetState()
        }
        return state
    }

    func scheduleSave(_ state: SavedPetState, delay: TimeInterval = 1.5) {
        pendingSaveWorkItem?.cancel()
        let item = DispatchWorkItem { [weak self] in
            self?.writeNow(state)
        }
        pendingSaveWorkItem = item
        queue.asyncAfter(deadline: .now() + delay, execute: item)
    }

    func saveImmediately(_ state: SavedPetState) {
        pendingSaveWorkItem?.cancel()
        writeNow(state)
    }

    private func writeNow(_ state: SavedPetState) {
        guard let data = try? encoder.encode(state) else { return }
        try? data.write(to: fileURL, options: [.atomic])
    }
}
