import SwiftUI

struct LessonDetailFlowView: View {
    let lesson: Lesson
    let onOpenBook: (Int) -> Void

    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme

    @State private var step: Int = 0
    @State private var activeQuiz: QuizSessionConfig? = nil
    @State private var showTypography: Bool = false

    private let stepTitles = ["1. Текст книги", "2. Разбор курса", "3. Практика"]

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
                                textStepView(palette: palette)
                            case 1:
                                rulesStepView(palette: palette)
                            default:
                                practiceStepView(palette: palette)
                            }
                        }
                        .padding(.horizontal, 16)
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
                        Haptics.tap(store.hapticsEnabled)
                        showTypography = true
                    } label: {
                        Image(systemName: "textformat.size")
                    }
                    .accessibilityLabel("Размер шрифта")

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
            .sheet(isPresented: $showTypography) {
                ReaderTypographySheet()
                    .presentationDetents([.medium, .large])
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
                        .font(.footnote.weight(.bold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .padding(.vertical, 10)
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

    private func textStepView(palette: ThemePalette) -> some View {
        let ruSize = CGFloat(store.russianFontSize)
        let arSize = CGFloat(store.arabicFontSize)

        return VStack(alignment: .leading, spacing: 16) {
            // Cover-inspired hero badge
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .center) {
                    Text("УРОК \(lesson.id) • «التصريف»")
                        .font(.caption.weight(.bold))
                        .tracking(0.6)
                        .foregroundStyle(palette.accent)
                    Spacer()
                    Text(ArabicTextHelper.display(lesson.arabicKeyword, showHarakat: store.showHarakat))
                        .font(store.arabicFont.font(size: max(22, arSize - 6), weight: .bold))
                        .foregroundStyle(palette.secondary)
                        .environment(\.layoutDirection, .rightToLeft)
                }
                Text(lesson.title)
                    .font(.system(size: ruSize + 4, weight: .bold, design: store.russianFont.design))
                    .fixedSize(horizontal: false, vertical: true)
                Text(ArabicTextHelper.display(lesson.summary, showHarakat: store.showHarakat))
                    .font(.system(size: max(17, ruSize - 1), design: store.russianFont.design))
                    .lineSpacing(CGFloat(store.lineSpacing))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(18)
            .background(palette.card(for: scheme), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(palette.border(for: scheme), lineWidth: 1))

            // Original Arabic Text Block
            VStack(alignment: .trailing, spacing: 14) {
                HStack {
                    Label("Текст книги (Тасриф аль-‘Иззи)", systemImage: "book.closed.fill")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(palette.accent)
                    Spacer()
                    Text(store.showHarakat ? "С огласовками" : "Без огласовок")
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(palette.accent.opacity(0.14), in: Capsule())
                }

                Text(ArabicTextHelper.display(lesson.matnArabic, showHarakat: store.showHarakat))
                    .font(store.arabicFont.font(size: arSize))
                    .lineSpacing(CGFloat(store.lineSpacing + 6))
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .fixedSize(horizontal: false, vertical: true)
                    .environment(\.layoutDirection, .rightToLeft)
            }
            .padding(20)
            .background(palette.card(for: scheme), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(palette.accent.opacity(0.32), lineWidth: 1.5))

            // Translation
            VStack(alignment: .leading, spacing: 10) {
                Label("Смысловой перевод текста", systemImage: "text.alignleft")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(palette.secondary)
                Text(ArabicTextHelper.display(lesson.matnTranslation, showHarakat: store.showHarakat))
                    .font(.system(size: ruSize, design: store.russianFont.design))
                    .lineSpacing(CGFloat(store.lineSpacing))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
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
                        .font(.body.weight(.semibold))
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
        let ruSize = CGFloat(store.russianFontSize)
        let arSize = CGFloat(store.arabicFontSize)

        return VStack(alignment: .leading, spacing: 16) {
            // Quick inline font-size adjustment bar inside the breakdown
            HStack(spacing: 10) {
                Label("Шрифт разбора", systemImage: "textformat.size")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                Button {
                    Haptics.tap(store.hapticsEnabled)
                    store.russianFontSize = max(15, store.russianFontSize - 2)
                    store.arabicFontSize = max(22, store.arabicFontSize - 2)
                } label: {
                    Text("A−")
                        .font(.subheadline.weight(.bold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(palette.accent.opacity(0.14), in: Capsule())
                        .foregroundStyle(palette.accent)
                }
                .buttonStyle(.plain)

                Button {
                    Haptics.tap(store.hapticsEnabled)
                    store.russianFontSize = min(30, store.russianFontSize + 2)
                    store.arabicFontSize = min(52, store.arabicFontSize + 2)
                } label: {
                    Text("A+")
                        .font(.subheadline.weight(.bold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(palette.accent.opacity(0.14), in: Capsule())
                        .foregroundStyle(palette.accent)
                }
                .buttonStyle(.plain)

                Button {
                    Haptics.tap(store.hapticsEnabled)
                    showTypography = true
                } label: {
                    Image(systemName: "slider.horizontal.3")
                        .font(.subheadline.weight(.bold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .background(palette.secondary.opacity(0.15), in: Capsule())
                        .foregroundStyle(palette.secondary)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(palette.card(for: scheme), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(palette.border(for: scheme), lineWidth: 1))

            ForEach(lesson.rules) { rule in
                VStack(alignment: .leading, spacing: 12) {
                    Text(rule.title)
                        .font(.system(size: ruSize + 2, weight: .bold, design: store.russianFont.design))
                        .foregroundStyle(palette.accent)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(ArabicTextHelper.display(rule.body, showHarakat: store.showHarakat))
                        .font(.system(size: ruSize, design: store.russianFont.design))
                        .lineSpacing(CGFloat(store.lineSpacing))
                        .fixedSize(horizontal: false, vertical: true)

                    if let ex = rule.arabicExample {
                        Text(ArabicTextHelper.display(ex, showHarakat: store.showHarakat))
                            .font(store.arabicFont.font(size: max(24, arSize - 2), weight: .semibold))
                            .lineSpacing(CGFloat(store.lineSpacing + 4))
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.vertical, 14)
                            .padding(.horizontal, 14)
                            .background(palette.accent.opacity(0.1), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .environment(\.layoutDirection, .rightToLeft)
                    }

                    if let note = rule.note {
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "lightbulb.fill")
                                .foregroundStyle(palette.secondary)
                                .font(.body)
                                .padding(.top, 2)
                            Text(ArabicTextHelper.display(note, showHarakat: store.showHarakat))
                                .font(.system(size: max(16, ruSize - 2), design: store.russianFont.design))
                                .lineSpacing(CGFloat(max(4, store.lineSpacing - 1)))
                                .foregroundStyle(.primary.opacity(0.88))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(palette.secondary.opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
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
                Text("Пройдите интерактивный тест (\(lesson.questions.count) заданий), чтобы открыть следующий урок и получить XP.")
                    .font(.body)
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
                        .font(.footnote.weight(.semibold))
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

// MARK: - Phone-Optimized Responsive Table (Zero Horizontal Scrolling)
struct MorphTableCardView: View {
    let table: MorphTable
    @Environment(AppStore.self) private var store
    @Environment(\.colorScheme) private var scheme

    private var ruCellSize: CGFloat {
        CGFloat(max(15, min(24, store.russianFontSize * 0.85)))
    }

    private var arCellSize: CGFloat {
        CGFloat(max(20, min(34, store.arabicFontSize * 0.74)))
    }

    private var useCompactGrid: Bool {
        table.headers.count <= 3
    }

    var body: some View {
        let palette = store.palette

        VStack(alignment: .leading, spacing: 12) {
            Label(table.title, systemImage: "tablecells.fill")
                .font(.system(size: CGFloat(max(16, store.russianFontSize - 1)), weight: .bold, design: store.russianFont.design))
                .foregroundStyle(palette.tertiary)
                .fixedSize(horizontal: false, vertical: true)

            if useCompactGrid {
                responsiveColumnGrid(palette: palette)
            } else {
                stackedRowCards(palette: palette)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(palette.card(for: scheme), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(palette.border(for: scheme), lineWidth: 1))
    }

    // 2–3 columns: clean full-width grid that wraps text vertically and never scrolls sideways
    private func responsiveColumnGrid(palette: ThemePalette) -> some View {
        let hasIndexCol = table.headers.first == "№"

        return VStack(spacing: 0) {
            // Header row
            HStack(alignment: .center, spacing: 6) {
                ForEach(Array(table.headers.enumerated()), id: \.offset) { colIdx, header in
                    let isArHeader = ArabicTextHelper.containsArabic(header)
                    Text(ArabicTextHelper.display(header, showHarakat: store.showHarakat))
                        .font(isArHeader
                              ? store.arabicFont.font(size: max(18, arCellSize - 2), weight: .bold)
                              : .system(size: max(13, ruCellSize - 2), weight: .bold, design: store.russianFont.design))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(isArHeader ? .trailing : .leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(
                            width: (hasIndexCol && colIdx == 0) ? 30 : nil,
                            alignment: (hasIndexCol && colIdx == 0) ? .center : (isArHeader ? .trailing : .leading)
                        )
                        .frame(maxWidth: (hasIndexCol && colIdx == 0) ? 30 : .infinity, alignment: (hasIndexCol && colIdx == 0) ? .center : (isArHeader ? .trailing : .leading))
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 10)
            .background(palette.accent)

            // Data rows
            ForEach(Array(table.rows.enumerated()), id: \.offset) { rowIdx, row in
                if rowIdx > 0 {
                    Divider().opacity(0.45)
                }

                HStack(alignment: .top, spacing: 6) {
                    ForEach(Array(row.enumerated()), id: \.offset) { colIdx, cell in
                        let isAr = ArabicTextHelper.containsArabic(cell)
                        Text(ArabicTextHelper.display(cell, showHarakat: store.showHarakat))
                            .font(isAr
                                  ? store.arabicFont.font(size: arCellSize, weight: .semibold)
                                  : .system(size: ruCellSize, weight: colIdx == 0 ? .semibold : .regular, design: store.russianFont.design))
                            .foregroundStyle(colIdx == 0 && !isAr ? palette.accent : .primary)
                            .multilineTextAlignment(isAr ? .trailing : .leading)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(
                                width: (hasIndexCol && colIdx == 0) ? 30 : nil,
                                alignment: (hasIndexCol && colIdx == 0) ? .center : (isAr ? .trailing : .leading)
                            )
                            .frame(maxWidth: (hasIndexCol && colIdx == 0) ? 30 : .infinity, alignment: (hasIndexCol && colIdx == 0) ? .center : (isAr ? .trailing : .leading))
                            .environment(\.layoutDirection, isAr ? .rightToLeft : .leftToRight)
                    }
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 10)
                .background(rowIdx.isMultiple(of: 2) ? Color.clear : palette.accent.opacity(0.06))
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(palette.border(for: scheme), lineWidth: 1)
        )
    }

    // 4+ columns: phone-friendly structured cards per row so every column fits comfortably without sideways scroll
    private func stackedRowCards(palette: ThemePalette) -> some View {
        let isIndexed = table.headers.first == "№" && table.headers.count >= 3
        let pairGrid = [
            GridItem(.flexible(), spacing: 8, alignment: .top),
            GridItem(.flexible(), spacing: 8, alignment: .top)
        ]

        return VStack(spacing: 10) {
            ForEach(Array(table.rows.enumerated()), id: \.offset) { rowIdx, row in
                let headerStartCol = isIndexed ? 2 : 1
                let primaryTitle: String = {
                    if isIndexed && row.count >= 2 {
                        return "\(row[0]). \(row[1])"
                    }
                    return row.first ?? ""
                }()
                let primaryIsAr = ArabicTextHelper.containsArabic(primaryTitle)

                VStack(alignment: .leading, spacing: 8) {
                    // Row title banner
                    HStack(alignment: .center, spacing: 8) {
                        if !isIndexed {
                            Text("\(rowIdx + 1)")
                                .font(.caption2.weight(.bold).monospacedDigit())
                                .foregroundStyle(.white)
                                .frame(width: 22, height: 22)
                                .background(palette.accent, in: Circle())
                        }
                        Text(ArabicTextHelper.display(primaryTitle, showHarakat: store.showHarakat))
                            .font(primaryIsAr
                                  ? store.arabicFont.font(size: arCellSize + 2, weight: .bold)
                                  : .system(size: ruCellSize + 1, weight: .bold, design: store.russianFont.design))
                            .foregroundStyle(palette.accent)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: primaryIsAr ? .trailing : .leading)
                            .environment(\.layoutDirection, primaryIsAr ? .rightToLeft : .leftToRight)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(palette.accent.opacity(0.11))

                    // Remaining columns neatly paired in a 2-column grid (no horizontal scroll!)
                    let detailIndices = Array(headerStartCol..<min(table.headers.count, row.count))
                    LazyVGrid(columns: pairGrid, alignment: .leading, spacing: 8) {
                        ForEach(detailIndices, id: \.self) { colIdx in
                            let colHeader = table.headers[colIdx]
                            let cellValue = row[colIdx]
                            let isArVal = ArabicTextHelper.containsArabic(cellValue)
                            let isArHdr = ArabicTextHelper.containsArabic(colHeader)

                            VStack(alignment: isArVal ? .trailing : .leading, spacing: 4) {
                                Text(ArabicTextHelper.display(colHeader, showHarakat: store.showHarakat))
                                    .font(isArHdr
                                          ? store.arabicFont.font(size: max(16, arCellSize - 5), weight: .bold)
                                          : .system(size: max(12, ruCellSize - 3), weight: .bold, design: store.russianFont.design))
                                    .foregroundStyle(.secondary)
                                    .frame(maxWidth: .infinity, alignment: isArVal ? .trailing : .leading)
                                    .fixedSize(horizontal: false, vertical: true)

                                Text(ArabicTextHelper.display(cellValue, showHarakat: store.showHarakat))
                                    .font(isArVal
                                          ? store.arabicFont.font(size: arCellSize, weight: .semibold)
                                          : .system(size: ruCellSize, design: store.russianFont.design))
                                    .foregroundStyle(.primary)
                                    .multilineTextAlignment(isArVal ? .trailing : .leading)
                                    .frame(maxWidth: .infinity, alignment: isArVal ? .trailing : .leading)
                                    .fixedSize(horizontal: false, vertical: true)
                                    .environment(\.layoutDirection, isArVal ? .rightToLeft : .leftToRight)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .frame(maxWidth: .infinity, alignment: isArVal ? .trailing : .leading)
                            .background(palette.background(for: scheme).opacity(0.7), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                    }
                    .padding(.horizontal, 10)
                    .padding(.bottom, 10)
                }
                .background(rowIdx.isMultiple(of: 2) ? Color.clear : palette.accent.opacity(0.03))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(palette.border(for: scheme), lineWidth: 1)
                )
            }
        }
    }
}
