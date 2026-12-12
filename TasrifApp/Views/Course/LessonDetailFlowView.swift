import SwiftUI

struct LessonDetailFlowView: View {
    let lesson: Lesson
    let onOpenBook: (Int) -> Void

    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme

    @State private var step: Int = 0
    @State private var activeQuiz: QuizSessionConfig? = nil

    private let stepTitles = ["1. Матн книги", "2. Разбор курса", "3. Практика"]

    var body: some View {
        let palette = store.palette

        NavigationStack {
            ZStack {
                GeometricLatticeBackground(palette: palette)

                VStack(spacing: 0) {
                    stepSelector(palette: palette)

                    ScrollView {
                        VStack(alignment: .leading, spacing: 18) {
                            switch step {
                            case 0:
                                matnStepView(palette: palette)
                            case 1:
                                rulesStepView(palette: palette)
                            default:
                                practiceStepView(palette: palette)
                            }
                        }
                        .padding(.horizontal, 18)
                        .padding(.top, 14)
                        .padding(.bottom, 120)
                    }
                }
                .safeAreaInset(edge: .bottom) {
                    bottomNavBar(palette: palette)
                }
            }
            .navigationTitle("Урок \(lesson.id)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .fontWeight(.semibold)
                    }
                }
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button {
                        store.showHarakat.toggle()
                        Haptics.tap(store.hapticsEnabled)
                    } label: {
                        Image(systemName: store.showHarakat ? "textformat.abc.dottedunderline" : "textformat")
                    }
                    .accessibilityLabel("Переключить огласовки")

                    Button {
                        store.toggleBookmark(lessonID: lesson.id)
                    } label: {
                        Image(systemName: store.bookmarkedLessonIDs.contains(lesson.id) ? "bookmark.fill" : "bookmark")
                            .foregroundStyle(store.bookmarkedLessonIDs.contains(lesson.id) ? palette.secondary : .primary)
                    }
                }
            }
            .fullScreenCover(item: $activeQuiz) { config in
                QuizEngineView(config: config) { _, passed in
                    if passed {
                        dismiss()
                    }
                }
            }
        }
    }

    private func stepSelector(palette: ThemePalette) -> some View {
        HStack(spacing: 8) {
            ForEach(0..<3, id: \.self) { idx in
                Button {
                    Haptics.tap(store.hapticsEnabled)
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                        step = idx
                    }
                } label: {
                    Text(stepTitles[idx])
                        .font(.caption.weight(.bold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .padding(.vertical, 9)
                        .frame(maxWidth: .infinity)
                        .foregroundStyle(step == idx ? .white : .primary)
                        .background(
                            step == idx ? palette.accent : palette.card(for: scheme),
                            in: Capsule()
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    private func matnStepView(palette: ThemePalette) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            // Cover-inspired hero badge
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("УРОК \(lesson.id) • ОРИГИНАЛ «التصريف»")
                        .font(.caption2.weight(.bold))
                        .tracking(0.8)
                        .foregroundStyle(palette.accent)
                    Spacer()
                    Text(ArabicTextHelper.display(lesson.arabicKeyword, showHarakat: store.showHarakat))
                        .font(store.arabicFont.font(size: 18, weight: .bold))
                        .foregroundStyle(palette.secondary)
                }
                Text(lesson.title)
                    .font(.title3.weight(.bold))
                Text(lesson.summary)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(18)
            .background(palette.card(for: scheme), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(palette.border(for: scheme), lineWidth: 1))

            // Arabic Matn Block
            VStack(alignment: .trailing, spacing: 12) {
                HStack {
                    Label("Матн (Тасриф аль-‘Иззи)", systemImage: "book.closed.fill")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(palette.accent)
                    Spacer()
                    Text(store.showHarakat ? "С огласовками" : "Без огласовок")
                        .font(.caption2.weight(.semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(palette.accent.opacity(0.14), in: Capsule())
                }

                Text(ArabicTextHelper.display(lesson.matnArabic, showHarakat: store.showHarakat))
                    .font(store.arabicFont.font(size: CGFloat(store.arabicFontSize)))
                    .lineSpacing(CGFloat(store.lineSpacing + 4))
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .environment(\.layoutDirection, .rightToLeft)
            }
            .padding(20)
            .background(palette.card(for: scheme), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(palette.accent.opacity(0.32), lineWidth: 1.5))

            // Translation
            VStack(alignment: .leading, spacing: 8) {
                Label("Смысловой перевод матна", systemImage: "text.alignleft")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(palette.secondary)
                Text(ArabicTextHelper.display(lesson.matnTranslation, showHarakat: store.showHarakat))
                    .font(.system(size: CGFloat(store.russianFontSize), design: store.russianFont.design))
                    .lineSpacing(CGFloat(store.lineSpacing))
            }
            .padding(18)
            .background(palette.card(for: scheme), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(palette.border(for: scheme), lineWidth: 1))

            Button {
                Haptics.tap(store.hapticsEnabled)
                dismiss()
                onOpenBook(lesson.id)
            } label: {
                HStack {
                    Image(systemName: "book.pages.fill")
                    Text("Открыть главу в читалке «Книга»")
                        .font(.subheadline.weight(.semibold))
                    Spacer()
                    Image(systemName: "arrow.up.right")
                }
                .foregroundStyle(palette.accent)
                .padding(16)
                .background(palette.accent.opacity(0.1), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .buttonStyle(.plain)
        }
    }

    private func rulesStepView(palette: ThemePalette) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            ForEach(lesson.rules) { rule in
                VStack(alignment: .leading, spacing: 10) {
                    Text(rule.title)
                        .font(.headline.weight(.bold))
                        .foregroundStyle(palette.accent)

                    Text(ArabicTextHelper.display(rule.body, showHarakat: store.showHarakat))
                        .font(.system(size: CGFloat(store.russianFontSize), design: store.russianFont.design))
                        .lineSpacing(CGFloat(store.lineSpacing))

                    if let ex = rule.arabicExample {
                        Text(ArabicTextHelper.display(ex, showHarakat: store.showHarakat))
                            .font(store.arabicFont.font(size: CGFloat(max(20, store.arabicFontSize - 3)), weight: .semibold))
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .padding(.horizontal, 12)
                            .background(palette.accent.opacity(0.1), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .environment(\.layoutDirection, .rightToLeft)
                    }

                    if let note = rule.note {
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "lightbulb.fill")
                                .foregroundStyle(palette.secondary)
                                .font(.caption)
                                .padding(.top, 2)
                            Text(ArabicTextHelper.display(note, showHarakat: store.showHarakat))
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                        .padding(10)
                        .background(palette.secondary.opacity(0.1), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(palette.card(for: scheme), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(palette.border(for: scheme), lineWidth: 1))
            }

            ForEach(lesson.tables) { table in
                MorphTableCardView(table: table)
            }
        }
    }

    private func practiceStepView(palette: ThemePalette) -> some View {
        VStack(spacing: 20) {
            ZStack {
                QuatrefoilShape()
                    .fill(palette.accent.opacity(0.16))
                    .frame(width: 124, height: 124)
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 46))
                    .foregroundStyle(palette.accent)
            }
            .padding(.top, 20)

            VStack(spacing: 8) {
                Text("Закрепление урока \(lesson.id)")
                    .font(.title2.weight(.bold))
                Text("Пройдите короткий интерактивный тест (\(lesson.questions.count) заданий), чтобы открыть следующий урок и получить XP.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 12)

            if let stars = store.completedLessons[lesson.id] {
                HStack(spacing: 6) {
                    ForEach(1...3, id: \.self) { i in
                        Image(systemName: i <= stars ? "star.fill" : "star")
                            .foregroundStyle(palette.secondary)
                    }
                    Text("Урок уже пройден — можно повторить!")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(palette.card(for: scheme), in: Capsule())
            }

            Button {
                Haptics.medium(store.hapticsEnabled)
                activeQuiz = QuizSessionConfig(
                    id: "lesson_\(lesson.id)_\(UUID().uuidString)",
                    kind: .lesson(lesson.id),
                    title: "Урок \(lesson.id): \(lesson.shortTitle)",
                    subtitle: lesson.title,
                    passThreshold: 60,
                    questions: lesson.questions
                )
            } label: {
                Label("Начать упражнения", systemImage: "play.fill")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        LinearGradient(colors: [palette.accent, palette.secondary], startPoint: .leading, endPoint: .trailing),
                        in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                    )
            }
            .padding(.top, 8)
        }
        .padding(20)
        .background(palette.card(for: scheme), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(palette.border(for: scheme), lineWidth: 1))
    }

    private func bottomNavBar(palette: ThemePalette) -> some View {
        HStack(spacing: 12) {
            if step > 0 {
                Button {
                    Haptics.tap(store.hapticsEnabled)
                    withAnimation { step -= 1 }
                } label: {
                    Label("Назад", systemImage: "chevron.left")
                        .font(.subheadline.weight(.bold))
                        .padding(.horizontal, 18)
                        .padding(.vertical, 14)
                        .adaptiveGlass(in: Capsule(), interactive: true)
                }
                .buttonStyle(.plain)
            }

            Button {
                Haptics.tap(store.hapticsEnabled)
                if step < 2 {
                    withAnimation { step += 1 }
                } else {
                    activeQuiz = QuizSessionConfig(
                        id: "lesson_\(lesson.id)_\(UUID().uuidString)",
                        kind: .lesson(lesson.id),
                        title: "Урок \(lesson.id): \(lesson.shortTitle)",
                        subtitle: lesson.title,
                        passThreshold: 60,
                        questions: lesson.questions
                    )
                }
            } label: {
                HStack {
                    Text(step == 0 ? "К разбору курса" : (step == 1 ? "К практике" : "Запустить тест"))
                        .font(.headline.weight(.bold))
                    Image(systemName: step == 2 ? "play.fill" : "chevron.right")
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(palette.accent, in: Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
    }
}

struct MorphTableCardView: View {
    let table: MorphTable
    @Environment(AppStore.self) private var store
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let palette = store.palette
        VStack(alignment: .leading, spacing: 10) {
            Label(table.title, systemImage: "tablecells.fill")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(palette.tertiary)

            ScrollView(.horizontal, showsIndicators: false) {
                VStack(spacing: 0) {
                    HStack(spacing: 0) {
                        ForEach(Array(table.headers.enumerated()), id: \.offset) { _, header in
                            Text(header)
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.white)
                                .frame(minWidth: 112, alignment: .leading)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 10)
                        }
                    }
                    .background(palette.accent)

                    ForEach(Array(table.rows.enumerated()), id: \.offset) { rowIdx, row in
                        HStack(spacing: 0) {
                            ForEach(Array(row.enumerated()), id: \.offset) { _, cell in
                                let isAr = ArabicTextHelper.containsArabic(cell)
                                Text(ArabicTextHelper.display(cell, showHarakat: store.showHarakat))
                                    .font(isAr ? store.arabicFont.font(size: 16, weight: .medium) : .caption)
                                    .frame(minWidth: 112, alignment: .leading)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 9)
                            }
                        }
                        .background(rowIdx.isMultiple(of: 2) ? Color.clear : palette.accent.opacity(0.06))
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(palette.border(for: scheme), lineWidth: 1)
                )
            }
        }
        .padding(16)
        .background(palette.card(for: scheme), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(palette.border(for: scheme), lineWidth: 1))
    }
}
