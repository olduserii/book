import SwiftUI
import Observation

enum ArabicFontChoice: String, CaseIterable, Identifiable, Codable, Sendable {
    case system
    case geeza
    case damascus
    case alNile
    case baghdad

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .system: return "SF Arabic (Системный)"
        case .geeza: return "Geeza Pro (Насх)"
        case .damascus: return "Damascus (Книжный)"
        case .alNile: return "Al Nile (Чёткий)"
        case .baghdad: return "Baghdad (Каллиграфия)"
        }
    }

    func font(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        switch self {
        case .system:
            return .system(size: size, weight: weight)
        case .geeza:
            return weight == .bold || weight == .semibold
                ? .custom("GeezaPro-Bold", size: size)
                : .custom("GeezaPro", size: size)
        case .damascus:
            return .custom("Damascus", size: size)
        case .alNile:
            return .custom("AlNile", size: size)
        case .baghdad:
            return .custom("Baghdad", size: size)
        }
    }
}

enum RussianFontChoice: String, CaseIterable, Identifiable, Codable, Sendable {
    case system
    case serif
    case rounded

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .system: return "SF Pro (Современный)"
        case .serif: return "New York (Книжный)"
        case .rounded: return "SF Rounded (Мягкий)"
        }
    }

    var design: Font.Design {
        switch self {
        case .system: return .default
        case .serif: return .serif
        case .rounded: return .rounded
        }
    }
}

enum ReaderPaperTheme: String, CaseIterable, Identifiable, Codable, Sendable {
    case matchApp
    case parchment
    case sepia
    case pureLight
    case oledDark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .matchApp: return "Как тема"
        case .parchment: return "Пергамент"
        case .sepia: return "Сепия"
        case .pureLight: return "Белая"
        case .oledDark: return "Ночь OLED"
        }
    }

    func background(palette: ThemePalette, scheme: ColorScheme) -> Color {
        switch self {
        case .matchApp: return palette.background(for: scheme)
        case .parchment: return Color(hex: 0xF5F0E4)
        case .sepia: return Color(hex: 0xEFE4CE)
        case .pureLight: return Color(hex: 0xFFFFFF)
        case .oledDark: return Color(hex: 0x08090A)
        }
    }

    func card(palette: ThemePalette, scheme: ColorScheme) -> Color {
        switch self {
        case .matchApp: return palette.card(for: scheme)
        case .parchment: return Color(hex: 0xFCF9F2)
        case .sepia: return Color(hex: 0xF8F0DF)
        case .pureLight: return Color(hex: 0xF7F8FA)
        case .oledDark: return Color(hex: 0x141619)
        }
    }

    func textColor(scheme: ColorScheme) -> Color {
        switch self {
        case .matchApp: return scheme == .dark ? Color(hex: 0xF3F1EC) : Color(hex: 0x1E2124)
        case .parchment, .sepia, .pureLight: return Color(hex: 0x1F1C18)
        case .oledDark: return Color(hex: 0xEAE6DC)
        }
    }
}

private struct PersistedAppState: Codable, Sendable {
    var themeID: AppThemeID = .coverClassic
    var appearanceMode: AppearanceMode = .system
    var hapticsEnabled: Bool = true
    var unlockAllLessons: Bool = false

    var arabicFont: ArabicFontChoice = .geeza
    var russianFont: RussianFontChoice = .system
    var arabicFontSize: Double = 26
    var russianFontSize: Double = 16
    var lineSpacing: Double = 6
    var showHarakat: Bool = true
    var readerPaperTheme: ReaderPaperTheme = .matchApp
    var pdfInvertInDark: Bool = false

    var completedLessons: [Int: Int] = [:]
    var passedStageExams: [Int] = []
    var finalExamPassed: Bool = false
    var xp: Int = 0
    var streakDays: Int = 0
    var lastStudyDayKey: String = ""
    var bookmarkedLessonIDs: [Int] = []
    var mistakeQuestionIDs: [String] = []
    var lastReadLessonID: Int = 1
    var importedPDFFileName: String? = nil
}

@MainActor
@Observable
final class AppStore {
    @ObservationIgnored private let storageKey = "tasrif_app_persisted_state_v1"

    var themeID: AppThemeID = .coverClassic { didSet { save() } }
    var appearanceMode: AppearanceMode = .system { didSet { save() } }
    var hapticsEnabled: Bool = true { didSet { save() } }
    var unlockAllLessons: Bool = false { didSet { save() } }

    var arabicFont: ArabicFontChoice = .geeza { didSet { save() } }
    var russianFont: RussianFontChoice = .system { didSet { save() } }
    var arabicFontSize: Double = 26 { didSet { save() } }
    var russianFontSize: Double = 16 { didSet { save() } }
    var lineSpacing: Double = 6 { didSet { save() } }
    var showHarakat: Bool = true { didSet { save() } }
    var readerPaperTheme: ReaderPaperTheme = .matchApp { didSet { save() } }
    var pdfInvertInDark: Bool = false { didSet { save() } }

    var completedLessons: [Int: Int] = [:]
    var passedStageExams: Set<Int> = []
    var finalExamPassed: Bool = false
    var xp: Int = 0
    var streakDays: Int = 0
    var lastStudyDayKey: String = ""
    var bookmarkedLessonIDs: Set<Int> = []
    var mistakeQuestionIDs: Set<String> = []
    var lastReadLessonID: Int = 1 { didSet { save() } }
    var importedPDFFileName: String? = nil

    let stages: [Stage] = CurriculumCatalog.stages
    let lessons: [Lesson] = CurriculumCatalog.lessons

    init() {
        load()
    }

    var palette: ThemePalette { themeID.palette }

    var completedLessonsCount: Int { completedLessons.count }

    var overallProgress: Double {
        guard !lessons.isEmpty else { return 0 }
        return Double(completedLessons.count) / Double(lessons.count)
    }

    func lesson(by id: Int) -> Lesson? {
        lessons.first { $0.id == id }
    }

    func stage(by id: Int) -> Stage? {
        stages.first { $0.id == id }
    }

    func isLessonUnlocked(_ id: Int) -> Bool {
        if unlockAllLessons || id == 1 { return true }
        if completedLessons[id] != nil { return true }
        guard let targetLesson = lesson(by: id) else { return false }

        // Require previous stage exam to be passed before starting a new stage
        if targetLesson.stageID > 1 {
            let prevStageID = targetLesson.stageID - 1
            if !passedStageExams.contains(prevStageID) {
                return false
            }
            if let stage = stage(by: targetLesson.stageID), stage.lessonIDs.first == id {
                return true
            }
        }
        return completedLessons[id - 1] != nil
    }

    func isStageExamUnlocked(_ stageID: Int) -> Bool {
        if unlockAllLessons { return true }
        guard let stage = stage(by: stageID) else { return false }
        return stage.lessonIDs.allSatisfy { completedLessons[$0] != nil }
    }

    func currentActiveLessonID() -> Int {
        for lesson in lessons {
            if isLessonUnlocked(lesson.id) && completedLessons[lesson.id] == nil {
                return lesson.id
            }
        }
        return lessons.last?.id ?? 1
    }

    func completeLesson(id: Int, scorePercent: Int, earnedXP: Int) {
        let stars: Int
        if scorePercent >= 90 { stars = 3 }
        else if scorePercent >= 70 { stars = 2 }
        else { stars = 1 }

        let existing = completedLessons[id] ?? 0
        completedLessons[id] = max(existing, stars)
        xp += earnedXP
        touchStreak()
        save()
    }

    func completeStageExam(stageID: Int, passed: Bool, earnedXP: Int) {
        if passed {
            passedStageExams.insert(stageID)
        }
        xp += earnedXP
        touchStreak()
        save()
    }

    func completeFinalExam(passed: Bool, earnedXP: Int) {
        if passed {
            finalExamPassed = true
        }
        xp += earnedXP
        touchStreak()
        save()
    }

    func recordAnswer(questionID: String, isCorrect: Bool) {
        if isCorrect {
            mistakeQuestionIDs.remove(questionID)
        } else {
            mistakeQuestionIDs.insert(questionID)
        }
        save()
    }

    func toggleBookmark(lessonID: Int) {
        if bookmarkedLessonIDs.contains(lessonID) {
            bookmarkedLessonIDs.remove(lessonID)
        } else {
            bookmarkedLessonIDs.insert(lessonID)
        }
        Haptics.tap(hapticsEnabled)
        save()
    }

    func rankInfo() -> (arabic: String, russian: String, nextXP: Int) {
        switch xp {
        case 0..<250: return ("طَالِبُ عِلْمٍ", "Искатель знаний", 250)
        case 250..<700: return ("مُبْتَدِئٌ", "Начинающий сарфист", 700)
        case 700..<1400: return ("مُتَوَسِّطٌ", "Уверенный ученик", 1400)
        case 1400..<2400: return ("مُتْقِنٌ", "Знаток пород и корней", 2400)
        default: return ("صَرْفِيٌّ مَاهِرٌ", "Мастер Тасрифа", 4000)
        }
    }

    func saveImportedPDF(from url: URL) throws {
        let accessing = url.startAccessingSecurityScopedResource()
        defer {
            if accessing { url.stopAccessingSecurityScopedResource() }
        }
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let destination = docs.appendingPathComponent("tasrif_imported.pdf")
        if FileManager.default.fileExists(atPath: destination.path) {
            try FileManager.default.removeItem(at: destination)
        }
        try FileManager.default.copyItem(at: url, to: destination)
        importedPDFFileName = "tasrif_imported.pdf"
        save()
    }

    func resolvedPDFURL() -> URL? {
        if let fileName = importedPDFFileName {
            let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            let url = docs.appendingPathComponent(fileName)
            if FileManager.default.fileExists(atPath: url.path) {
                return url
            }
        }
        if let bundled = Bundle.main.url(forResource: "tasrif_book", withExtension: "pdf") {
            return bundled
        }
        return nil
    }

    func resetProgress() {
        completedLessons = [:]
        passedStageExams = []
        finalExamPassed = false
        xp = 0
        streakDays = 0
        lastStudyDayKey = ""
        mistakeQuestionIDs = []
        save()
    }

    private func touchStreak() {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let today = formatter.string(from: Date())
        if lastStudyDayKey == today { return }

        if let yesterdayDate = Calendar.current.date(byAdding: .day, value: -1, to: Date()),
           lastStudyDayKey == formatter.string(from: yesterdayDate) {
            streakDays += 1
        } else {
            streakDays = max(1, streakDays == 0 ? 1 : 1)
        }
        lastStudyDayKey = today
    }

    private func save() {
        let state = PersistedAppState(
            themeID: themeID,
            appearanceMode: appearanceMode,
            hapticsEnabled: hapticsEnabled,
            unlockAllLessons: unlockAllLessons,
            arabicFont: arabicFont,
            russianFont: russianFont,
            arabicFontSize: arabicFontSize,
            russianFontSize: russianFontSize,
            lineSpacing: lineSpacing,
            showHarakat: showHarakat,
            readerPaperTheme: readerPaperTheme,
            pdfInvertInDark: pdfInvertInDark,
            completedLessons: completedLessons,
            passedStageExams: Array(passedStageExams),
            finalExamPassed: finalExamPassed,
            xp: xp,
            streakDays: streakDays,
            lastStudyDayKey: lastStudyDayKey,
            bookmarkedLessonIDs: Array(bookmarkedLessonIDs),
            mistakeQuestionIDs: Array(mistakeQuestionIDs),
            lastReadLessonID: lastReadLessonID,
            importedPDFFileName: importedPDFFileName
        )
        if let data = try? JSONEncoder().encode(state) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let state = try? JSONDecoder().decode(PersistedAppState.self, from: data) else {
            return
        }
        themeID = state.themeID
        appearanceMode = state.appearanceMode
        hapticsEnabled = state.hapticsEnabled
        unlockAllLessons = state.unlockAllLessons
        arabicFont = state.arabicFont
        russianFont = state.russianFont
        arabicFontSize = state.arabicFontSize
        russianFontSize = state.russianFontSize
        lineSpacing = state.lineSpacing
        showHarakat = state.showHarakat
        readerPaperTheme = state.readerPaperTheme
        pdfInvertInDark = state.pdfInvertInDark
        completedLessons = state.completedLessons
        passedStageExams = Set(state.passedStageExams)
        finalExamPassed = state.finalExamPassed
        xp = state.xp
        streakDays = state.streakDays
        lastStudyDayKey = state.lastStudyDayKey
        bookmarkedLessonIDs = Set(state.bookmarkedLessonIDs)
        mistakeQuestionIDs = Set(state.mistakeQuestionIDs)
        lastReadLessonID = state.lastReadLessonID
        importedPDFFileName = state.importedPDFFileName
    }
}
