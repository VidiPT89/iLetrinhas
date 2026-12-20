import ContentKit
import Foundation
import LearningCore

enum Fixtures {
    static let root = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

    static let library: ContentLibrary = {
        do {
            return try ContentLoader.load(from: root.appendingPathComponent("Resources/Content/pt-PT"))
        } catch {
            fatalError("Content could not be loaded: \(error)")
        }
    }()

    static let curriculum = Curriculum(library: library)
}
