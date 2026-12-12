import SwiftUI
import PDFKit
import UniformTypeIdentifiers

enum BookReaderMode: String, CaseIterable, Identifiable {
    case combined = "Учебник"
    case pdfOriginal = "PDF"

    var id: String { rawValue }
}

struct PDFChapterLink: Identifiable, Sendable {
    let id: String
    let title: String
    let arabicSubtitle: String?
    let pageNumber: Int // 1-based page number in tasrif_book.pdf
}

enum PDFBookIndex {
    // Verified 1-based page map of TasrifApp/Resources/tasrif_book.pdf (273 pages)
    static let lessonPageMap: [Int: Int] = [
        1: 8, 2: 15, 3: 21, 4: 25,
        5: 27, 6: 32, 7: 35, 8: 39,
        9: 46, 10: 49, 11: 51, 12: 53,
        13: 57, 14: 61, 15: 64, 16: 66,
        17: 71, 18: 74, 19: 80, 20: 84,
        21: 89, 22: 93, 23: 96, 24: 100,
        25: 103, 26: 106, 27: 109, 28: 113,
        29: 120, 30: 124, 31: 127, 32: 132,
        33: 140, 34: 142, 35: 146, 36: 149
    ]

    static let extraSections: [PDFChapterLink] = [
        PDFChapterLink(id: "cover", title: "Обложка и введение (история Сарфа)", arabicSubtitle: "مُقَدِّمَةٌ فِي عِلْمِ الصَّرْفِ", pageNumber: 5),
        PDFChapterLink(id: "app1", title: "Приложение 1: Полное спряжение نَصَرَ", arabicSubtitle: "الأَمْثِلَةُ المُخْتَلِفَةُ وَالمُطَّرِدَةُ", pageNumber: 151),
        PDFChapterLink(id: "app2", title: "Приложение 2: Таблицы всех видов глаголов", arabicSubtitle: "جَدَاوِلُ التَّصْرِيفِ", pageNumber: 179),
        PDFChapterLink(id: "app3", title: "Приложение 3: Древовидные схемы", arabicSubtitle: "التَّشْجِيرَاتُ", pageNumber: 257),
        PDFChapterLink(id: "toc", title: "Оглавление оригинальной книги", arabicSubtitle: "الفِهْرِسُ", pageNumber: 271)
    ]

    static func pageNumber(forLessonID id: Int) -> Int {
        lessonPageMap[id] ?? 1
    }
}

struct PDFPageJumpRequest: Equatable {
    let id = UUID()
    let pageIndex: Int // 0-based
}

struct BookReaderView: View {
    @Binding var selectedLessonID: Int

    @Environment(AppStore.self) private var store
    @Environment(\.colorScheme) private var scheme

    @State private var mode: BookReaderMode = .combined
    @State private var showTOC: Bool = false
    @State private var showTypography: Bool = false
    @State private var showSearch: Bool = false
    @State private var showPDFImporter: Bool = false
    @State private var showPDFChapters: Bool = false
    @State private var importError: String? = nil

    // Native PDF Book Reader state
    @State private var pdfCurrentPage: Int = 0
    @State private var pdfTotalPages: Int = 273
    @State private var pdfJumpRequest: PDFPageJumpRequest? = nil
    @State private var pdfChromeVisible: Bool = true
    @State private var sliderPageValue: Double = 1
    @State private var isScrubbingPDF: Bool = false

    private var currentLesson: Lesson {
        store.lesson(by: selectedLessonID) ?? store.lessons[0]
    }

    var body: some View {
        let palette = store.palette
        let bg = store.readerPaperTheme.background(palette: palette, scheme: scheme)
        let cardBG = store.readerPaperTheme.card(palette: palette, scheme: scheme)
        let ink = store.readerPaperTheme.textColor(scheme: scheme)

        NavigationStack {
            ZStack {
                bg.ignoresSafeArea()

                VStack(spacing: 0) {
                    if mode == .combined || pdfChromeVisible {
                        Picker("Режим чтения", selection: $mode) {
                            ForEach(BookReaderMode.allCases) { m in
                                Text(m.rawValue).tag(m)
                            }
                        }
                        .pickerStyle(.segmented)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                    }

                    switch mode {
                    case .combined:
                        textReaderScroll(cardBG: cardBG, ink: ink)
                    case .pdfOriginal:
                        pdfTabBody(palette: palette, cardBG: cardBG)
                    }
                }
            }
            .navigationTitle(mode == .pdfOriginal && !pdfChromeVisible ? "" : "Книга «التصريف»")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(mode == .pdfOriginal && !pdfChromeVisible ? .hidden : .visible, for: .navigationBar)
            .toolbar {
                ToolbarItemGroup(placement: .topBarLeading) {
                    if mode == .pdfOriginal {
                        Button {
                            Haptics.tap(store.hapticsEnabled)
                            showPDFChapters = true
                        } label: {
                            Image(systemName: "list.bullet.indent")
                        }
                        .accessibilityLabel("Главы PDF")
                    } else {
                        Button {
                            Haptics.tap(store.hapticsEnabled)
                            showTOC = true
                        } label: {
                            Image(systemName: "list.bullet.indent")
                        }
                        .accessibilityLabel("Оглавление")

                        Button {
                            Haptics.tap(store.hapticsEnabled)
                            showSearch = true
                        } label: {
                            Image(systemName: "magnifyingglass")
                        }
                    }
                }

                ToolbarItemGroup(placement: .topBarTrailing) {
                    if mode == .pdfOriginal {
                        Button {
                            Haptics.tap(store.hapticsEnabled)
                            store.pdfPageCurlMode.toggle()
                        } label: {
                            Image(systemName: store.pdfPageCurlMode ? "book.pages" : "scroll")
                        }
                        .accessibilityLabel(store.pdfPageCurlMode ? "Режим книги" : "Режим ленты")

                        Menu {
                            Button {
                                store.pdfPageCurlMode.toggle()
                            } label: {
                                Label(
                                    store.pdfPageCurlMode ? "Переключить на вертикальную ленту" : "Переключить на книжные страницы",
                                    systemImage: store.pdfPageCurlMode ? "scroll" : "book.pages"
                                )
                            }

                            Button {
                                store.pdfSepiaTint.toggle()
                                if store.pdfSepiaTint { store.pdfInvertInDark = false }
                            } label: {
                                Label(
                                    store.pdfSepiaTint ? "Выключить бумагу «Сепия»" : "Тёплая бумага «Сепия»",
                                    systemImage: store.pdfSepiaTint ? "sun.max.fill" : "doc.plaintext"
                                )
                            }

                            Button {
                                store.pdfInvertInDark.toggle()
                                if store.pdfInvertInDark { store.pdfSepiaTint = false }
                            } label: {
                                Label(
                                    store.pdfInvertInDark ? "Выключить ночной режим PDF" : "Ночной режим PDF (инверсия)",
                                    systemImage: store.pdfInvertInDark ? "moon.fill" : "moon"
                                )
                            }

                            Divider()

                            Button {
                                showPDFChapters = true
                            } label: {
                                Label("Перейти к главе / приложению", systemImage: "bookmark.circle")
                            }

                            Button {
                                showPDFImporter = true
                            } label: {
                                Label("Заменить PDF-файл…", systemImage: "folder.badge.plus")
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                        }
                    } else {
                        Button {
                            store.toggleBookmark(lessonID: currentLesson.id)
                        } label: {
                            Image(systemName: store.bookmarkedLessonIDs.contains(currentLesson.id) ? "bookmark.fill" : "bookmark")
                                .foregroundStyle(store.bookmarkedLessonIDs.contains(currentLesson.id) ? palette.secondary : .primary)
                        }

                        Button {
                            Haptics.tap(store.hapticsEnabled)
                            showTypography = true
                        } label: {
                            Image(systemName: "textformat.size")
                        }
                        .accessibilityLabel("Настройки шрифта")
                    }
                }
            }
            .sheet(isPresented: $showTOC) {
                BookTOCSheet(selectedLessonID: $selectedLessonID)
            }
            .sheet(isPresented: $showPDFChapters) {
                PDFChapterJumpSheet(
                    currentPageOneBased: pdfCurrentPage + 1,
                    onJumpToPage: { oneBased in
                        jumpToPDFPage(oneBased: oneBased)
                    }
                )
            }
            .sheet(isPresented: $showTypography) {
                ReaderTypographySheet()
                    .presentationDetents([.medium, .large])
            }
            .sheet(isPresented: $showSearch) {
                BookSearchSheet(selectedLessonID: $selectedLessonID)
            }
            .fileImporter(
                isPresented: $showPDFImporter,
                allowedContentTypes: [.pdf],
                allowsMultipleSelection: false
            ) { result in
                switch result {
                case .success(let urls):
                    guard let first = urls.first else { return }
                    do {
                        try store.saveImportedPDF(from: first)
                        pdfCurrentPage = 0
                        store.pdfLastPageIndex = 0
                        Haptics.success(store.hapticsEnabled)
                    } catch {
                        importError = error.localizedDescription
                    }
                case .failure(let error):
                    importError = error.localizedDescription
                }
            }
            .alert("Ошибка импорта PDF", isPresented: Binding(get: { importError != nil }, set: { if !$0 { importError = nil } })) {
                Button("ОК", role: .cancel) {}
            } message: {
                Text(importError ?? "")
            }
            .onAppear {
                pdfCurrentPage = max(0, store.pdfLastPageIndex)
                sliderPageValue = Double(pdfCurrentPage + 1)
            }
            .onChange(of: selectedLessonID) { _, newValue in
                store.lastReadLessonID = newValue
            }
            .onChange(of: pdfCurrentPage) { _, newPage in
                store.pdfLastPageIndex = newPage
                if !isScrubbingPDF {
                    sliderPageValue = Double(newPage + 1)
                }
            }
        }
    }

    private func jumpToPDFPage(oneBased: Int) {
        let clamped = max(1, min(max(1, pdfTotalPages), oneBased))
        let zeroBased = clamped - 1
        pdfCurrentPage = zeroBased
        sliderPageValue = Double(clamped)
        pdfJumpRequest = PDFPageJumpRequest(pageIndex: zeroBased)
    }

    private func openLessonInPDF(_ lessonID: Int) {
        let targetPage = PDFBookIndex.pageNumber(forLessonID: lessonID)
        mode = .pdfOriginal
        pdfChromeVisible = true
        jumpToPDFPage(oneBased: targetPage)
    }

    private func textReaderScroll(cardBG: Color, ink: Color) -> some View {
        let palette = store.palette
        let lesson = currentLesson
        let ruSize = CGFloat(store.russianFontSize)
        let arSize = CGFloat(store.arabicFontSize)
        let pdfPage = PDFBookIndex.pageNumber(forLessonID: lesson.id)

        return ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header card
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("ГЛАВА / УРОК \(lesson.id) ИЗ 36")
                            .font(.caption.weight(.bold))
                            .tracking(0.8)
                            .foregroundStyle(palette.accent)
                        Spacer()
                        Text(ArabicTextHelper.display(lesson.arabicKeyword, showHarakat: store.showHarakat))
                            .font(store.arabicFont.font(size: max(22, arSize - 6), weight: .bold))
                            .foregroundStyle(palette.secondary)
                            .environment(\.layoutDirection, .rightToLeft)
                    }
                    Text(lesson.title)
                        .font(.system(size: ruSize + 5, weight: .bold, design: store.russianFont.design))
                        .foregroundStyle(ink)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(ArabicTextHelper.display(lesson.summary, showHarakat: store.showHarakat))
                        .font(.system(size: max(17, ruSize - 1), design: store.russianFont.design))
                        .lineSpacing(CGFloat(store.lineSpacing))
                        .foregroundStyle(ink.opacity(0.76))
                        .fixedSize(horizontal: false, vertical: true)

                    Button {
                        Haptics.tap(store.hapticsEnabled)
                        openLessonInPDF(lesson.id)
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "doc.richtext")
                            Text("Открыть в оригинале PDF (стр. \(pdfPage))")
                                .font(.footnote.weight(.semibold))
                            Spacer()
                            Image(systemName: "arrow.right")
                                .font(.caption.weight(.bold))
                        }
                        .foregroundStyle(palette.accent)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 9)
                        .background(palette.accent.opacity(0.11), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 4)
                }

                // Original Book Arabic Text
                VStack(alignment: .trailing, spacing: 14) {
                    HStack {
                        Text("ТЕКСТ КНИГИ «ТАСРИФ АЛЬ-‘ИЗЗИ»")
                            .font(.caption.weight(.bold))
                            .tracking(0.6)
                            .foregroundStyle(palette.accent)
                        Spacer()
                        Button {
                            store.showHarakat.toggle()
                            Haptics.tap(store.hapticsEnabled)
                        } label: {
                            Text(store.showHarakat ? "Огласовки: ВКЛ" : "Огласовки: ВЫКЛ")
                                .font(.caption.weight(.bold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(palette.accent.opacity(0.15), in: Capsule())
                                .foregroundStyle(palette.accent)
                        }
                        .buttonStyle(.plain)
                    }

                    Text(ArabicTextHelper.display(lesson.matnArabic, showHarakat: store.showHarakat))
                        .font(store.arabicFont.font(size: arSize))
                        .lineSpacing(CGFloat(store.lineSpacing + 6))
                        .foregroundStyle(ink)
                        .multilineTextAlignment(.trailing)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .fixedSize(horizontal: false, vertical: true)
                        .environment(\.layoutDirection, .rightToLeft)
                }
                .padding(20)
                .background(cardBG, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(palette.accent.opacity(0.28), lineWidth: 1.3))

                // Translation
                VStack(alignment: .leading, spacing: 10) {
                    Text("ПЕРЕВОД ТЕКСТА КНИГИ")
                        .font(.caption.weight(.bold))
                        .tracking(0.6)
                        .foregroundStyle(palette.secondary)
                    Text(ArabicTextHelper.display(lesson.matnTranslation, showHarakat: store.showHarakat))
                        .font(.system(size: ruSize, design: store.russianFont.design))
                        .lineSpacing(CGFloat(store.lineSpacing))
                        .foregroundStyle(ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(cardBG, in: RoundedRectangle(cornerRadius: 20, style: .continuous))

                // Full Textbook Commentary
                Text("Подробный разбор и правила из книги")
                    .font(.system(size: ruSize + 2, weight: .bold, design: store.russianFont.design))
                    .foregroundStyle(palette.accent)

                ForEach(lesson.rules) { rule in
                    VStack(alignment: .leading, spacing: 12) {
                        Text(rule.title)
                            .font(.system(size: ruSize + 2, weight: .bold, design: store.russianFont.design))
                            .foregroundStyle(ink)
                            .fixedSize(horizontal: false, vertical: true)

                        Text(ArabicTextHelper.display(rule.body, showHarakat: store.showHarakat))
                            .font(.system(size: ruSize, design: store.russianFont.design))
                            .lineSpacing(CGFloat(store.lineSpacing))
                            .foregroundStyle(ink.opacity(0.92))
                            .fixedSize(horizontal: false, vertical: true)

                        if let ex = rule.arabicExample {
                            Text(ArabicTextHelper.display(ex, showHarakat: store.showHarakat))
                                .font(store.arabicFont.font(size: max(24, arSize - 2), weight: .semibold))
                                .lineSpacing(CGFloat(store.lineSpacing + 4))
                                .foregroundStyle(ink)
                                .multilineTextAlignment(.center)
                                .frame(maxWidth: .infinity)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(14)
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
                                    .foregroundStyle(ink.opacity(0.86))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(palette.secondary.opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(cardBG, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                }

                ForEach(lesson.tables) { table in
                    MorphTableCardView(table: table)
                }

                // Prev / Next Chapter Bar
                HStack(spacing: 12) {
                    Button {
                        if selectedLessonID > 1 {
                            Haptics.tap(store.hapticsEnabled)
                            selectedLessonID -= 1
                        }
                    } label: {
                        Label("Предыдущий", systemImage: "chevron.left")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(cardBG, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .disabled(selectedLessonID <= 1)

                    Button {
                        if selectedLessonID < store.lessons.count {
                            Haptics.tap(store.hapticsEnabled)
                            selectedLessonID += 1
                        }
                    } label: {
                        HStack {
                            Text("Следующий")
                            Image(systemName: "chevron.right")
                        }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(selectedLessonID < store.lessons.count ? palette.accent : Color.gray, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .disabled(selectedLessonID >= store.lessons.count)
                }
                .padding(.top, 8)
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 36)
        }
    }

    @ViewBuilder
    private func pdfTabBody(palette: ThemePalette, cardBG: Color) -> some View {
        if let pdfURL = store.resolvedPDFURL() {
            let isInverted = store.pdfInvertInDark
            let isSepia = store.pdfSepiaTint && !isInverted

            ZStack(alignment: .bottom) {
                ZStack {
                    PDFKitRepresentedView(
                        url: pdfURL,
                        currentPageIndex: $pdfCurrentPage,
                        totalPages: $pdfTotalPages,
                        pageCurlMode: store.pdfPageCurlMode,
                        isInverted: isInverted,
                        isSepia: isSepia,
                        goToPageRequest: pdfJumpRequest,
                        onTapCanvas: {
                            withAnimation(.easeInOut(duration: 0.22)) {
                                pdfChromeVisible.toggle()
                            }
                        }
                    )
                    .colorInvert(enabled: isInverted)

                    if isSepia {
                        Color(hex: 0xF3E4C2)
                            .opacity(0.28)
                            .blendMode(.multiply)
                            .allowsHitTesting(false)
                    }
                }
                .ignoresSafeArea(edges: pdfChromeVisible ? [] : [.top, .bottom])

                if pdfChromeVisible {
                    pdfReaderBottomBar(palette: palette, cardBG: cardBG)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                } else {
                    // Subtle non-intrusive page counter pill in immersive reading mode
                    Text("\(pdfCurrentPage + 1) / \(max(1, pdfTotalPages))")
                        .font(.caption2.weight(.semibold).monospacedDigit())
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 5)
                        .background(.ultraThinMaterial, in: Capsule())
                        .padding(.bottom, 10)
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.22)) {
                                pdfChromeVisible = true
                            }
                        }
                }
            }
        } else {
            VStack(spacing: 20) {
                Spacer()
                ZStack {
                    QuatrefoilShape()
                        .fill(palette.accent.opacity(0.15))
                        .frame(width: 130, height: 130)
                    Image(systemName: "doc.fill.badge.plus")
                        .font(.system(size: 46))
                        .foregroundStyle(palette.accent)
                }

                VStack(spacing: 8) {
                    Text("Подключите оригинальный PDF книги")
                        .font(.title3.weight(.bold))
                    Text("Выберите скачанный PDF-файл «التصريف — Морфология арабского языка» из приложения «Файлы» на iPhone — он сохранится внутри приложения и будет работать офлайн.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 28)

                Button {
                    Haptics.medium(store.hapticsEnabled)
                    showPDFImporter = true
                } label: {
                    Label("Импортировать PDF с iPhone", systemImage: "folder.fill")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 15)
                        .background(palette.accent, in: Capsule())
                }

                Spacer()
            }
            .padding()
        }
    }

    private func pdfReaderBottomBar(palette: ThemePalette, cardBG: Color) -> some View {
        let total = max(1, pdfTotalPages)
        let currentOneBased = min(total, max(1, pdfCurrentPage + 1))
        let progressPercent = Int((Double(currentOneBased) / Double(total)) * 100)

        return VStack(spacing: 8) {
            HStack(spacing: 12) {
                Button {
                    Haptics.tap(store.hapticsEnabled)
                    jumpToPDFPage(oneBased: currentOneBased - 1)
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.subheadline.weight(.bold))
                        .frame(width: 34, height: 34)
                        .background(palette.accent.opacity(0.13), in: Circle())
                        .foregroundStyle(currentOneBased > 1 ? palette.accent : .secondary)
                }
                .disabled(currentOneBased <= 1)

                VStack(spacing: 2) {
                    Slider(
                        value: $sliderPageValue,
                        in: 1...Double(max(2, total)),
                        step: 1,
                        onEditingChanged: { editing in
                            isScrubbingPDF = editing
                            if !editing {
                                jumpToPDFPage(oneBased: Int(sliderPageValue))
                            }
                        }
                    )
                    .tint(palette.accent)

                    HStack {
                        Text("Стр. \(isScrubbingPDF ? Int(sliderPageValue) : currentOneBased) из \(total)")
                            .font(.caption.weight(.bold).monospacedDigit())
                            .foregroundStyle(.primary)
                        Spacer()
                        Text("\(progressPercent)% • \(store.pdfPageCurlMode ? "Книга" : "Лента")")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }
                }

                Button {
                    Haptics.tap(store.hapticsEnabled)
                    jumpToPDFPage(oneBased: currentOneBased + 1)
                } label: {
                    Image(systemName: "chevron.right")
                        .font(.subheadline.weight(.bold))
                        .frame(width: 34, height: 34)
                        .background(palette.accent.opacity(0.13), in: Circle())
                        .foregroundStyle(currentOneBased < total ? palette.accent : .secondary)
                }
                .disabled(currentOneBased >= total)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(palette.border(for: scheme), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.12), radius: 10, y: 4)
        .padding(.horizontal, 14)
        .padding(.bottom, 10)
    }
}

private extension View {
    @ViewBuilder
    func colorInvert(enabled: Bool) -> some View {
        if enabled {
            self.colorInvert()
        } else {
            self
        }
    }
}

struct PDFKitRepresentedView: UIViewRepresentable {
    let url: URL
    @Binding var currentPageIndex: Int
    @Binding var totalPages: Int
    let pageCurlMode: Bool
    let isInverted: Bool
    let isSepia: Bool
    let goToPageRequest: PDFPageJumpRequest?
    let onTapCanvas: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.autoScales = true
        view.pageShadowsEnabled = true
        view.displaysPageBreaks = true
        view.pageBreakMargins = UIEdgeInsets(top: 12, left: 10, bottom: 12, right: 10)
        view.interpolationQuality = .high

        applyDisplayMode(to: view, paged: pageCurlMode)
        context.coordinator.appliedPageCurlMode = pageCurlMode
        context.coordinator.attachObservers(to: view)

        // Single tap toggles HUD like Apple Books; double-tap toggles comfortable zoom
        let doubleTap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleDoubleTap(_:)))
        doubleTap.numberOfTapsRequired = 2
        doubleTap.delegate = context.coordinator

        let singleTap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleSingleTap(_:)))
        singleTap.numberOfTapsRequired = 1
        singleTap.require(toFail: doubleTap)
        singleTap.delegate = context.coordinator

        view.addGestureRecognizer(doubleTap)
        view.addGestureRecognizer(singleTap)

        loadIfNeeded(view: view, coordinator: context.coordinator)
        applyBackgroundColor(to: view)
        return view
    }

    func updateUIView(_ uiView: PDFView, context: Context) {
        context.coordinator.parent = self
        loadIfNeeded(view: uiView, coordinator: context.coordinator)

        if context.coordinator.appliedPageCurlMode != pageCurlMode {
            let preservedPage = uiView.currentPage
            applyDisplayMode(to: uiView, paged: pageCurlMode)
            context.coordinator.appliedPageCurlMode = pageCurlMode
            if let page = preservedPage {
                uiView.go(to: page)
            }
            uiView.autoScales = true
            uiView.scaleFactor = uiView.scaleFactorForSizeToFit
        }

        if let request = goToPageRequest, request.id != context.coordinator.lastJumpID {
            context.coordinator.lastJumpID = request.id
            if let doc = uiView.document,
               request.pageIndex >= 0,
               request.pageIndex < doc.pageCount,
               let target = doc.page(at: request.pageIndex) {
                uiView.go(to: target)
            }
        }

        applyBackgroundColor(to: uiView)
    }

    private func applyDisplayMode(to view: PDFView, paged: Bool) {
        if paged {
            view.displayMode = .singlePage
            view.displayDirection = .horizontal
            view.usePageViewController(true, withViewOptions: [
                UIPageViewController.OptionsKey.interPageSpacing: 16
            ])
        } else {
            view.usePageViewController(false)
            view.displayMode = .singlePageContinuous
            view.displayDirection = .vertical
        }
    }

    private func applyBackgroundColor(to view: PDFView) {
        if isInverted {
            // Pure white becomes crisp OLED black when inverted
            view.backgroundColor = .white
        } else if isSepia {
            view.backgroundColor = UIColor(red: 0.93, green: 0.89, blue: 0.80, alpha: 1.0)
        } else {
            view.backgroundColor = .secondarySystemBackground
        }
    }

    private func loadIfNeeded(view: PDFView, coordinator: Coordinator) {
        guard coordinator.loadedURL != url else { return }
        coordinator.loadedURL = url
        guard let doc = PDFDocument(url: url) else { return }
        view.document = doc
        view.autoScales = true
        view.minScaleFactor = view.scaleFactorForSizeToFit * 0.85
        view.maxScaleFactor = 4.5

        let count = doc.pageCount
        let initialIdx = min(max(0, currentPageIndex), max(0, count - 1))
        if let initialPage = doc.page(at: initialIdx) {
            view.go(to: initialPage)
        }
        Task { @MainActor in
            coordinator.parent.totalPages = count
            coordinator.parent.currentPageIndex = initialIdx
        }
    }

    @MainActor
    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        var parent: PDFKitRepresentedView
        var loadedURL: URL?
        var appliedPageCurlMode: Bool = true
        var lastJumpID: UUID?
        weak var pdfView: PDFView?
        nonisolated(unsafe) var pageObserver: NSObjectProtocol?

        init(parent: PDFKitRepresentedView) {
            self.parent = parent
        }

        deinit {
            if let obs = pageObserver {
                NotificationCenter.default.removeObserver(obs)
            }
        }

        func attachObservers(to view: PDFView) {
            self.pdfView = view
            if let obs = pageObserver {
                NotificationCenter.default.removeObserver(obs)
            }
            pageObserver = NotificationCenter.default.addObserver(
                forName: Notification.Name.PDFViewPageChanged,
                object: view,
                queue: .main
            ) { [weak self] _ in
                MainActor.assumeIsolated {
                    guard let self,
                          let view = self.pdfView,
                          let doc = view.document,
                          let current = view.currentPage else { return }
                    let idx = doc.index(for: current)
                    if idx != NSNotFound && self.parent.currentPageIndex != idx {
                        self.parent.currentPageIndex = idx
                    }
                }
            }
        }

        @objc func handleSingleTap(_ gesture: UITapGestureRecognizer) {
            parent.onTapCanvas()
        }

        @objc func handleDoubleTap(_ gesture: UITapGestureRecognizer) {
            guard let view = pdfView else { return }
            let fit = view.scaleFactorForSizeToFit
            UIView.animate(withDuration: 0.24) {
                if view.scaleFactor > fit * 1.15 {
                    view.scaleFactor = fit
                } else {
                    view.scaleFactor = min(view.maxScaleFactor, fit * 1.9)
                }
            }
        }

        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
            true
        }
    }
}

struct PDFChapterJumpSheet: View {
    let currentPageOneBased: Int
    let onJumpToPage: (Int) -> Void

    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("Разделы и приложения") {
                    ForEach(PDFBookIndex.extraSections) { item in
                        Button {
                            onJumpToPage(item.pageNumber)
                            dismiss()
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(item.title)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(.primary)
                                    if let ar = item.arabicSubtitle {
                                        Text(ArabicTextHelper.display(ar, showHarakat: store.showHarakat))
                                            .font(store.arabicFont.font(size: 16))
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                Spacer()
                                Text("стр. \(item.pageNumber)")
                                    .font(.caption.weight(.bold).monospacedDigit())
                                    .foregroundStyle(store.palette.accent)
                            }
                        }
                    }
                }

                ForEach(store.stages) { stage in
                    let stageLessons = stage.lessonIDs.compactMap { store.lesson(by: $0) }
                    Section("Этап \(stage.id): \(stage.title)") {
                        ForEach(stageLessons) { lesson in
                            let page = PDFBookIndex.pageNumber(forLessonID: lesson.id)
                            Button {
                                onJumpToPage(page)
                                dismiss()
                            } label: {
                                HStack {
                                    Text("\(lesson.id).")
                                        .font(.caption.weight(.bold).monospacedDigit())
                                        .foregroundStyle(store.palette.accent)
                                        .frame(width: 26, alignment: .leading)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(lesson.title)
                                            .font(.subheadline)
                                            .foregroundStyle(.primary)
                                        Text(ArabicTextHelper.display(lesson.arabicKeyword, showHarakat: store.showHarakat))
                                            .font(store.arabicFont.font(size: 16))
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Text("стр. \(page)")
                                        .font(.caption.weight(.bold).monospacedDigit())
                                        .foregroundStyle(currentPageOneBased == page ? store.palette.secondary : store.palette.accent)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Переход по книге PDF")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Закрыть") { dismiss() }
                }
            }
        }
    }
}

struct ReaderTypographySheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        @Bindable var store = store
        NavigationStack {
            Form {
                Section("Быстрый размер шрифта") {
                    HStack(spacing: 10) {
                        presetButton(title: "Обычный", ar: 28, ru: 18)
                        presetButton(title: "Крупный", ar: 34, ru: 21)
                        presetButton(title: "Макс", ar: 42, ru: 25)
                    }
                    .padding(.vertical, 4)
                }

                Section("Арабский текст") {
                    Picker("Арабский шрифт", selection: $store.arabicFont) {
                        ForEach(ArabicFontChoice.allCases) { f in
                            Text(f.displayName).tag(f)
                        }
                    }

                    VStack(alignment: .leading) {
                        HStack {
                            Text("Размер арабского шрифта")
                            Spacer()
                            Text("\(Int(store.arabicFontSize)) pt").foregroundStyle(.secondary)
                        }
                        Slider(value: $store.arabicFontSize, in: 22...52, step: 1)
                    }

                    Toggle("Показывать огласовки (харакаты)", isOn: $store.showHarakat)

                    Text(ArabicTextHelper.display("اعْلَمْ أَنَّ التَّصْرِيفَ فِي اللُّغَةِ التَّغْيِيرُ", showHarakat: store.showHarakat))
                        .font(store.arabicFont.font(size: CGFloat(store.arabicFontSize)))
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .environment(\.layoutDirection, .rightToLeft)
                        .padding(.vertical, 6)
                }

                Section("Русский текст и интервал") {
                    Picker("Шрифт комментария", selection: $store.russianFont) {
                        ForEach(RussianFontChoice.allCases) { f in
                            Text(f.displayName).tag(f)
                        }
                    }

                    VStack(alignment: .leading) {
                        HStack {
                            Text("Размер русского текста")
                            Spacer()
                            Text("\(Int(store.russianFontSize)) pt").foregroundStyle(.secondary)
                        }
                        Slider(value: $store.russianFontSize, in: 15...30, step: 1)
                    }

                    VStack(alignment: .leading) {
                        HStack {
                            Text("Межстрочный интервал")
                            Spacer()
                            Text("\(Int(store.lineSpacing))").foregroundStyle(.secondary)
                        }
                        Slider(value: $store.lineSpacing, in: 4...16, step: 1)
                    }
                }

                Section("Бумага для чтения") {
                    Picker("Оттенок страницы", selection: $store.readerPaperTheme) {
                        ForEach(ReaderPaperTheme.allCases) { theme in
                            Text(theme.title).tag(theme)
                        }
                    }
                    .pickerStyle(.segmented)
                }
            }
            .navigationTitle("Шрифт и оформление")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Готово") { dismiss() }
                }
            }
        }
    }

    private func presetButton(title: String, ar: Double, ru: Double) -> some View {
        let active = Int(store.arabicFontSize) == Int(ar) && Int(store.russianFontSize) == Int(ru)
        return Button {
            Haptics.tap(store.hapticsEnabled)
            store.arabicFontSize = ar
            store.russianFontSize = ru
        } label: {
            Text(title)
                .font(.subheadline.weight(.bold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 9)
                .foregroundStyle(active ? .white : store.palette.accent)
                .background(active ? store.palette.accent : store.palette.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

struct BookTOCSheet: View {
    @Binding var selectedLessonID: Int
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var onlyBookmarks: Bool = false

    var body: some View {
        NavigationStack {
            List {
                Toggle("Только закладки (\(store.bookmarkedLessonIDs.count))", isOn: $onlyBookmarks)

                ForEach(store.stages) { stage in
                    let stageLessons = stage.lessonIDs.compactMap { store.lesson(by: $0) }
                        .filter { !onlyBookmarks || store.bookmarkedLessonIDs.contains($0.id) }

                    if !stageLessons.isEmpty {
                        Section("Этап \(stage.id): \(stage.title)") {
                            ForEach(stageLessons) { lesson in
                                Button {
                                    selectedLessonID = lesson.id
                                    dismiss()
                                } label: {
                                    HStack {
                                        Text("\(lesson.id).")
                                            .font(.caption.weight(.bold).monospacedDigit())
                                            .foregroundStyle(store.palette.accent)
                                            .frame(width: 26, alignment: .leading)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(lesson.title)
                                                .font(.subheadline.weight(lesson.id == selectedLessonID ? .bold : .regular))
                                                .foregroundStyle(.primary)
                                            Text(ArabicTextHelper.display(lesson.arabicKeyword, showHarakat: store.showHarakat))
                                                .font(store.arabicFont.font(size: 16))
                                                .foregroundStyle(.secondary)
                                        }
                                        Spacer()
                                        if store.bookmarkedLessonIDs.contains(lesson.id) {
                                            Image(systemName: "bookmark.fill")
                                                .font(.caption)
                                                .foregroundStyle(store.palette.secondary)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Оглавление (36 уроков)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Закрыть") { dismiss() }
                }
            }
        }
    }
}

struct BookSearchSheet: View {
    @Binding var selectedLessonID: Int
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var query: String = ""

    private var results: [Lesson] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return store.lessons }
        let strippedQ = ArabicTextHelper.stripHarakat(q).lowercased()
        return store.lessons.filter { lesson in
            let haystack = [
                lesson.title,
                lesson.summary,
                lesson.matnArabic,
                lesson.matnTranslation,
                lesson.arabicKeyword,
                lesson.rules.map(\.title).joined(separator: " "),
                lesson.rules.map(\.body).joined(separator: " "),
                lesson.rules.compactMap(\.note).joined(separator: " ")
            ].joined(separator: " ")
            return haystack.lowercased().contains(q.lowercased()) ||
                   ArabicTextHelper.stripHarakat(haystack).lowercased().contains(strippedQ)
        }
    }

    var body: some View {
        NavigationStack {
            List(results) { lesson in
                Button {
                    selectedLessonID = lesson.id
                    dismiss()
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text("Урок \(lesson.id)")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(store.palette.accent)
                            Spacer()
                            Text(lesson.arabicKeyword)
                                .font(store.arabicFont.font(size: 17, weight: .bold))
                                .foregroundStyle(store.palette.secondary)
                        }
                        Text(lesson.title)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.primary)
                        Text(lesson.summary)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                }
            }
            .searchable(text: $query, prompt: "Поиск по урокам, терминам и арабским корням")
            .navigationTitle("Поиск по Тасрифу")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Закрыть") { dismiss() }
                }
            }
        }
    }
}
