import SwiftUI

struct CoursePathView: View {
    let onOpenBook: (Int) -> Void

    @Environment(AppStore.self) private var store
    @Environment(\.colorScheme) private var scheme

    @State private var selectedLesson: Lesson? = nil
    @State private var activeExam: QuizSessionConfig? = nil
    @State private var lockedToast: String? = nil

    var body: some View {
        let palette = store.palette
        let activeID = store.currentActiveLessonID()

        NavigationStack {
            ZStack {
                GeometricLatticeBackground(palette: palette)

                ScrollView {
                    LazyVStack(spacing: 26) {
                        hudHeader(palette: palette)

                        ForEach(store.stages) { stage in
                            stageSection(stage: stage, activeLessonID: activeID, palette: palette)
                        }

                        finalExamCard(palette: palette)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 40)
                }

                if let msg = lockedToast {
                    VStack {
                        Spacer()
                        Text(msg)
                            .font(.footnote.weight(.semibold))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .adaptiveGlass(in: Capsule())
                            .padding(.bottom, 20)
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .navigationTitle("التصريف • Курс")
            .navigationBarTitleDisplayMode(.large)
            .fullScreenCover(item: $selectedLesson) { lesson in
                LessonDetailFlowView(lesson: lesson, onOpenBook: onOpenBook)
            }
            .fullScreenCover(item: $activeExam) { exam in
                QuizEngineView(config: exam)
            }
        }
    }

    private func hudHeader(palette: ThemePalette) -> some View {
        HStack(spacing: 12) {
            hudPill(icon: "flame.fill", value: "\(store.streakDays)", label: "Серия", color: palette.secondary)
            hudPill(icon: "bolt.fill", value: "\(store.xp)", label: "XP", color: palette.accent)
            hudPill(icon: "checkmark.seal.fill", value: "\(store.completedLessonsCount)/36", label: "Уроки", color: palette.tertiary)
        }
        .padding(10)
        .adaptiveGlass(in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private func hudPill(icon: String, value: String, label: String, color: Color) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)
            VStack(alignment: .leading, spacing: 1) {
                Text(value)
                    .font(.subheadline.weight(.bold).monospacedDigit())
                Text(label)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func stageSection(stage: Stage, activeLessonID: Int, palette: ThemePalette) -> some View {
        let stageColor = Color(hex: stage.accentHex)
        let stageLessons = stage.lessonIDs.compactMap { store.lesson(by: $0) }
        let completedInStage = stageLessons.filter { store.completedLessons[$0.id] != nil }.count
        let examPassed = store.passedStageExams.contains(stage.id)
        let examUnlocked = store.isStageExamUnlocked(stage.id)

        return VStack(spacing: 18) {
            // Stage Header Banner
            HStack(spacing: 14) {
                ZStack {
                    QuatrefoilShape()
                        .fill(Color.white.opacity(0.22))
                        .frame(width: 56, height: 56)
                    Image(systemName: stage.icon)
                        .font(.title2)
                        .foregroundStyle(.white)
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("ЭТАП \(stage.id)")
                            .font(.caption2.weight(.heavy))
                            .tracking(1)
                            .foregroundStyle(.white.opacity(0.85))
                        Spacer()
                        Text("\(completedInStage)/\(stageLessons.count)")
                            .font(.caption.weight(.bold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color.white.opacity(0.22), in: Capsule())
                            .foregroundStyle(.white)
                    }
                    Text(stage.title)
                        .font(.headline.weight(.bold))
                        .foregroundStyle(.white)
                    Text(ArabicTextHelper.display(stage.arabicTitle, showHarakat: store.showHarakat))
                        .font(store.arabicFont.font(size: 15, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.92))
                }
            }
            .padding(18)
            .background(
                LinearGradient(colors: [stageColor, stageColor.opacity(0.82)], startPoint: .topLeading, endPoint: .bottomTrailing),
                in: RoundedRectangle(cornerRadius: 24, style: .continuous)
            )
            .shadow(color: stageColor.opacity(0.25), radius: 10, y: 5)

            // Winding Duolingo Lesson Nodes
            VStack(spacing: 18) {
                ForEach(Array(stageLessons.enumerated()), id: \.element.id) { idx, lesson in
                    let unlocked = store.isLessonUnlocked(lesson.id)
                    let stars = store.completedLessons[lesson.id]
                    let isCurrent = lesson.id == activeLessonID && unlocked
                    let offsetX = windingOffset(index: idx)

                    lessonNode(
                        lesson: lesson,
                        color: stageColor,
                        unlocked: unlocked,
                        stars: stars,
                        isCurrent: isCurrent
                    )
                    .offset(x: offsetX)
                }

                // Stage Exam Trophy Node
                stageExamNode(
                    stage: stage,
                    color: stageColor,
                    unlocked: examUnlocked,
                    passed: examPassed
                )
            }
            .padding(.vertical, 6)
        }
    }

    private func windingOffset(index: Int) -> CGFloat {
        let pattern: [CGFloat] = [0, 48, 66, 26, -36, -62, -28, 32]
        return pattern[index % pattern.count]
    }

    private func lessonNode(
        lesson: Lesson,
        color: Color,
        unlocked: Bool,
        stars: Int?,
        isCurrent: Bool
    ) -> some View {
        let palette = store.palette

        return Button {
            if unlocked {
                Haptics.medium(store.hapticsEnabled)
                selectedLesson = lesson
            } else {
                showToast("Сначала пройдите предыдущие уроки и зачёт этапа (или включите свободный режим в Профиле).")
            }
        } label: {
            VStack(spacing: 6) {
                ZStack {
                    if isCurrent {
                        Circle()
                            .stroke(color.opacity(0.45), lineWidth: 5)
                            .frame(width: 86, height: 86)
                    }

                    Circle()
                        .fill(
                            unlocked
                            ? (stars != nil ? color : palette.card(for: scheme))
                            : Color.gray.opacity(scheme == .dark ? 0.25 : 0.18)
                        )
                        .frame(width: 72, height: 72)
                        .overlay(
                            Circle()
                                .stroke(unlocked ? color : Color.gray.opacity(0.35), lineWidth: 3.5)
                        )
                        .shadow(color: unlocked ? color.opacity(0.28) : .clear, radius: 8, y: 4)

                    if !unlocked {
                        Image(systemName: "lock.fill")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                    } else if stars != nil {
                        VStack(spacing: 1) {
                            Image(systemName: "checkmark")
                                .font(.title3.weight(.heavy))
                                .foregroundStyle(.white)
                            Text("\(lesson.id)")
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(.white.opacity(0.9))
                        }
                    } else {
                        VStack(spacing: 1) {
                            Text("\(lesson.id)")
                                .font(.title3.weight(.heavy))
                                .foregroundStyle(color)
                            Text("УРОК")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                if let s = stars {
                    HStack(spacing: 2) {
                        ForEach(1...3, id: \.self) { i in
                            Image(systemName: i <= s ? "star.fill" : "star")
                                .font(.system(size: 10))
                                .foregroundStyle(palette.secondary)
                        }
                    }
                }

                VStack(spacing: 1) {
                    Text(ArabicTextHelper.display(lesson.arabicKeyword, showHarakat: store.showHarakat))
                        .font(store.arabicFont.font(size: 15, weight: .bold))
                        .foregroundStyle(unlocked ? .primary : .secondary)
                    Text(lesson.shortTitle)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(palette.card(for: scheme).opacity(0.9), in: Capsule())
            }
        }
        .buttonStyle(.plain)
    }

    private func stageExamNode(stage: Stage, color: Color, unlocked: Bool, passed: Bool) -> some View {
        let palette = store.palette

        return Button {
            if unlocked {
                Haptics.medium(store.hapticsEnabled)
                let qs = Array(CurriculumCatalog.questionsForStage(stage.id).shuffled().prefix(9))
                activeExam = QuizSessionConfig(
                    id: "stage_exam_\(stage.id)_\(UUID().uuidString)",
                    kind: .stageExam(stage.id),
                    title: "Зачёт Этапа \(stage.id)",
                    subtitle: stage.title,
                    passThreshold: 75,
                    questions: qs
                )
            } else {
                showToast("Завершите все уроки этапа \(stage.id), чтобы открыть Зачёт.")
            }
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    QuatrefoilShape()
                        .fill(passed ? palette.success : (unlocked ? color : Color.gray.opacity(0.3)))
                        .frame(width: 54, height: 54)
                    Image(systemName: passed ? "checkmark.seal.fill" : (unlocked ? "trophy.fill" : "lock.fill"))
                        .font(.title3)
                        .foregroundStyle(.white)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(passed ? "ЗАЧЁТ ЭТАПА \(stage.id) СДАН" : "ЗАЧЁТ ЭТАПА \(stage.id)")
                        .font(.caption.weight(.heavy))
                        .foregroundStyle(passed ? palette.success : (unlocked ? color : .secondary))
                    Text("Проверочный экзамен • порог 75% • +120 XP")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
            }
            .padding(14)
            .background(palette.card(for: scheme), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(passed ? palette.success.opacity(0.6) : (unlocked ? color.opacity(0.5) : palette.border(for: scheme)), lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
    }

    private func finalExamCard(palette: ThemePalette) -> some View {
        let allPassed = store.passedStageExams.count == store.stages.count || store.unlockAllLessons
        return Button {
            if allPassed {
                Haptics.medium(store.hapticsEnabled)
                let qs = Array(CurriculumCatalog.allQuestions().shuffled().prefix(20))
                activeExam = QuizSessionConfig(
                    id: "final_exam_\(UUID().uuidString)",
                    kind: .finalExam,
                    title: "Итоговый экзамен по Тасрифу",
                    subtitle: "Все 36 уроков книги «Тасриф аль-‘Иззи»",
                    passThreshold: 80,
                    questions: qs
                )
            } else {
                showToast("Сдайте все 6 зачётов этапов, чтобы открыть Итоговый экзамен!")
            }
        } label: {
            HStack(spacing: 16) {
                ZStack {
                    QuatrefoilShape()
                        .fill(Color.white.opacity(0.22))
                        .frame(width: 60, height: 60)
                    Image(systemName: store.finalExamPassed ? "crown.fill" : "graduationcap.fill")
                        .font(.title2)
                        .foregroundStyle(.white)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(store.finalExamPassed ? "ИТОГОВЫЙ ЭКЗАМЕН СДАН!" : "ФИНАЛЬНЫЙ ЭКЗАМЕН КУРСА")
                        .font(.subheadline.weight(.heavy))
                        .foregroundStyle(.white)
                    Text("20 вопросов по всей книге • +300 XP")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.88))
                }
                Spacer()
                Image(systemName: allPassed ? "play.circle.fill" : "lock.fill")
                    .font(.title2)
                    .foregroundStyle(.white)
            }
            .padding(18)
            .background(
                LinearGradient(colors: [palette.secondary, palette.tertiary], startPoint: .leading, endPoint: .trailing),
                in: RoundedRectangle(cornerRadius: 24, style: .continuous)
            )
        }
        .buttonStyle(.plain)
    }

    private func showToast(_ text: String) {
        Haptics.error(store.hapticsEnabled)
        withAnimation { lockedToast = text }
        Task {
            try? await Task.sleep(for: .seconds(2.8))
            await MainActor.run {
                withAnimation { lockedToast = nil }
            }
        }
    }
}
