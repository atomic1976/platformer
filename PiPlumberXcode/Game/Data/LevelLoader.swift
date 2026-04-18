import Foundation

enum LevelLoader {
    static func load(level number: Int) throws -> LevelFile {
        let candidates = [
            Bundle.main.url(forResource: "level\(number)", withExtension: "json", subdirectory: "Resources/Levels"),
            Bundle.main.url(forResource: "level\(number)", withExtension: "json")
        ]

        guard let url = candidates.compactMap({ $0 }).first else {
            throw NSError(domain: "LevelLoader", code: 404, userInfo: [NSLocalizedDescriptionKey: "Missing level \(number)"])
        }

        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode(LevelFile.self, from: data)
    }
}
