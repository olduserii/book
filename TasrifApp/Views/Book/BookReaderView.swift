import SwiftUI
import PDFKit
import UniformTypeIdentifiers

enum BookReaderMode: String, CaseIterable, Identifiable {
    case combined = "Учебник"
    case matnOnly = "Матн"
    case pdfOriginal = "PDF"

    var id: String { rawValue }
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
    @State private var importError: String? = nil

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
                    Picker("Режим чтения", selection: $mode) {
                        ForEach(BookReaderMode.allCases) { m in
                            Text(m.rawValue).tag(m)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)

                    switch mode {
                    case .combined:
                        textReaderScroll(cardBG: cardBG, ink: ink, matnOnly: false)
                    case .matnOnly:
                        textReaderScroll(cardBG: cardBG, ink: ink, matnOnly: true)
                    case .pdfOriginal:
                        pdfTabBody(palette: palette, cardBG: cardBG)
                    }
                }
            }
            .navigationTitle("Книга «التصريف»")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .topBarLeading) {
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

                ToolbarItemGroup(placement: .topBarTrailing) {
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
            .sheet(isPresented: $showTOC) {
                BookTOCSheet(selectedLessonID: $selectedLessonID)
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
            .onChange(of: selectedLessonID) { _, newValue in
                store.lastReadLessonID = newValue
            }
        }
    }

    private func textReaderScroll(cardBG: Color, ink: Color, matnOnly: Bool) -> some View {
        let palette = store.palette
        let lesson = currentLesson

        return ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header card
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("ГЛАВА / УРОК \(lesson.id) ИЗ 36")
                            .font(.caption2.weight(.bold))
                            .tracking(0.8)
                            .foregroundStyle(palette.accent)
                        Spacer()
                        Text(ArabicTextHelper.display(lesson.arabicKeyword, showHarakat: store.showHarakat))
                            .font(store.arabicFont.font(size: 18, weight: .bold))
                            .foregroundStyle(palette.secondary)
                    }
                    Text(lesson.title)
                        .font(.system(size: CGFloat(store.russianFontSize + 5), weight: .bold, design: store.russianFont.design))
                        .foregroundStyle(ink)
                }

                // Original Matn
                VStack(alignment: .trailing, spacing: 12) {
                    HStack {
                        Text("МАТН «ТАСРИФ АЛЬ-‘ИЗЗИ»")
                            .font(.caption2.weight(.bold))
                            .tracking(0.8)
                            .foregroundStyle(palette.accent)
                        Spacer()
                        Button {
                            store.showHarakat.toggle()
                            Haptics.tap(store.hapticsEnabled)
                        } label: {
                            Text(store.showHarakat ? "Огласовки: ВКЛ" : "Огласовки: ВЫКЛ")
                                .font(.caption2.weight(.bold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(palette.accent.opacity(0.15), in: Capsule())
                                .foregroundStyle(palette.accent)
                        }
                        .buttonStyle(.plain)
                    }

                    Text(ArabicTextHelper.display(lesson.matnArabic, showHarakat: store.showHarakat))
                        .font(store.arabicFont.font(size: CGFloat(store.arabicFontSize)))
                        .lineSpacing(CGFloat(store.lineSpacing + 5))
                        .foregroundStyle(ink)
                        .multilineTextAlignment(.trailing)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .environment(\.layoutDirection, .rightToLeft)
                }
                .padding(20)
                .background(cardBG, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(palette.accent.opacity(0.28), lineWidth: 1.3))

                if !matnOnly {
                    // Translation
                    VStack(alignment: .leading, spacing: 8) {
                        Text("ПЕРЕВОД МАТНА")
                            .font(.caption2.weight(.bold))
                            .tracking(0.8)
                            .foregroundStyle(palette.secondary)
                        Text(ArabicTextHelper.display(lesson.matnTranslation, showHarakat: store.showHarakat))
                            .font(.system(size: CGFloat(store.russianFontSize), design: store.russianFont.design))
                            .lineSpacing(CGFloat(store.lineSpacing))
                            .foregroundStyle(ink)
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(cardBG, in: RoundedRectangle(cornerRadius: 20, style: .continuous))

                    // Course commentary from user's TXT notes
                    Text("Разбор урока (конспект курса)")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(palette.accent)

                    ForEach(lesson.rules) { rule in
                        VStack(alignment: .leading, spacing: 10) {
                            Text(rule.title)
                                .font(.system(size: CGFloat(store.russianFontSize + 1), weight: .bold, design: store.russianFont.design))
                                .foregroundStyle(ink)
                            Text(ArabicTextHelper.display(rule.body, showHarakat: store.showHarakat))
                                .font(.system(size: CGFloat(store.russianFontSize), design: store.russianFont.design))
                                .lineSpacing(CGFloat(store.lineSpacing))
                                .foregroundStyle(ink.opacity(0.92))
                            if let ex = rule.arabicExample {
                                Text(ArabicTextHelper.display(ex, showHarakat: store.showHarakat))
                                    .font(store.arabicFont.font(size: CGFloat(max(20, store.arabicFontSize - 2)), weight: .semibold))
                                    .foregroundStyle(ink)
                                    .multilineTextAlignment(.center)
                                    .frame(maxWidth: .infinity)
                                    .padding(12)
                                    .background(palette.accent.opacity(0.1), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                    .environment(\.layoutDirection, .rightToLeft)
                            }
                        }
                        .padding(18)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(cardBG, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    }

                    ForEach(lesson.tables) { table in
                        MorphTableCardView(table: table)
                    }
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
            .padding(.horizontal, 18)
            .padding(.top, 12)
            .padding(.bottom, 36)
        }
    }

    @ViewBuilder
    private func pdfTabBody(palette: ThemePalette, cardBG: Color) -> some View {
        if let pdfURL = store.resolvedPDFURL() {
            VStack(spacing: 0) {
                HStack {
                    Label("Оригинальная книга PDF", systemImage: "doc.richtext.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(palette.accent)
                    Spacer()
                    Button("Заменить PDF") {
                        showPDFImporter = true
                    }
                    .font(.caption.weight(.bold))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)

                PDFKitRepresentedView(url: pdfURL, invertInDark: store.pdfInvertInDark && scheme == .dark)
                    .ignoresSafeArea(edges: .bottom)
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
}

struct PDFKitRepresentedView: UIViewRepresentable {
    let url: URL
    let invertInDark: Bool

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.autoScales = true
        view.displayMode = .singlePageContinuous
        view.displayDirection = .vertical
        view.usePageViewController(false)
        loadIfNeeded(view: view, coordinator: context.coordinator)
        return view
    }

    func updateUIView(_ uiView: PDFView, context: Context) {
        loadIfNeeded(view: uiView, coordinator: context.coordinator)
        uiView.backgroundColor = invertInDark ? .black : .systemBackground
    }

    private func loadIfNeeded(view: PDFView, coordinator: Coordinator) {
        if coordinator.loadedURL != url {
            view.document = PDFDocument(url: url)
            coordinator.loadedURL = url
        }
    }

    final class Coordinator {
        var loadedURL: URL?
    }
}

struct ReaderTypographySheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        @Bindable var store = store
        NavigationStack {
            Form {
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
                        Slider(value: $store.arabicFontSize, in: 20...42, step: 1)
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
                        Slider(value: $store.russianFontSize, in: 14...24, step: 1)
                    }

                    VStack(alignment: .leading) {
                        HStack {
                            Text("Межстрочный интервал")
                            Spacer()
                            Text("\(Int(store.lineSpacing))").foregroundStyle(.secondary)
                        }
                        Slider(value: $store.lineSpacing, in: 2...14, step: 1)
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
            .navigationTitle("Настройки книги")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Готово") { dismiss() }
                }
            }
        }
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
                                                .font(store.arabicFont.font(size: 14))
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
                lesson.rules.map(\.body).joined(separator: " ")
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
                                .font(store.arabicFont.font(size: 15, weight: .bold))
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
