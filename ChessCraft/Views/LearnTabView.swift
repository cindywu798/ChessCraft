import SwiftUI

public struct LearnTabView: View {
    @EnvironmentObject private var progress: ProgressStore
    @State private var selectedChapter: LessonChapter = .pieces
    @State private var activeLesson: ChessLesson?

    private var nextRecommendedLesson: ChessLesson {
        LessonCatalog.allLessons.first(where: { !progress.isLessonCompleted($0.id) })
            ?? LessonCatalog.allLessons[0]
    }

    private var completedTotal: Int {
        progress.data.completedLessonIDs.count
    }

    public init() {}

    public var body: some View {
        Group {
            if let lesson = activeLesson {
                LessonSessionView(
                    lesson: lesson,
                    onClose: {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            activeLesson = nil
                        }
                    },
                    onSelectNextLesson: { next in
                        selectedChapter = next.chapter
                        activeLesson = next
                    }
                )
            } else {
                curriculumOverview
            }
        }
    }

    private var curriculumOverview: some View {
        GeometryReader { geo in
            let isWide = geo.size.width >= 760
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    headerAndContinueCard(isWide: isWide)

                    VStack(alignment: .leading, spacing: 14) {
                        Text("Academy Chapters")
                            .font(AcademyTheme.serifTitle(22))
                            .foregroundColor(AcademyTheme.espressoInk)

                        let columns = Array(
                            repeating: GridItem(.flexible(), spacing: 14),
                            count: isWide ? 3 : 2
                        )
                        LazyVGrid(columns: columns, spacing: 14) {
                            ForEach(LessonChapter.allCases) { chapter in
                                chapterCard(chapter)
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Chapter \(selectedChapter.number): \(selectedChapter.title)")
                                    .font(AcademyTheme.serifTitle(22))
                                    .foregroundColor(AcademyTheme.espressoInk)
                                Text(selectedChapter.subtitle)
                                    .font(.subheadline)
                                    .foregroundColor(AcademyTheme.umberSecondary)
                            }
                            Spacer()
                            Text(selectedChapter.levelLabel)
                                .font(.caption.weight(.bold))
                                .foregroundColor(AcademyTheme.walnutMedium)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(AcademyTheme.brassSoft)
                                .clipShape(Capsule())
                        }

                        let lessonCols = Array(
                            repeating: GridItem(.flexible(), spacing: 14),
                            count: isWide ? 2 : 1
                        )
                        LazyVGrid(columns: lessonCols, spacing: 14) {
                            ForEach(LessonCatalog.lessons(in: selectedChapter)) { lesson in
                                lessonRowCard(lesson)
                            }
                        }
                    }
                }
                .padding(isWide ? 28 : 16)
                .frame(maxWidth: 1120)
                .frame(maxWidth: .infinity)
            }
            .background(AcademyTheme.parchment)
        }
    }

    private func headerAndContinueCard(isWide: Bool) -> some View {
        let rec = nextRecommendedLesson
        let total = LessonCatalog.allLessons.count
        let pct = Double(completedTotal) / Double(max(1, total))

        return VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .center, spacing: 14) {
                CoachAvatarBadge(size: isWide ? 56 : 46)
                VStack(alignment: .leading, spacing: 4) {
                    Text("ChessCraft Academy")
                        .font(AcademyTheme.serifTitle(isWide ? 28 : 23))
                        .foregroundColor(.white)
                    Text("Guided lessons from piece basics to winning tactics & endgames.")
                        .font(.subheadline)
                        .foregroundColor(AcademyTheme.brassSoft.opacity(0.92))
                }
                Spacer()
                if isWide {
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("\(completedTotal) / \(total) Lessons")
                            .font(.headline.weight(.bold))
                            .foregroundColor(.white)
                        Text(progress.academyRankTitle)
                            .font(.caption.weight(.semibold))
                            .foregroundColor(AcademyTheme.brassSoft)
                    }
                }
            }

            // Progress track
            VStack(alignment: .leading, spacing: 6) {
                GeometryReader { barGeo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.white.opacity(0.18))
                        Capsule()
                            .fill(AcademyTheme.brassGold)
                            .frame(width: max(10, barGeo.size.width * CGFloat(pct)))
                    }
                }
                .frame(height: 8)
            }

            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(completedTotal == 0 ? "START YOUR JOURNEY" : "UP NEXT WITH COACH ARTHUR")
                        .font(.caption2.weight(.bold))
                        .tracking(1.1)
                        .foregroundColor(AcademyTheme.brassSoft.opacity(0.85))
                    Text("Lesson \(rec.number): \(rec.title)")
                        .font(.headline.weight(.semibold))
                        .foregroundColor(.white)
                }
                Spacer()
                Button {
                    selectedChapter = rec.chapter
                    withAnimation(.easeInOut(duration: 0.2)) {
                        activeLesson = rec
                    }
                } label: {
                    HStack(spacing: 6) {
                        Text(completedTotal == 0 ? "Start Lesson 1" : "Continue")
                        Image(systemName: "arrow.right")
                    }
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(AcademyTheme.walnutDark)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 11)
                    .background(AcademyTheme.brassSoft)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(.plain)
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
        .shadow(color: AcademyTheme.walnutDark.opacity(0.18), radius: 14, x: 0, y: 6)
    }

    private func chapterCard(_ chapter: LessonChapter) -> some View {
        let isSelected = selectedChapter == chapter
        let count = LessonCatalog.lessons(in: chapter).count
        let done = progress.completedCount(in: chapter)

        return Button {
            withAnimation(.easeOut(duration: 0.18)) {
                selectedChapter = chapter
            }
            HapticsManager.light(enabled: progress.hapticsEnabled)
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(isSelected ? AcademyTheme.walnutDark : AcademyTheme.brassSoft)
                            .frame(width: 38, height: 38)
                        Image(systemName: chapter.iconName)
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(isSelected ? AcademyTheme.brassSoft : AcademyTheme.walnutDark)
                    }
                    Spacer()
                    Text("\(done)/\(count)")
                        .font(.caption.weight(.bold))
                        .foregroundColor(done == count ? AcademyTheme.coachEmerald : AcademyTheme.umberSecondary)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(done == count ? AcademyTheme.coachEmeraldSoft : AcademyTheme.cardElevated)
                        .clipShape(Capsule())
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text("Chapter \(chapter.number)")
                        .font(.caption2.weight(.bold))
                        .foregroundColor(AcademyTheme.umberSecondary)
                    Text(chapter.title)
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(AcademyTheme.espressoInk)
                        .lineLimit(1)
                }

                ProgressView(value: Double(done), total: Double(max(1, count)))
                    .tint(done == count ? AcademyTheme.coachEmerald : AcademyTheme.brassGold)
            }
            .padding(14)
            .background(isSelected ? AcademyTheme.cardSurface : AcademyTheme.cardElevated.opacity(0.8))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(isSelected ? AcademyTheme.walnutDark : AcademyTheme.warmDivider, lineWidth: isSelected ? 2 : 1)
            )
            .shadow(color: isSelected ? AcademyTheme.walnutDark.opacity(0.10) : .clear, radius: 8, x: 0, y: 4)
        }
        .buttonStyle(.plain)
    }

    private func lessonRowCard(_ lesson: ChessLesson) -> some View {
        let completed = progress.isLessonCompleted(lesson.id)
        return Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                activeLesson = lesson
            }
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(completed ? AcademyTheme.coachEmerald : AcademyTheme.brassSoft)
                        .frame(width: 42, height: 42)
                    if completed {
                        Image(systemName: "checkmark")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                    } else {
                        Text("\(lesson.number)")
                            .font(.system(size: 15, weight: .bold, design: .serif))
                            .foregroundColor(AcademyTheme.walnutDark)
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(lesson.title)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(AcademyTheme.espressoInk)
                        .multilineTextAlignment(.leading)
                    Text(lesson.subtitle)
                        .font(.caption)
                        .foregroundColor(AcademyTheme.umberSecondary)
                        .lineLimit(1)
                    HStack(spacing: 10) {
                        Label("\(lesson.steps.count) drills", systemImage: "square.grid.2x2")
                        Label("\(lesson.durationMinutes) min", systemImage: "clock")
                    }
                    .font(.caption2.weight(.medium))
                    .foregroundColor(AcademyTheme.umberSecondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(AcademyTheme.umberSecondary)
            }
            .academyCard(padding: 14, cornerRadius: 16)
        }
        .buttonStyle(.plain)
    }
}
