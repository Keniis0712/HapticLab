import Foundation

// Persists downloaded configs to Documents/HapticLab/
final class ConfigStore {
    static let shared = ConfigStore()

    private let dir: URL = {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let dir = docs.appendingPathComponent("HapticLab", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }()

    func save(_ config: HapticConfig) throws {
        let data = try JSONEncoder().encode(config)
        let file = dir.appendingPathComponent("\(config.name).json")
        try data.write(to: file, options: .atomic)
    }

    func load() -> [HapticConfig] {
        let files = (try? FileManager.default.contentsOfDirectory(
            at: dir, includingPropertiesForKeys: nil)) ?? []
        return files.compactMap { url in
            guard let data = try? Data(contentsOf: url) else { return nil }
            return try? JSONDecoder().decode(HapticConfig.self, from: data)
        }.sorted { $0.name < $1.name }
    }

    func delete(_ config: HapticConfig) {
        let file = dir.appendingPathComponent("\(config.name).json")
        try? FileManager.default.removeItem(at: file)
    }
}
