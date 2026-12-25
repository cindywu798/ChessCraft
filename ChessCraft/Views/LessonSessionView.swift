import SwiftUI

public struct LessonSessionView: View {
    @EnvironmentObject private var progress: ProgressStore

    public let lesson: ChessLesson
    public let onClose: () -> Void
    public let onSelectNextLesson: (ChessLesson) -> Void

    @State private var stepIndex: Int = 0
    @State private var position: ChessPosition
    @State private var lastMove: ChessMove?
    @State private var showTeachingArrows: Bool
    @State private var showHint: Bool = false
    @State private var feedbackText: String?
    @State private var feedbackIsSuccess: Bool = false
    @State private var isStepSolved: Bool = false
    @State private var isLessonCompleted: Bool = false
    @State private var isAwaitingReply: Bool = false

    public init(
        lesson: ChessLesson,
        onClose: @escaping () -> Void,
        onSelectNextLesson: @escaping (ChessLesson) -> Void
    ) {
        self.lesson = lesson
        self.onClose = onClose
        self.onSelectNextLesson = onSelectNextLesson
        let firstFEN = lesson.steps.first?.fen ?? ChessPosition.startingFEN
        _position = State(initialValue: ChessPosition(fen: firstFEN) ?? .starting())
        _showTeachingArrows = State(initialValue: lesson.chapter == .pieces || lesson.chapter == .specialRules)
    }

    private var currentStep: LessonStep {
        lesson.steps[min(stepIndex, max(0, lesson.steps.count - 1))]
    }

    private var activeArrows: [BoardArrow] {
        guard !isStepSolved, (showTeachingArrows || showHint) else { return [] }
        return currentStep.arrows.compactMap { $0.toBoardArrow() }
    }

    private var activeHighlights: [SquareHighlight] {
        guard !isStepSolved, (showTeachingArrows || showHint) else { return [] }
        return currentStep.highlights.compactMap { alg in
            Square(algebraic: alg).map { SquareHighlight(square: $0, style: .target) }
        }
    }

    private var nextLesson: ChessLesson? {
        LessonCatalog.allLessons.first(where: { $0.number == lesson.number + 1 })
    }

    public var body: some View {
        GeometryReader { geo in
            let isWide = geo.size.width >= 760
            VStack(spacing: 0) {
                topHeaderBar
                Divider().overlay(AcademyTheme.warmDivider)

                if isWide {
                    HStack(alignment: .top, spacing: 24) {
                        boardColumn(maxSide: min(geo.size.height - 96, geo.size.width * 0.54))
                        ScrollView {
                            coachingPanel
                                .padding(.bottom, 24)
                        }
                        .frame(maxWidth: 440)
                    }
                    .padding(22)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        VStack(spacing: 18) {
                            boardColumn(maxSide: min(geo.size.width - 32, 460))
                            coachingPanel
                        }
                        .padding(16)
                    }
                }
            }
            .background(AcademyTheme.parchment)
        }
        .onChange(of: lesson.id) { _ in
            loadLessonFromStart()
        }
    }

    private var topHeaderBar: some View {
        HStack(spacing: 14) {
            Button(action: onClose) {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 14, weight: .bold))
                    Text("Curriculum")
                        .font(.system(size: 15, weight: .semibold))
                }
                .foregroundColor(AcademyTheme.walnutDark)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(AcademyTheme.cardSurface)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(AcademyTheme.warmDivider, lineWidth: 1))
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 2) {
                Text("Chapter \(lesson.chapter.number) · Lesson \(lesson.number)")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(AcademyTheme.umberSecondary)
                Text(lesson.title)
                    .font(AcademyTheme.serifTitle(19))
                    .foregroundColor(AcademyTheme.espressoInk)
                    .lineLimit(1)
            }

            Spacer()

            // Step Progress Dots
            HStack(spacing: 6) {
                ForEach(0..<lesson.steps.count, id: \.self) { i in
                    Capsule()
                        .fill(
                            i < stepIndex || isLessonCompleted
                                ? AcademyTheme.coachEmerald
                                : (i == stepIndex ? AcademyTheme.brassGold : AcademyTheme.warmDivider)
                        )
                        .frame(width: i == stepIndex ? 24 : 9, height: 9)
                        .animation(.spring(response: 0.3), value: stepIndex)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(AcademyTheme.cardSurface)
            .clipShape(Capsule())
            .overlay(Capsule().stroke(AcademyTheme.warmDivider, lineWidth: 1))
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(AcademyTheme.cardElevated)
    }

    private func boardColumn(maxSide: CGFloat) -> some View {
        VStack(spacing: 12) {
            ChessBoardView(
                position: position,
                orientation: lesson.orientation,
                theme: progress.boardTheme,
                showCoordinates: progress.showCoordinates,
                showLegalMoves: progress.showLegalMoves,
                isInteractive: !isStepSolved && !isAwaitingReply,
                allowedMoverColor: position.activeColor,
                lastMove: lastMove,
                arrows: activeArrows,
                highlights: activeHighlights,
                onMoveSelected: handleUserMove
            )
            .frame(maxWidth: max(260, maxSide), maxHeight: max(260, maxSide))

            HStack(spacing: 12) {
                Label(
                    position.activeColor == .white ? "White to Move" : "Black to Move",
                    systemImage: position.activeColor == .white ? "circle" : "circle.fill"
                )
                .font(.caption.weight(.semibold))
                .foregroundColor(AcademyTheme.umberSecondary)

                Spacer()

                Button {
                    showTeachingArrows.toggle()
                } label: {
                    Label(
                        showTeachingArrows ? "Arrows On" : "Arrows Off",
                        systemImage: showTeachingArrows ? "arrow.up.right.circle.fill" : "arrow.up.right.circle"
                    )
                    .font(.caption.weight(.semibold))
                    .foregroundColor(showTeachingArrows ? AcademyTheme.coachEmerald : AcademyTheme.umberSecondary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(AcademyTheme.cardSurface)
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(AcademyTheme.warmDivider, lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
            .frame(maxWidth: max(260, maxSide))
        }
        .frame(maxWidth: .infinity)
    }

    private var coachingPanel: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Coach Arthur Overview Card
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 12) {
                    CoachAvatarBadge(size: 42)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Coach Arthur")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(AcademyTheme.espressoInk)
                        Text("Step \(stepIndex + 1) of \(lesson.steps.count) · \(lesson.subtitle)")
                            .font(.caption)
                            .foregroundColor(AcademyTheme.umberSecondary)
                    }
                    Spacer()
                }

                if stepIndex == 0 && !isStepSolved {
                    Text(lesson.intro)
                        .font(.subheadline)
                        .foregroundColor(AcademyTheme.umberSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Divider().overlay(AcademyTheme.warmDivider)
                }

                Text(currentStep.prompt)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(AcademyTheme.espressoInk)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .academyCard()

            // Live Feedback Banner
            if let feedback = feedbackText {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: feedbackIsSuccess ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                        .font(.system(size: 18))
                        .foregroundColor(feedbackIsSuccess ? AcademyTheme.coachEmerald : AcademyTheme.dangerCrimson)
                        .padding(.top, 1)

                    Text(feedback)
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(AcademyTheme.espressoInk)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(feedbackIsSuccess ? AcademyTheme.coachEmeraldSoft : AcademyTheme.dangerSoft)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(
                            feedbackIsSuccess ? AcademyTheme.coachEmerald.opacity(0.35) : AcademyTheme.dangerCrimson.opacity(0.35),
                            lineWidth: 1
                        )
                )
            }

            // Hint Card
            if showHint && !isStepSolved {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "lightbulb.fill")
                        .foregroundColor(AcademyTheme.brassGold)
                        .padding(.top, 2)
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Coach Hint")
                            .font(.caption.weight(.bold))
                            .foregroundColor(AcademyTheme.walnutMedium)
                        Text(currentStep.hint)
                            .font(.subheadline)
                            .foregroundColor(AcademyTheme.espressoInk)
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AcademyTheme.brassSoft.opacity(0.65))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }

            // Action Buttons
            if isLessonCompleted {
                lessonCompleteCard
            } else if isStepSolved {
                Button {
                    advanceToNextStep()
                } label: {
                    HStack {
                        Text(stepIndex + 1 < lesson.steps.count ? "Continue to Step \(stepIndex + 2)" : "Finish Lesson")
                        Spacer()
                        Image(systemName: "arrow.right")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(PrimaryWoodButtonStyle(tint: AcademyTheme.coachEmerald))
            } else {
                HStack(spacing: 12) {
                    Button {
                        showHint = true
                        HapticsManager.light(enabled: progress.hapticsEnabled)
                    } label: {
                        Label("Hint & Arrow", systemImage: "lightbulb")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(SecondaryParchmentButtonStyle())

                    Button {
                        resetCurrentStep()
                    } label: {
                        Label("Reset", systemImage: "arrow.counterclockwise")
                    }
                    .buttonStyle(SecondaryParchmentButtonStyle())
                }
            }

            // Key Principle Takeaway Card
            VStack(alignment: .leading, spacing: 8) {
                Label("Key Principle", systemImage: "bookmark.fill")
                    .font(.caption.weight(.bold))
                    .foregroundColor(AcademyTheme.brassGold)
                Text(lesson.keyPrinciple)
                    .font(.subheadline)
                    .foregroundColor(AcademyTheme.espressoInk)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .academyCard(padding: 14, cornerRadius: 14)
        }
    }

    private var lessonCompleteCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: "rosette")
                    .font(.system(size: 28))
                    .foregroundColor(AcademyTheme.brassGold)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Lesson Mastered! +60 XP")
                        .font(AcademyTheme.serifTitle(18))
                        .foregroundColor(AcademyTheme.espressoInk)
                    Text("You completed all \(lesson.steps.count) interactive drills.")
                        .font(.caption)
                        .foregroundColor(AcademyTheme.umberSecondary)
                }
            }

            HStack(spacing: 10) {
                if let next = nextLesson {
                    Button {
                        onSelectNextLesson(next)
                    } label: {
                        HStack {
                            Text("Next: \(next.title)")
                                .lineLimit(1)
                            Spacer()
                            Image(systemName: "arrow.right")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PrimaryWoodButtonStyle(tint: AcademyTheme.coachEmerald))
                } else {
                    Button(action: onClose) {
                        Text("Back to Academy")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PrimaryWoodButtonStyle(tint: AcademyTheme.coachEmerald))
                }

                Button {
                    loadLessonFromStart()
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                }
                .buttonStyle(SecondaryParchmentButtonStyle())
            }
        }
        .academyCard()
    }

    // MARK: - Move Handling

    private func handleUserMove(_ move: ChessMove) {
        let uci = move.uci
        let expected = currentStep.expectedMoves.map { $0.lowercased() }
        let matched = expected.contains(uci) || (move.promotion == .queen && expected.contains(String(uci.prefix(4))))

        if matched {
            let captured = position.piece(at: move.to) != nil || move.isEnPassant
            let nextPos = position.applying(move)
            position = nextPos
            lastMove = move
            feedbackIsSuccess = true
            feedbackText = currentStep.successMessage

            if nextPos.isInCheck(nextPos.activeColor) {
                SoundEngine.shared.play(.check, enabled: progress.soundEnabled)
            } else if move.isCastling {
                SoundEngine.shared.play(.castle, enabled: progress.soundEnabled)
            } else if captured {
                SoundEngine.shared.play(.capture, enabled: progress.soundEnabled)
            } else {
                SoundEngine.shared.play(.move, enabled: progress.soundEnabled)
            }
            HapticsManager.success(enabled: progress.hapticsEnabled)

            if let replyUCI = currentStep.opponentReply,
               let replyMove = nextPos.move(fromUCI: replyUCI) {
                isAwaitingReply = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
                    position = position.applying(replyMove)
                    lastMove = replyMove
                    SoundEngine.shared.play(.move, enabled: progress.soundEnabled)
                    isAwaitingReply = false
                    completeStep()
                }
            } else {
                completeStep()
            }
        } else {
            SoundEngine.shared.play(.error, enabled: progress.soundEnabled)
            HapticsManager.warning(enabled: progress.hapticsEnabled)
            feedbackIsSuccess = false
            let sanPlayed = position.san(for: move)
            feedbackText = "\(sanPlayed) isn't the coached move here. Try again, or tap Hint & Arrow for guidance!"
        }
    }

    private func completeStep() {
        isStepSolved = true
        if stepIndex + 1 >= lesson.steps.count {
            isLessonCompleted = true
            progress.markLessonCompleted(lesson.id)
            SoundEngine.shared.play(.success, enabled: progress.soundEnabled)
        }
    }

    private func advanceToNextStep() {
        if stepIndex + 1 < lesson.steps.count {
            stepIndex += 1
            loadCurrentStep()
        } else {
            isLessonCompleted = true
            progress.markLessonCompleted(lesson.id)
        }
    }

    private func resetCurrentStep() {
        loadCurrentStep()
    }

    private func loadCurrentStep() {
        let step = currentStep
        position = ChessPosition(fen: step.fen) ?? .starting()
        lastMove = nil
        showHint = false
        feedbackText = nil
        isStepSolved = false
        isAwaitingReply = false
    }

    private func loadLessonFromStart() {
        stepIndex = 0
        isLessonCompleted = false
        showTeachingArrows = (lesson.chapter == .pieces || lesson.chapter == .specialRules)
        loadCurrentStep()
    }
}
