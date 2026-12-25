import SwiftUI

public enum AcademySection: String, CaseIterable, Identifiable {
    case learn
    case puzzles
    case openings
    case playAI
    case progress

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .learn: return "Learn"
        case .puzzles: return "Puzzles"
        case .openings: return "Openings"
        case .playAI: return "Play AI"
        case .progress: return "Progress"
        }
    }

    public var subtitle: String {
        switch self {
        case .learn: return "30 Guided Lessons"
        case .puzzles: return "36 Tactical Drills"
        case .openings: return "8 Classic Lines"
        case .playAI: return "4 AI Coaches"
        case .progress: return "Rank & Settings"
        }
    }

    public var iconName: String {
        switch self {
        case .learn: return "book.closed.fill"
        case .puzzles: return "puzzlepiece.fill"
        case .openings: return "compass.drawing"
        case .playAI: return "checkerboard.rectangle"
        case .progress: return "rosette"
        }
    }
}

public struct ContentView: View {
    @EnvironmentObject private var progress: ProgressStore
    @State private var selectedSection: AcademySection = .learn

    public init() {}

    public var body: some View {
        GeometryReader { geo in
            if geo.size.width >= 820 {
                // iPad-first Warm Walnut Sidebar + Full-Height Study Canvas
                HStack(spacing: 0) {
                    iPadSidebar(isCompactRail: geo.size.width < 1020)
                    activeSectionView
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .background(AcademyTheme.parchment)
            } else {
                // Compact iPhone / Narrow iPad Slide Over Tab Bar
                TabView(selection: $selectedSection) {
                    LearnTabView()
                        .tabItem { Label(AcademySection.learn.title, systemImage: AcademySection.learn.iconName) }
                        .tag(AcademySection.learn)

                    PuzzlesTabView()
                        .tabItem { Label(AcademySection.puzzles.title, systemImage: AcademySection.puzzles.iconName) }
                        .tag(AcademySection.puzzles)

                    OpeningsTabView()
                        .tabItem { Label(AcademySection.openings.title, systemImage: AcademySection.openings.iconName) }
                        .tag(AcademySection.openings)

                    PlayAITabView()
                        .tabItem { Label(AcademySection.playAI.title, systemImage: AcademySection.playAI.iconName) }
                        .tag(AcademySection.playAI)

                    ProgressTabView()
                        .tabItem { Label(AcademySection.progress.title, systemImage: AcademySection.progress.iconName) }
                        .tag(AcademySection.progress)
                }
                .tint(AcademyTheme.walnutDark)
            }
        }
    }

    @ViewBuilder
    private var activeSectionView: some View {
        switch selectedSection {
        case .learn:
            LearnTabView()
        case .puzzles:
            PuzzlesTabView()
        case .openings:
            OpeningsTabView()
        case .playAI:
            PlayAITabView()
        case .progress:
            ProgressTabView()
        }
    }

    private func iPadSidebar(isCompactRail: Bool) -> some View {
        VStack(alignment: isCompactRail ? .center : .leading, spacing: 0) {
            // Brand Crest
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(AcademyTheme.brassSoft)
                        .frame(width: 42, height: 42)
                    StauntonPieceView(piece: Piece(color: .white, type: .knight))
                        .frame(width: 34, height: 34)
                }
                if !isCompactRail {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("ChessCraft")
                            .font(AcademyTheme.serifTitle(20))
                            .foregroundColor(.white)
                        Text("WOODCRAFT ACADEMY")
                            .font(.system(size: 9, weight: .bold))
                            .tracking(1.3)
                            .foregroundColor(AcademyTheme.brassSoft.opacity(0.8))
                    }
                }
            }
            .padding(.horizontal, isCompactRail ? 10 : 18)
            .padding(.top, 22)
            .padding(.bottom, 24)

            // Navigation Items
            VStack(spacing: 6) {
                ForEach(AcademySection.allCases) { section in
                    let isSelected = selectedSection == section
                    Button {
                        withAnimation(.easeOut(duration: 0.16)) {
                            selectedSection = section
                        }
                        HapticsManager.light(enabled: progress.hapticsEnabled)
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: section.iconName)
                                .font(.system(size: 17, weight: .semibold))
                                .frame(width: 24)
                            if !isCompactRail {
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(section.title)
                                        .font(.system(size: 15, weight: .semibold))
                                    Text(section.subtitle)
                                        .font(.caption2)
                                        .opacity(isSelected ? 0.9 : 0.65)
                                }
                                Spacer()
                            }
                        }
                        .foregroundColor(isSelected ? AcademyTheme.walnutDark : AcademyTheme.brassSoft.opacity(0.92))
                        .padding(.horizontal, isCompactRail ? 12 : 14)
                        .padding(.vertical, 12)
                        .frame(maxWidth: isCompactRail ? 54 : .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 13, style: .continuous)
                                .fill(isSelected ? AcademyTheme.brassSoft : Color.white.opacity(0.001))
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, isCompactRail ? 8 : 12)

            Spacer()

            // Bottom Rank Summary Pill
            if !isCompactRail {
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Image(systemName: "star.fill")
                            .font(.caption)
                            .foregroundColor(AcademyTheme.brassGold)
                        Text(progress.academyRankTitle)
                            .font(.caption.weight(.bold))
                            .foregroundColor(.white)
                    }
                    HStack {
                        Text("\(progress.data.completedLessonIDs.count)/30 Lessons")
                        Spacer()
                        Text("\(progress.data.tacticalRating) Elo")
                    }
                    .font(.caption2.monospaced())
                    .foregroundColor(AcademyTheme.brassSoft.opacity(0.82))
                }
                .padding(12)
                .background(Color.white.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(AcademyTheme.brassGold.opacity(0.3), lineWidth: 1)
                )
                .padding(14)
            }
        }
        .frame(width: isCompactRail ? 82 : 226)
        .frame(maxHeight: .infinity)
        .background(
            LinearGradient(
                colors: [AcademyTheme.walnutDark, Color(red: 0.185, green: 0.114, blue: 0.075)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        )
    }
}
