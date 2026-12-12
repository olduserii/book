import SwiftUI

struct QuizEngineView: View {
    let config: QuizSessionConfig
    var onFinished: ((Int, Bool) -> Void)? = nil

    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme

    @State private var currentIndex: Int = 0
    @State private var selectedOption: Int? = nil
    @State private var hasChecked: Bool = false
    @State private var correctCount: Int = 0
    @State private var isCompleted: Bool = false

    private var currentQuestion: QuizQuestion? {
        guard currentIndex < config.questions.count else { return nil }
        return config.questions[currentIndex]
    }

    private var scorePercent: Int {
        guard !config.questions.isEmpty else { return 100 }
        return Int((Double(correctCount) / Double(config.questions.count)) * 100.0)
    }

    private var passed: Bool {
        scorePercent >= config.passThreshold
    }

    var body: some View {
        let palette = store.palette

        ZStack {
            GeometricLatticeBackground(palette: palette)

            if isCompleted {
                resultView(palette: palette)
            } else if let q = currentQuestion {
                VStack(spacing: 0) {
                    topBar(palette: palette)

                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            questionHeader(q: q, palette: palette)
                            optionsStack(q: q, palette: palette)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 12)
                        .padding(.bottom, 160)
                    }
                }
                .safeAreaInset(edge: .bottom) {
                    bottomActionBar(q: q, palette: palette)
                }
            }
        }
        .interactiveDismissDisabled(currentIndex > 0 && !isCompleted)
    }

    private func topBar(palette: ThemePalette) -> some View {
        VStack(spacing: 10) {
            HStack(spacing: 12) {
                Button {
                    Haptics.tap(store.hapticsEnabled)
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .bold))
                        .frame(width: 36, height: 36)
                        .adaptiveGlass(in: Circle(), interactive: true)
                }
                .buttonStyle(.plain)

                GeometryReader { geo in
                    let progress = Double(currentIndex + (hasChecked ? 1 : 0)) / Double(max(1, config.questions.count))
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.primary.opacity(0.1))
                        Capsule()
                            .fill(LinearGradient(colors: [palette.accent, palette.secondary], startPoint: .leading, endPoint: .trailing))
                            .frame(width: max(10, geo.size.width * progress))
                            .animation(.spring(response: 0.35, dampingFraction: 0.8), value: progress)
                    }
                }
                .frame(height: 10)

                Text("\(currentIndex + 1)/\(config.questions.count)")
                    .font(.caption.weight(.bold).monospacedDigit())
                    .foregroundStyle(.secondary)
            }

            HStack {
                Text(config.title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(palette.accent)
                Spacer()
                Text("Верно: \(correctCount)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
    }

    private func questionHeader(q: QuizQuestion, palette: ThemePalette) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 6) {
                Image(systemName: q.kind == .trueFalse ? "checkmark.shield.fill" : "sparkles")
                    .font(.caption)
                Text(q.kind == .trueFalse ? "ПРОВЕРКА ПРАВИЛА" : "ВОПРОС ПО ТАСРИФУ")
                    .font(.caption2.weight(.bold))
                    .tracking(0.8)
            }
            .foregroundStyle(palette.secondary)

            Text(q.prompt)
                .font(.title3.weight(.bold))
                .fixedSize(horizontal: false, vertical: true)

            if let cue = q.arabicCue {
                HStack {
                    Spacer()
                    Text(ArabicTextHelper.display(cue, showHarakat: store.showHarakat))
                        .font(store.arabicFont.font(size: 30, weight: .bold))
                        .multilineTextAlignment(.center)
                        .environment(\.layoutDirection, .rightToLeft)
                    Spacer()
                }
                .padding(.vertical, 18)
                .padding(.horizontal, 16)
                .background(palette.card(for: scheme), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(palette.accent.opacity(0.3), lineWidth: 1.5)
                )
            }
        }
    }

    private func optionsStack(q: QuizQuestion, palette: ThemePalette) -> some View {
        VStack(spacing: 12) {
            ForEach(Array(q.options.enumerated()), id: \.offset) { idx, option in
                let isSelected = selectedOption == idx
                let isCorrectChoice = idx == q.correctIndex

                let borderColor: Color = {
                    if hasChecked {
                        if isCorrectChoice { return palette.success }
                        if isSelected && !isCorrectChoice { return palette.danger }
                        return palette.border(for: scheme)
                    }
                    return isSelected ? palette.accent : palette.border(for: scheme)
                }()

                let fillColor: Color = {
                    if hasChecked {
                        if isCorrectChoice { return palette.success.opacity(0.14) }
                        if isSelected && !isCorrectChoice { return palette.danger.opacity(0.14) }
                    } else if isSelected {
                        return palette.accent.opacity(0.14)
                    }
                    return palette.card(for: scheme)
                }()

                Button {
                    guard !hasChecked else { return }
                    Haptics.tap(store.hapticsEnabled)
                    selectedOption = idx
                } label: {
                    HStack(spacing: 14) {
                        ZStack {
                            Circle()
                                .stroke(borderColor, lineWidth: 2)
                                .frame(width: 28, height: 28)
                            if hasChecked && isCorrectChoice {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(palette.success)
                                    .font(.title3)
                            } else if hasChecked && isSelected && !isCorrectChoice {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(palette.danger)
                                    .font(.title3)
                            } else if isSelected {
                                Circle()
                                    .fill(palette.accent)
                                    .frame(width: 14, height: 14)
                            } else {
                                Text("\(idx + 1)")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(.secondary)
                            }
                        }

                        let hasArabic = ArabicTextHelper.containsArabic(option)
                        Text(ArabicTextHelper.display(option, showHarakat: store.showHarakat))
                            .font(hasArabic ? store.arabicFont.font(size: 19, weight: .semibold) : .body.weight(.medium))
                            .multilineTextAlignment(.leading)
                            .foregroundStyle(.primary)

                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 15)
                    .background(fillColor, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(borderColor, lineWidth: isSelected || (hasChecked && isCorrectChoice) ? 2 : 1)
                    )
                }
                .buttonStyle(.plain)
                .animation(.easeOut(duration: 0.18), value: selectedOption)
                .animation(.easeOut(duration: 0.2), value: hasChecked)
            }
        }
    }

    private func bottomActionBar(q: QuizQuestion, palette: ThemePalette) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            if hasChecked {
                let isRight = selectedOption == q.correctIndex
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: isRight ? "checkmark.seal.fill" : "exclamationmark.triangle.fill")
                        .font(.title2)
                        .foregroundStyle(isRight ? palette.success : palette.danger)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(isRight ? "Отлично! Верный ответ" : "Разбор ошибки")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(isRight ? palette.success : palette.danger)
                        Text(ArabicTextHelper.display(q.explanation, showHarakat: store.showHarakat))
                            .font(.footnote)
                            .foregroundStyle(.primary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            Button {
                if !hasChecked {
                    guard let chosen = selectedOption else { return }
                    let isRight = chosen == q.correctIndex
                    hasChecked = true
                    if isRight {
                        correctCount += 1
                        Haptics.success(store.hapticsEnabled)
                    } else {
                        Haptics.error(store.hapticsEnabled)
                    }
                    store.recordAnswer(questionID: q.id, isCorrect: isRight)
                } else {
                    advanceOrFinish()
                }
            } label: {
                Text(hasChecked ? (currentIndex + 1 == config.questions.count ? "Завершить" : "Далее") : "Проверить")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        (selectedOption == nil && !hasChecked) ? Color.gray.opacity(0.45) : (hasChecked ? (selectedOption == q.correctIndex ? palette.success : palette.secondary) : palette.accent),
                        in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                    )
            }
            .disabled(selectedOption == nil && !hasChecked)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .adaptiveGlass(in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .padding(.horizontal, 12)
        .padding(.bottom, 6)
    }

    private func advanceOrFinish() {
        Haptics.tap(store.hapticsEnabled)
        if currentIndex + 1 < config.questions.count {
            currentIndex += 1
            selectedOption = nil
            hasChecked = false
        } else {
            finishSession()
        }
    }

    private func finishSession() {
        let baseXP: Int
        switch config.kind {
        case .lesson(let lessonID):
            baseXP = max(15, correctCount * 15)
            store.completeLesson(id: lessonID, scorePercent: scorePercent, earnedXP: baseXP)
        case .stageExam(let stageID):
            baseXP = passed ? 120 : 25
            store.completeStageExam(stageID: stageID, passed: passed, earnedXP: baseXP)
        case .finalExam:
            baseXP = passed ? 300 : 40
            store.completeFinalExam(passed: passed, earnedXP: baseXP)
        case .blitz, .mistakes:
            baseXP = max(10, correctCount * 10)
            store.xp += baseXP
        }
        if passed {
            Haptics.success(store.hapticsEnabled)
        }
        withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
            isCompleted = true
        }
        onFinished?(scorePercent, passed)
    }

    private func resultView(palette: ThemePalette) -> some View {
        VStack(spacing: 24) {
            Spacer()

            ZStack {
                QuatrefoilShape()
                    .fill((passed ? palette.accent : palette.warning).opacity(0.18))
                    .frame(width: 150, height: 150)
                Image(systemName: passed ? "trophy.fill" : "arrow.clockwise.circle.fill")
                    .font(.system(size: 56))
                    .foregroundStyle(passed ? palette.secondary : palette.warning)
            }

            VStack(spacing: 8) {
                Text(passed ? "МашаАллах! Пройдено!" : "Попробуйте ещё раз")
                    .font(.title.weight(.bold))
                Text(passed ? config.title : "Для зачёта нужно набрать минимум \(config.passThreshold)%")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            HStack(spacing: 14) {
                statPill(title: "Точность", value: "\(scorePercent)%", icon: "target", color: palette.accent)
                statPill(title: "Верно", value: "\(correctCount)/\(config.questions.count)", icon: "checkmark.circle.fill", color: palette.success)
                statPill(title: "Награда", value: "+\(earnedDisplayXP) XP", icon: "bolt.fill", color: palette.secondary)
            }
            .padding(.horizontal, 20)

            Spacer()

            Button {
                Haptics.tap(store.hapticsEnabled)
                dismiss()
            } label: {
                Text("Продолжить")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(palette.accent, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
        }
    }

    private var earnedDisplayXP: Int {
        switch config.kind {
        case .lesson: return max(15, correctCount * 15)
        case .stageExam: return passed ? 120 : 25
        case .finalExam: return passed ? 300 : 40
        case .blitz, .mistakes: return max(10, correctCount * 10)
        }
    }

    private func statPill(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .foregroundStyle(color)
                .font(.title3)
            Text(value)
                .font(.headline.weight(.bold))
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(store.palette.card(for: scheme), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(store.palette.border(for: scheme), lineWidth: 1)
        )
    }
}
