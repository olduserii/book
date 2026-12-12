import SwiftUI

struct SettingsProfileView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.colorScheme) private var scheme

    @State private var showResetConfirm: Bool = false

    var body: some View {
        @Bindable var store = store
        let palette = store.palette
        let rank = store.rankInfo()

        NavigationStack {
            ZStack {
                GeometricLatticeBackground(palette: palette)

                ScrollView {
                    VStack(spacing: 20) {
                        // Student Rank Banner
                        VStack(spacing: 12) {
                            ZStack {
                                QuatrefoilShape()
                                    .fill(Color.white.opacity(0.22))
                                    .frame(width: 74, height: 74)
                                Image(systemName: "book.circle.fill")
                                    .font(.system(size: 36))
                                    .foregroundStyle(.white)
                            }
                            Text(ArabicTextHelper.display(rank.arabic, showHarakat: store.showHarakat))
                                .font(store.arabicFont.font(size: 26, weight: .bold))
                                .foregroundStyle(.white)
                            Text(rank.russian)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.white.opacity(0.9))

                            HStack(spacing: 18) {
                                miniStat(value: "\(store.xp)", label: "XP")
                                miniStat(value: "\(store.streakDays)", label: "Дней подряд")
                                miniStat(value: "\(store.completedLessonsCount)/36", label: "Уроки")
                                miniStat(value: "\(store.passedStageExams.count)/6", label: "Зачёты")
                            }
                            .padding(.top, 4)
                        }
                        .padding(22)
                        .frame(maxWidth: .infinity)
                        .background(
                            LinearGradient(colors: [palette.accent, palette.tertiary], startPoint: .topLeading, endPoint: .bottomTrailing),
                            in: RoundedRectangle(cornerRadius: 26, style: .continuous)
                        )

                        // Appearance Mode (Light / Dark / System)
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Режим оформления", systemImage: "circle.lefthalf.filled")
                                .font(.headline.weight(.bold))

                            HStack(spacing: 10) {
                                ForEach(AppearanceMode.allCases) { mode in
                                    let active = store.appearanceMode == mode
                                    Button {
                                        Haptics.tap(store.hapticsEnabled)
                                        store.appearanceMode = mode
                                    } label: {
                                        VStack(spacing: 6) {
                                            Image(systemName: mode.icon)
                                                .font(.title3)
                                            Text(mode.title)
                                                .font(.caption.weight(.bold))
                                        }
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .foregroundStyle(active ? .white : .primary)
                                        .background(active ? palette.accent : palette.background(for: scheme), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        .padding(18)
                        .background(palette.card(for: scheme), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(palette.border(for: scheme), lineWidth: 1))

                        // 5 Color Themes Picker
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Цветовая палитра", systemImage: "paintpalette.fill")
                                .font(.headline.weight(.bold))

                            ForEach(AppThemeID.allCases) { themeID in
                                let p = themeID.palette
                                let selected = store.themeID == themeID
                                Button {
                                    Haptics.tap(store.hapticsEnabled)
                                    store.themeID = themeID
                                } label: {
                                    HStack(spacing: 12) {
                                        HStack(spacing: -6) {
                                            Circle().fill(p.accent).frame(width: 24, height: 24)
                                            Circle().fill(p.secondary).frame(width: 24, height: 24)
                                            Circle().fill(p.tertiary).frame(width: 24, height: 24)
                                        }
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(p.name)
                                                .font(.subheadline.weight(.bold))
                                                .foregroundStyle(.primary)
                                            Text(p.subtitle)
                                                .font(.caption2)
                                                .foregroundStyle(.secondary)
                                        }
                                        Spacer()
                                        Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                                            .foregroundStyle(selected ? p.accent : .secondary)
                                            .font(.title3)
                                    }
                                    .padding(12)
                                    .background(selected ? p.accent.opacity(0.12) : Color.clear, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(18)
                        .background(palette.card(for: scheme), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(palette.border(for: scheme), lineWidth: 1))

                        // Learning Preferences
                        VStack(spacing: 14) {
                            Toggle(isOn: $store.unlockAllLessons) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Свободный доступ ко всем 36 урокам")
                                        .font(.subheadline.weight(.semibold))
                                    Text("Отключает пошаговую блокировку Duolingo")
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                            }

                            Divider()

                            Toggle(isOn: $store.showHarakat) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Показывать огласовки (харакаты)")
                                        .font(.subheadline.weight(.semibold))
                                    Text("Выключите для тренировки беглого чтения")
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                            }

                            Divider()

                            Toggle(isOn: $store.hapticsEnabled) {
                                Text("Тактильный отклик (Haptics)")
                                    .font(.subheadline.weight(.semibold))
                            }
                        }
                        .padding(18)
                        .background(palette.card(for: scheme), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(palette.border(for: scheme), lineWidth: 1))

                        // Reset Progress
                        Button(role: .destructive) {
                            showResetConfirm = true
                        } label: {
                            Label("Сбросить прогресс обучения", systemImage: "trash")
                                .font(.subheadline.weight(.semibold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(palette.danger.opacity(0.12), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }
            }
            .navigationTitle("Профиль и Темы")
            .confirmationDialog("Сбросить весь прогресс, XP и сданные зачёты?", isPresented: $showResetConfirm, titleVisibility: .visible) {
                Button("Сбросить", role: .destructive) {
                    store.resetProgress()
                }
                Button("Отмена", role: .cancel) {}
            }
        }
    }

    private func miniStat(value: String, label: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.subheadline.weight(.heavy).monospacedDigit())
                .foregroundStyle(.white)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.8))
        }
        .frame(maxWidth: .infinity)
    }
}
