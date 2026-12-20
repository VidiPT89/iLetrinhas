import ContentKit
import Foundation
import LearningCore
import Testing

@Suite struct ContentTests {
    let library = Fixtures.library
    let curriculum = Fixtures.curriculum

    @Test func contentIsCoherent() {
        let issues = ContentValidator(library: library).validate()
        #expect(issues.isEmpty, "\(issues.map(\.description).joined(separator: "\n"))")
    }

    @Test func versionOneContentTargets() {
        #expect(library.words.count >= 300)
        #expect(library.stories.count >= 12)
        let used = Set(curriculum.allUnits.flatMap(\.kinds))
        #expect(used.count >= 40, "the curriculum uses \(used.count) exercise types")
        #expect(used == Set(ExerciseKind.allCases), "exercise types never used: \(Set(ExerciseKind.allCases).subtracting(used).map(\.rawValue))")
    }

    @Test func noBrazilianPortugueseAnywhere() throws {
        let url = Fixtures.root.appendingPathComponent("Tests/Fixtures/pt-BR-blocklist.txt")
        let blocklist = ContentValidator.parseBlocklist(try String(contentsOf: url, encoding: .utf8))
        #expect(blocklist.count >= 80)
        var found: [String] = []
        for text in ContentValidator(library: library).allChildFacingText() {
            for term in ContentValidator.brazilianTerms(in: text, blocklist: blocklist) { found.append("«\(term)» in «\(text)»") }
        }
        #expect(found.isEmpty, "\(found.joined(separator: "\n"))")
    }

    @Test func theBlocklistMatcherWorks() {
        let list = ["ônibus", "café da manhã", "equipe"]
        #expect(ContentValidator.brazilianTerms(in: "O Ônibus chegou.", blocklist: list) == ["ônibus"])
        #expect(ContentValidator.brazilianTerms(in: "Tomo o café da manhã cedo", blocklist: list) == ["café da manhã"])
        #expect(ContentValidator.brazilianTerms(in: "O equipamento da equipa", blocklist: list).isEmpty)
        #expect(ContentValidator.parseBlocklist("# nota\nÔnibus\n\n trem \n") == ["ônibus", "trem"])
    }

    @Test func parentsStringsAreAlsoEuropeanPortuguese() throws {
        let catalog = Fixtures.root.appendingPathComponent("Resources/Localizable.xcstrings")
        guard let data = try? Data(contentsOf: catalog) else { return }
        let blocklist = ContentValidator.parseBlocklist(
            try String(contentsOf: Fixtures.root.appendingPathComponent("Tests/Fixtures/pt-BR-blocklist.txt"), encoding: .utf8))
        let json = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        let strings = try #require(json["strings"] as? [String: Any])
        var found: [String] = []
        for (key, entry) in strings {
            guard let localizations = (entry as? [String: Any])?["localizations"] as? [String: Any] else {
                Issue.record("\(key) has no translations")
                continue
            }
            for language in ["pt-PT", "en"] {
                let unit = (localizations[language] as? [String: Any])?["stringUnit"] as? [String: Any]
                let value = unit?["value"] as? String ?? ""
                #expect(!value.isEmpty, "\(key) is missing in \(language)")
                #expect(!value.contains("—"), "\(key) uses a dash in \(language)")
                if language == "pt-PT" {
                    for term in ContentValidator.brazilianTerms(in: value, blocklist: blocklist) { found.append("«\(term)» in \(key)") }
                }
            }
        }
        #expect(found.isEmpty, "\(found.joined(separator: "\n"))")
    }

    @Test func noDashesInPortugueseText() {
        for text in ContentValidator(library: library).allChildFacingText() {
            #expect(!text.contains("—") && !text.contains("–"), "dash in «\(text)»")
        }
    }

    @Test func everyWordIsIllustratedAndItsSyllablesAddUp() {
        for word in library.words {
            #expect(!word.emoji.isEmpty, "\(word.id)")
            #expect(word.syllables.joined() == word.text, "\(word.id)")
        }
        #expect(Set(library.words.map(\.emoji)).count == library.words.count)
    }

    @Test func everyItemHasAudioByOneOfTheTwoPaths() {
        let resolver = AudioResolver(library: library)
        let factory = ExerciseFactory(library: library)
        var checked = 0
        for unit in curriculum.allUnits {
            for item in unit.items {
                for kind in factory.applicableKinds(unit.kinds, for: item) {
                    var rng = SeededGenerator(seed: item.raw.stableHash)
                    guard let exercise = factory.make(kind, item: item, context: .init(), using: &rng) else { continue }
                    for plan in resolver.plans(for: exercise) {
                        #expect(!plan.recordingKey.isEmpty, "\(exercise.id)")
                        #expect(!plan.speech.trimmingCharacters(in: .whitespaces).isEmpty, "\(exercise.id) has a silent cue")
                        checked += 1
                    }
                }
            }
        }
        #expect(checked > 1_000)
        for story in library.stories {
            for page in story.pages { #expect(!resolver.plan(for: .phrase(page.text)).speech.isEmpty) }
        }
    }

    @Test func letterSoundsFallBackToAnExampleWord() {
        let resolver = AudioResolver(library: library)
        let plan = resolver.plan(for: .letterSound("p"))
        #expect(plan.speech == "pê, de pato")
        #expect(plan.prefersRecording)
        #expect(plan.recordingKey == "letter.sound.p")
        #expect(resolver.plan(for: .diphthong("ão")).recordingKey != resolver.plan(for: .diphthong("ao")).recordingKey)
        let script = resolver.recordingScript(curriculum: curriculum)
        #expect(Set(script.map(\.key)).count == script.count, "two recordings share a file name")
        #expect(script.count > 150)
    }

    @Test func storiesAreOriginalInShapeAndComplete() {
        let settings = Set(library.stories.map(\.setting))
        for required in ["praia", "mercado", "eletrico", "aldeia", "santos-populares"] { #expect(settings.contains(required)) }
        for level in 1 ... 3 { #expect(library.stories.filter { $0.level == level }.count == 4) }
    }

    @Test func missingFilesAreReported() {
        let empty = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        #expect(throws: ContentError.missingFile("glyphs-print.json")) { try ContentLoader.load(from: empty) }
    }
}
