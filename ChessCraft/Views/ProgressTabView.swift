import SwiftUI

public struct ProgressTabView: View {
    @EnvironmentObject private var progress: ProgressStore
    @State private var showResetAlert: Bool = false

    public init() {}

    public var body: some View {
        GeometryReader { geo in
            let isWide = geo.size.width >= 760
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    rankHeroCard(isWide: isWide)

                    if isWide {
                        HStack(alignment: .top, spacing: 22) {
                            VStack(spacing: 22) {
                                statsGrid(columnsCount: 2)
                                chapterMasteryCard
                            }
                            VStack(spacing: 22) {
                                boardThemePickerCard
                                preferencesCard
                            }
                        }
                    } else {
                        statsGrid(columnsCount: 2)
                        chapterMasteryCard
                        boardThemePickerCard
                        preferencesCard
                    }

                    badgesSection(isWide: isWide)
                }
                .padding(isWide ? 28 : 16)
                .frame(maxWidth: 1120)
                .frame(maxWidth: .infinity)
            }
            .background(AcademyTheme.parchment)
        }
        .alert("Reset Academy Progress?", isPresented: $showResetAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Reset Everything", role: .destructive) {
                progress.resetAllProgress()
            }
        } message: {
            Text("This clears completed lessons, solved puzzles, tactical rating, and mastered openings on this device.")
        }
    }

    private func rankHeroCard(isWide: Bool) -> some View {
        let xp = progress.data.totalXP
        let nextXP = progress.nextRankXP
        let pct = min(1.0, Double(xp) / Double(max(1, nextXP)))

        return VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(AcademyTheme.brassSoft)
                        .frame(width: 62, height: 62)
                    StauntonPieceView(piece: Piece(color: .white, type: .knight))
                        .frame(width: 48, height: 48)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text("ACADEMY RANK")
                        .font(.caption2.weight(.bold))
                        .tracking(1.2)
                        .foregroundColor(AcademyTheme.brassSoft.opacity(0.85))
                    Text(progress.academyRankTitle)
                        .font(AcademyTheme.serifTitle(isWide ? 28 : 23))
                        .foregroundColor(.white)
                    Text("\(xp) XP · \(progress.data.activeDays.count) active study day\(progress.data.activeDays.count == 1 ? "" : "s")")
                        .font(.caption.weight(.medium))
                        .foregroundColor(AcademyTheme.brassSoft.opacity(0.9))
                }
                Spacer()
            }

            VStack(alignment: .leading, spacing: 5) {
                GeometryReader { barGeo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.white.opacity(0.18))
                        Capsule()
                            .fill(AcademyTheme.brassGold)
                            .frame(width: max(12, barGeo.size.width * CGFloat(pct)))
                    }
                }
                .frame(height: 8)
                HStack {
                    Text("\(xp) XP")
                    Spacer()
                    Text("Next rank at \(nextXP) XP")
                }
                .font(.caption2.weight(.semibold))
                .foregroundColor(AcademyTheme.brassSoft.opacity(0.85))
            }
        }
        .padding(isWide ? 24 : 18)
        .background(
            LinearGradient(
                colors: [AcademyTheme.walnutDark, AcademyTheme.walnutMedium],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(AcademyTheme.brassGold.opacity(0.45), lineWidth: 1.5)
        )
    }

    private func statsGrid(columnsCount: Int) -> some View {
        let cols = Array(repeating: GridItem(.flexible(), spacing: 12), count: columnsCount)
        return LazyVGrid(columns: cols, spacing: 12) {
            metricTile(
                icon: "book.closed.fill",
                title: "Lessons",
                value: "\(progress.data.completedLessonIDs.count)/\(LessonCatalog.allLessons.count)",
                tint: AcademyTheme.coachEmerald
            )
            metricTile(
                icon: "puzzlepiece.fill",
                title: "Puzzles Solved",
                value: "\(progress.data.solvedPuzzleIDs.count)/\(PuzzleCatalog.allPuzzles.count)",
                tint: AcademyTheme.brassGold
            )
            metricTile(
                icon: "chart.line.uptrend.xyaxis",
                title: "Tactical Rating",
                value: "\(progress.data.tacticalRating)",
                tint: AcademyTheme.walnutDark
            )
            metricTile(
                icon: "trophy.fill",
                title: "AI Victories",
                value: "\(progress.totalBotWins)",
                tint: AcademyTheme.hintBlue
            )
        }
    }

    private func metricTile(icon: String, title: String, value: String, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(tint)
            Text(value)
                .font(AcademyTheme.serifTitle(24))
                .foregroundColor(AcademyTheme.espressoInk)
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundColor(AcademyTheme.umberSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .academyCard(padding: 15, cornerRadius: 16)
    }

    private var chapterMasteryCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Curriculum Mastery")
                .font(AcademyTheme.serifTitle(19))
                .foregroundColor(AcademyTheme.espressoInk)

            ForEach(LessonChapter.allCases) { chapter in
                let total = LessonCatalog.lessons(in: chapter).count
                let done = progress.completedCount(in: chapter)
                VStack(alignment: .leading, spacing: 5) {
                    HStack {
                        Label(chapter.title, systemImage: chapter.iconName)
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(AcademyTheme.espressoInk)
                        Spacer()
                        Text("\(done)/\(total)")
                            .font(.caption.monospaced().weight(.bold))
                            .foregroundColor(done == total ? AcademyTheme.coachEmerald : AcademyTheme.umberSecondary)
                    }
                    ProgressView(value: Double(done), total: Double(max(1, total)))
                        .tint(done == total ? AcademyTheme.coachEmerald : AcademyTheme.brassGold)
                }
            }
        }
        .academyCard()
    }

    private var boardThemePickerCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Board Woodcraft")
                .font(AcademyTheme.serifTitle(19))
                .foregroundColor(AcademyTheme.espressoInk)

            ForEach(BoardWoodTheme.allCases) { theme in
                let selected = progress.boardTheme == theme
                Button {
                    progress.boardTheme = theme
                    HapticsManager.light(enabled: progress.hapticsEnabled)
                } label: {
                    HStack(spacing: 14) {
                        // Mini 2x2 board swatch
                        VStack(spacing: 0) {
                            HStack(spacing: 0) {
                                theme.lightSquare
                                theme.darkSquare
                            }
                            HStack(spacing: 0) {
                                theme.darkSquare
                                theme.lightSquare
                            }
                        }
                        .frame(width: 44, height: 44)
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .stroke(theme.frameColor, lineWidth: 3)
                        )

                        VStack(alignment: .leading, spacing: 2) {
                            Text(theme.displayName)
                                .font(.subheadline.weight(.bold))
                                .foregroundColor(AcademyTheme.espressoInk)
                            Text(theme.subtitle)
                                .font(.caption)
                                .foregroundColor(AcademyTheme.umberSecondary)
                        }

                        Spacer()

                        Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                            .font(.title3)
                            .foregroundColor(selected ? AcademyTheme.coachEmerald : AcademyTheme.warmDivider)
                    }
                    .padding(10)
                    .background(selected ? AcademyTheme.brassSoft.opacity(0.45) : AcademyTheme.cardElevated)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .academyCard()
    }

    private var preferencesCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Study Preferences")
                .font(AcademyTheme.serifTitle(19))
                .foregroundColor(AcademyTheme.espressoInk)

            Toggle("Wooden Board Acoustics", isOn: Binding(
                get: { progress.soundEnabled },
                set: { progress.soundEnabled = $0 }
            ))
            Toggle("Tactile Haptics", isOn: Binding(
                get: { progress.hapticsEnabled },
                set: { progress.hapticsEnabled = $0 }
            ))
            Toggle("Show Board Coordinates (a–h, 1–8)", isOn: Binding(
                get: { progress.showCoordinates },
                set: { progress.showCoordinates = $0 }
            ))
            Toggle("Show Legal Move Dots", isOn: Binding(
                get: { progress.showLegalMoves },
                set: { progress.showLegalMoves = $0 }
            ))
            Toggle("Live Evaluation Bar in Play AI", isOn: Binding(
                get: { progress.showEvalBar },
                set: { progress.showEvalBar = $0 }
            ))
            Toggle("Coach Blunder Alerts in Play AI", isOn: Binding(
                get: { progress.coachBlunderAlerts },
                set: { progress.coachBlunderAlerts = $0 }
            ))

            Divider().overlay(AcademyTheme.warmDivider)

            Button(role: .destructive) {
                showResetAlert = true
            } label: {
                Label("Reset Local Progress", systemImage: "trash")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(AcademyTheme.dangerCrimson)
            }
            .buttonStyle(.plain)
            .padding(.top, 4)
        }
        .tint(AcademyTheme.coachEmerald)
        .font(.subheadline)
        .foregroundColor(AcademyTheme.espressoInk)
        .academyCard()
    }

    private func badgesSection(isWide: Bool) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Academy Honors")
                .font(AcademyTheme.serifTitle(22))
                .foregroundColor(AcademyTheme.espressoInk)

            let cols = Array(repeating: GridItem(.flexible(), spacing: 12), count: isWide ? 4 : 2)
            LazyVGrid(columns: cols, spacing: 12) {
                ForEach(progress.badges) { badge in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            ZStack {
                                Circle()
                                    .fill(badge.isUnlocked ? AcademyTheme.brassSoft : AcademyTheme.cardElevated)
                                    .frame(width: 38, height: 38)
                                Image(systemName: badge.iconName)
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(badge.isUnlocked ? AcademyTheme.walnutDark : AcademyTheme.umberSecondary.opacity(0.45))
                            }
                            Spacer()
                            if badge.isUnlocked {
                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundColor(AcademyTheme.coachEmerald)
                            }
                        }

                        Text(badge.title)
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(badge.isUnlocked ? AcademyTheme.espressoInk : AcademyTheme.umberSecondary)
                        Text(badge.description)
                            .font(.caption2)
                            .foregroundColor(AcademyTheme.umberSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .opacity(badge.isUnlocked ? 1.0 : 0.65)
                    .academyCard(padding: 14, cornerRadius: 16)
                }
            }
        }
    }
}
