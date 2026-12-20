import Foundation
import LearningCore

public enum ContentError: Error, CustomStringConvertible, Equatable {
    case missingFile(String)
    case invalidJSON(file: String, reason: String)

    public var description: String {
        switch self {
        case let .missingFile(name): return "Missing content file: \(name)"
        case let .invalidJSON(file, reason): return "Invalid JSON in \(file): \(reason)"
        }
    }
}

/// Reads the JSON content files from a folder into a `ContentLibrary`.
public enum ContentLoader {
    public static let locale = "pt-PT"

    private struct WordsFile: Decodable { let words: [WordEntry] }
    private struct SentencesFile: Decodable { let sentences: [SentenceEntry] }
    private struct StoriesFile: Decodable { let stories: [Story] }
    private struct ProblemsFile: Decodable { let problems: [Problem] }

    /// The content folder inside the app bundle.
    public static func bundledDirectory(in bundle: Bundle) -> URL? {
        bundle.url(forResource: locale, withExtension: nil, subdirectory: "Content")
            ?? bundle.resourceURL?.appendingPathComponent("Content/\(locale)")
    }

    public static func load(from directory: URL) throws -> ContentLibrary {
        func decode<T: Decodable>(_ type: T.Type, _ name: String) throws -> T {
            let url = directory.appendingPathComponent(name)
            guard let data = try? Data(contentsOf: url) else { throw ContentError.missingFile(name) }
            do {
                return try JSONDecoder().decode(type, from: data)
            } catch {
                throw ContentError.invalidJSON(file: name, reason: String(describing: error))
            }
        }
        var glyphSets: [LetterStyle: GlyphSet] = [:]
        for style in LetterStyle.allCases {
            glyphSets[style] = try decode(GlyphSet.self, "glyphs-\(style.rawValue).json")
        }
        return ContentLibrary(
            words: try decode(WordsFile.self, "words.json").words,
            letters: try decode(LettersFile.self, "letters.json"),
            sentences: try decode(SentencesFile.self, "sentences.json").sentences,
            stories: try decode(StoriesFile.self, "stories.json").stories,
            problems: try decode(ProblemsFile.self, "problems.json").problems,
            maths: try decode(MathsContent.self, "maths.json"),
            curriculum: try decode(CurriculumFile.self, "curriculum.json"),
            stickers: try decode(StickersFile.self, "stickers.json"),
            prompts: try decode(PromptsFile.self, "prompts.json"),
            glyphSets: glyphSets
        )
    }
}
