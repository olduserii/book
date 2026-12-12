import Foundation

struct Stage: Identifiable, Hashable, Sendable {
    let id: Int
    let title: String
    let arabicTitle: String
    let subtitle: String
    let icon: String
    let accentHex: UInt
    let lessonIDs: [Int]
}

struct LessonRule: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let body: String
    let arabicExample: String?
    let note: String?

    init(
        id: String,
        title: String,
        body: String,
        arabicExample: String? = nil,
        note: String? = nil
    ) {
        self.id = id
        self.title = title
        self.body = body
        self.arabicExample = arabicExample
        self.note = note
    }
}

struct MorphTable: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let headers: [String]
    let rows: [[String]]
}

enum QuestionKind: String, Codable, Hashable, Sendable {
    case multipleChoice
    case patternMatch
    case trueFalse
}

struct QuizQuestion: Identifiable, Hashable, Sendable {
    let id: String
    let lessonID: Int
    let kind: QuestionKind
    let prompt: String
    let arabicCue: String?
    let options: [String]
    let correctIndex: Int
    let explanation: String

    init(
        id: String,
        lessonID: Int,
        kind: QuestionKind = .multipleChoice,
        prompt: String,
        arabicCue: String? = nil,
        options: [String],
        correctIndex: Int,
        explanation: String
    ) {
        self.id = id
        self.lessonID = lessonID
        self.kind = kind
        self.prompt = prompt
        self.arabicCue = arabicCue
        self.options = options
        self.correctIndex = correctIndex
        self.explanation = explanation
    }
}

struct Lesson: Identifiable, Hashable, Sendable {
    let id: Int
    let stageID: Int
    let title: String
    let shortTitle: String
    let arabicKeyword: String
    let matnArabic: String
    let matnTranslation: String
    let summary: String
    let rules: [LessonRule]
    let tables: [MorphTable]
    let questions: [QuizQuestion]
}

struct Flashcard: Identifiable, Hashable, Sendable {
    let id: String
    let category: String
    let frontArabic: String
    let frontHint: String
    let backRussian: String
    let example: String
}

struct ConjugationRow: Identifiable, Hashable, Sendable {
    let id: Int
    let person: String
    let arabicForm: String
    let template: String
    let note: String
}

struct ConjugationVerb: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let arabicTitle: String
    let category: String
    let tenseLabel: String
    let rows: [ConjugationRow]
}

enum QuizSessionKind: Hashable, Sendable {
    case lesson(Int)
    case stageExam(Int)
    case finalExam
    case blitz
    case mistakes
}

struct QuizSessionConfig: Identifiable, Hashable, Sendable {
    let id: String
    let kind: QuizSessionKind
    let title: String
    let subtitle: String
    let passThreshold: Int
    let questions: [QuizQuestion]
}

enum ArabicTextHelper {
    private static let harakatScalars: ClosedRange<UInt32> = 0x064B...0x065F
    private static let daggerAlif: UInt32 = 0x0670

    static func stripHarakat(_ text: String) -> String {
        let filtered = text.unicodeScalars.filter { scalar in
            !harakatScalars.contains(scalar.value) && scalar.value != daggerAlif
        }
        return String(String.UnicodeScalarView(filtered))
    }

    static func display(_ text: String, showHarakat: Bool) -> String {
        showHarakat ? text : stripHarakat(text)
    }

    static func containsArabic(_ text: String) -> Bool {
        text.unicodeScalars.contains { scalar in
            (0x0600...0x06FF).contains(scalar.value) || (0x0750...0x077F).contains(scalar.value)
        }
    }
}
