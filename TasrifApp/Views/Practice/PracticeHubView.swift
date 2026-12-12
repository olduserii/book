import SwiftUI

struct PracticeHubView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.colorScheme) private var scheme

    @State private var activeQuiz: QuizSessionConfig? = nil

    var body: some View {
        let palette = store.palette

        NavigationStack {
            ZStack {
                GeometricLatticeBackground(palette: palette)

                ScrollView {
                    VStack(spacing: 18) {
                        // Quick Drills
                        HStack(spacing: 12) {
                            quickActionCard(
                                title: "Блиц-10",
                                subtitle: "Случайный микс",
                                icon: "bolt.circle.fill",
                                color: palette.accent
                            ) {
                                let qs = Array(CurriculumCatalog.allQuestions().shuffled().prefix(10))
                                activeQuiz = QuizSessionConfig(
                                    id: "blitz_\(UUID().uuidString)",
                                    kind: .blitz,
                                    title: "Блиц-тренировка (10 вопросов)",
                                    subtitle: "Смешанная проверка по курсу",
                                    passThreshold: 70,
                                    questions: qs
                                )
                            }

                            quickActionCard(
                                title: "Ошибки (\(store.mistakeQuestionIDs.count))",
                                subtitle: store.mistakeQuestionIDs.isEmpty ? "Всё чисто!" : "Повторить",
                                icon: "arrow.triangle.2.circlepath.circle.fill",
                                color: store.mistakeQuestionIDs.isEmpty ? palette.success : palette.danger
                            ) {
                                let mistakes = CurriculumCatalog.allQuestions().filter { store.mistakeQuestionIDs.contains($0.id) }
                                guard !mistakes.isEmpty else { return }
                                activeQuiz = QuizSessionConfig(
                                    id: "mistakes_\(UUID().uuidString)",
                                    kind: .mistakes,
                                    title: "Работа над ошибками",
                                    subtitle: "Ответьте верно, чтобы закрыть пробелы",
                                    passThreshold: 80,
                                    questions: mistakes.shuffled()
                                )
                            }
                        }

                        // Conjugation Lab & Flashcards Navigation Cards
                        NavigationLink {
                            ConjugationLabView()
                        } label: {
                            featureRowCard(
                                title: "Сарф-Лаборатория (\(PracticeCatalog.conjugationVerbs.count) таблиц по 14 форм)",
                                subtitle: "Интерактивные спряжения نَصَرَ، نُصِرَ، يَنْصُرُ، مَدَّ، يَعِدُ، صَانَ، بَاعَ، غَزَا، يَقِي، يَرَى с режимом самопроверки",
                                icon: "tablecells.badge.ellipsis",
                                color: palette.tertiary
                            )
                        }
                        .buttonStyle(.plain)

                        NavigationLink {
                            FlashcardsDeckView()
                        } label: {
                            featureRowCard(
                                title: "Флеш-карты правил и исключений",
                                subtitle: "\(PracticeCatalog.flashcards.count) карточек с 3D-переворотом: 7 законов и‘лаля, 23 породы, Сибавейхи, 11 и 6 исключений",
                                icon: "rectangle.stack.fill",
                                color: palette.secondary
                            )
                        }
                        .buttonStyle(.plain)

                        // Stage Exams Hall
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Зал зачётов по этапам")
                                .font(.headline.weight(.bold))
                                .padding(.horizontal, 4)

                            ForEach(store.stages) { stage in
                                let passed = store.passedStageExams.contains(stage.id)
                                let color = Color(hex: stage.accentHex)

                                Button {
                                    Haptics.medium(store.hapticsEnabled)
                                    let qs = Array(CurriculumCatalog.questionsForStage(stage.id).shuffled().prefix(9))
                                    activeQuiz = QuizSessionConfig(
                                        id: "hub_exam_\(stage.id)_\(UUID().uuidString)",
                                        kind: .stageExam(stage.id),
                                        title: "Зачёт Этапа \(stage.id)",
                                        subtitle: stage.title,
                                        passThreshold: 75,
                                        questions: qs
                                    )
                                } label: {
                                    HStack(spacing: 12) {
                                        Image(systemName: passed ? "checkmark.seal.fill" : stage.icon)
                                            .font(.title3)
                                            .foregroundStyle(passed ? palette.success : color)
                                            .frame(width: 40, height: 40)
                                            .background((passed ? palette.success : color).opacity(0.14), in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                                        VStack(alignment: .leading, spacing: 2) {
                                            Text("Зачёт \(stage.id): \(stage.title)")
                                                .font(.subheadline.weight(.bold))
                                                .foregroundStyle(.primary)
                                            Text("Уроки \(stage.lessonIDs.first ?? 1)–\(stage.lessonIDs.last ?? 1) • \(passed ? "Сдан" : "Не сдан")")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                        Spacer()
                                        Image(systemName: "play.fill")
                                            .font(.caption)
                                            .foregroundStyle(color)
                                    }
                                    .padding(14)
                                    .background(palette.card(for: scheme), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                                    .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(palette.border(for: scheme), lineWidth: 1))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }
            }
            .navigationTitle("Практика и Сарф")
            .fullScreenCover(item: $activeQuiz) { config in
                QuizEngineView(config: config)
            }
        }
    }

    private func quickActionCard(title: String, subtitle: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.medium(store.hapticsEnabled)
            action()
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: icon)
                    .font(.title)
                    .foregroundStyle(color)
                Text(title)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.primary)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(store.palette.card(for: scheme), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(color.opacity(0.35), lineWidth: 1.3))
        }
        .buttonStyle(.plain)
    }

    private func featureRowCard(title: String, subtitle: String, icon: String, color: Color) -> some View {
        HStack(spacing: 14) {
            ZStack {
                QuatrefoilShape()
                    .fill(color.opacity(0.16))
                    .frame(width: 56, height: 56)
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(color)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.primary)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption.weight(.bold))
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .background(store.palette.card(for: scheme), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(store.palette.border(for: scheme), lineWidth: 1))
    }
}

// MARK: - Interactive 14-Form Conjugation Lab
struct ConjugationLabView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.colorScheme) private var scheme

    @State private var selectedVerbID: String = PracticeCatalog.conjugationVerbs[0].id
    @State private var drillHidden: Bool = false
    @State private var revealedRowIDs: Set<Int> = []

    private var verb: ConjugationVerb {
        PracticeCatalog.conjugationVerbs.first { $0.id == selectedVerbID } ?? PracticeCatalog.conjugationVerbs[0]
    }

    var body: some View {
        let palette = store.palette

        ZStack {
            GeometricLatticeBackground(palette: palette)

            ScrollView {
                VStack(spacing: 16) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(PracticeCatalog.conjugationVerbs) { item in
                                let active = item.id == verb.id
                                Button {
                                    Haptics.tap(store.hapticsEnabled)
                                    selectedVerbID = item.id
                                    revealedRowIDs = []
                                } label: {
                                    VStack(spacing: 3) {
                                        Text(ArabicTextHelper.display(item.arabicTitle, showHarakat: store.showHarakat))
                                            .font(store.arabicFont.font(size: 16, weight: .bold))
                                        Text(item.title)
                                            .font(.caption2.weight(.semibold))
                                    }
                                    .foregroundStyle(active ? .white : .primary)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 10)
                                    .background(active ? palette.accent : palette.card(for: scheme), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 16)
                    }

                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(verb.category)
                                .font(.caption.weight(.bold))
                                .foregroundStyle(palette.accent)
                            Text(verb.tenseLabel)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Toggle("Самопроверка", isOn: $drillHidden)
                            .labelsHidden()
                        Text("Скрыть")
                            .font(.caption.weight(.semibold))
                    }
                    .padding(14)
                    .background(palette.card(for: scheme), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .padding(.horizontal, 16)
                    .onChange(of: drillHidden) { _, _ in
                        revealedRowIDs = []
                    }

                    VStack(spacing: 10) {
                        ForEach(verb.rows) { row in
                            let hidden = drillHidden && !revealedRowIDs.contains(row.id)
                            Button {
                                guard drillHidden else { return }
                                Haptics.tap(store.hapticsEnabled)
                                if revealedRowIDs.contains(row.id) {
                                    revealedRowIDs.remove(row.id)
                                } else {
                                    revealedRowIDs.insert(row.id)
                                }
                            } label: {
                                HStack(spacing: 12) {
                                    Text("\(row.id)")
                                        .font(.caption.weight(.bold).monospacedDigit())
                                        .foregroundStyle(.white)
                                        .frame(width: 26, height: 26)
                                        .background(palette.accent.opacity(0.85), in: Circle())

                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(row.person)
                                            .font(.system(size: CGFloat(max(16, min(21, store.russianFontSize - 2))), weight: .semibold, design: store.russianFont.design))
                                            .foregroundStyle(.primary)
                                        Text("\(row.note) • основа: \(ArabicTextHelper.display(row.template, showHarakat: store.showHarakat))")
                                            .font(.footnote)
                                            .foregroundStyle(.secondary)
                                    }

                                    Spacer()

                                    if hidden {
                                        Text("Показать")
                                            .font(.footnote.weight(.bold))
                                            .foregroundStyle(palette.secondary)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 6)
                                            .background(palette.secondary.opacity(0.14), in: Capsule())
                                    } else {
                                        Text(ArabicTextHelper.display(row.arabicForm, showHarakat: store.showHarakat))
                                            .font(store.arabicFont.font(size: CGFloat(max(26, min(36, store.arabicFontSize - 2))), weight: .bold))
                                            .foregroundStyle(palette.accent)
                                            .environment(\.layoutDirection, .rightToLeft)
                                    }
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 12)
                                .background(palette.card(for: scheme), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(palette.border(for: scheme), lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 30)
                }
                .padding(.top, 10)
            }
        }
        .navigationTitle("Сарф-Лаборатория")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - 3D Flip Flashcards Deck
struct FlashcardsDeckView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.colorScheme) private var scheme

    @State private var index: Int = 0
    @State private var isFlipped: Bool = false

    private let cards = PracticeCatalog.flashcards

    var body: some View {
        let palette = store.palette
        let card = cards[index]

        ZStack {
            GeometricLatticeBackground(palette: palette)

            VStack(spacing: 24) {
                HStack {
                    Text(card.category.uppercased())
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(palette.accent.opacity(0.15), in: Capsule())
                        .foregroundStyle(palette.accent)
                    Spacer()
                    Text("\(index + 1) / \(cards.count)")
                        .font(.subheadline.weight(.bold).monospacedDigit())
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 24)

                Spacer()

                Button {
                    Haptics.tap(store.hapticsEnabled)
                    withAnimation(.spring(response: 0.45, dampingFraction: 0.78)) {
                        isFlipped.toggle()
                    }
                } label: {
                    ZStack {
                        if !isFlipped {
                            VStack(spacing: 18) {
                                Text("НАЖМИТЕ ДЛЯ ОТВЕТА")
                                    .font(.caption2.weight(.bold))
                                    .tracking(1)
                                    .foregroundStyle(.secondary)
                                Text(ArabicTextHelper.display(card.frontArabic, showHarakat: store.showHarakat))
                                    .font(store.arabicFont.font(size: CGFloat(max(32, min(42, store.arabicFontSize + 2))), weight: .bold))
                                    .multilineTextAlignment(.center)
                                    .minimumScaleFactor(0.75)
                                    .environment(\.layoutDirection, .rightToLeft)
                                Text(card.frontHint)
                                    .font(.system(size: CGFloat(max(17, min(22, store.russianFontSize - 1))), weight: .medium, design: store.russianFont.design))
                                    .foregroundStyle(palette.accent)
                                    .multilineTextAlignment(.center)
                            }
                            .padding(24)
                        } else {
                            VStack(spacing: 16) {
                                Text("ПРАВИЛО")
                                    .font(.caption.weight(.bold))
                                    .tracking(1)
                                    .foregroundStyle(palette.secondary)
                                Text(ArabicTextHelper.display(card.backRussian, showHarakat: store.showHarakat))
                                    .font(.system(size: CGFloat(max(18, min(23, store.russianFontSize))), weight: .semibold, design: store.russianFont.design))
                                    .multilineTextAlignment(.center)
                                    .minimumScaleFactor(0.8)
                                Divider()
                                Text(ArabicTextHelper.display(card.example, showHarakat: store.showHarakat))
                                    .font(store.arabicFont.font(size: CGFloat(max(24, min(32, store.arabicFontSize - 4))), weight: .bold))
                                    .foregroundStyle(palette.accent)
                                    .multilineTextAlignment(.center)
                                    .minimumScaleFactor(0.75)
                                    .environment(\.layoutDirection, .rightToLeft)
                            }
                            .padding(24)
                            .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 360)
                    .background(palette.card(for: scheme), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .stroke(isFlipped ? palette.secondary : palette.accent, lineWidth: 2)
                    )
                    .shadow(color: Color.black.opacity(0.08), radius: 14, y: 6)
                    .rotation3DEffect(.degrees(isFlipped ? 180 : 0), axis: (x: 0, y: 1, z: 0))
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 22)

                Spacer()

                HStack(spacing: 16) {
                    Button {
                        Haptics.tap(store.hapticsEnabled)
                        isFlipped = false
                        index = (index - 1 + cards.count) % cards.count
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.headline.weight(.bold))
                            .frame(width: 56, height: 56)
                            .adaptiveGlass(in: Circle(), interactive: true)
                    }
                    .buttonStyle(.plain)

                    Button {
                        Haptics.tap(store.hapticsEnabled)
                        withAnimation { isFlipped.toggle() }
                    } label: {
                        Text(isFlipped ? "Показать вопрос" : "Перевернуть")
                            .font(.headline.weight(.bold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(palette.accent, in: Capsule())
                    }
                    .buttonStyle(.plain)

                    Button {
                        Haptics.tap(store.hapticsEnabled)
                        isFlipped = false
                        index = (index + 1) % cards.count
                    } label: {
                        Image(systemName: "chevron.right")
                            .font(.headline.weight(.bold))
                            .frame(width: 56, height: 56)
                            .adaptiveGlass(in: Circle(), interactive: true)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 28)
            }
            .padding(.top, 12)
        }
        .navigationTitle("Флеш-карты")
        .navigationBarTitleDisplayMode(.inline)
    }
}
