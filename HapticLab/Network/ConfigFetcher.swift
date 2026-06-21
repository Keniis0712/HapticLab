import Foundation

// MARK: - Server index

struct HapticIndex: Codable {
    let configs: [HapticIndexEntry]
}

struct HapticIndexEntry: Codable, Identifiable {
    var id: String { slug }
    let slug: String
    let name: String
    let description: String
    let path: String       // relative path, fetcher resolves against base URL
}

// MARK: - Fetcher

final class ConfigFetcher {
    func fetchIndex(baseURL: String) async throws -> HapticIndex {
        try await get(url: baseURL.trimSlash + "/index.json")
    }

    func fetchConfig(baseURL: String, path: String) async throws -> HapticConfig {
        let url = path.hasPrefix("http") ? path : baseURL.trimSlash + "/" + path.trimSlash
        return try await get(url: url)
    }

    private func get<T: Decodable>(url urlString: String) async throws -> T {
        guard let url = URL(string: urlString) else { throw URLError(.badURL) }
        let (data, response) = try await URLSession.shared.data(from: url)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder().decode(T.self, from: data)
    }
}

private extension String {
    var trimSlash: String { self.hasSuffix("/") ? String(self.dropLast()) : self }
}
