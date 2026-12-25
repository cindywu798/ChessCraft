import SwiftUI

public struct OpeningsTabView: View {
    @EnvironmentObject private var progress: ProgressStore

    private enum Mode: String, CaseIterable {
        case study = "Guided Study"
        case drill = "Practice Drill"
    }

    @State private var selectedOpening: ChessOpening = OpeningCatalog.allOpenings[0]
    @State private var mode: Mode = .study
    @State private var currentPly: Int = 0
    @State private var position: ChessPosition = .starting()
    @State private var lastMove: ChessMove?
    @State private var drillFeedback: String?
    @State private var drillFeedbackGood: Bool = true
    @State private var drillCompleted: Bool = false
    @State private var showDrillHint: Bool = false
    @State private var isAwaitingOpponent: Bool = false

    public init() {}

    private var activeArrows: [BoardArrow] {
        if mode == .study {
            guard currentPly > 0, currentPly <= selectedOpening.steps.count else {
                if let first = selectedOpening.steps.first {
                    return first.arrows.compactMap { $0.toBoardArrow() }
                }
                return []
            }
            return selectedOpening.steps[currentPly - 1].arrows.compactMap { $0.toBoardArrow() }
        } else {
            guard showDrillHint, currentPly < selectedOpening.steps.count,
                  let arrow = BoardArrow(uci: selectedOpening.steps[currentPly].uci, style: .coachGreen) else {
                return []
            }
            return [arrow]
        }
    }

    private var currentAnnotation: String {
        if mode == .study {
            if currentPly == 0 {
                return selectedOpening.overview
            }
            let step = selectedOpening.steps[currentPly - 1]
            let moveNum = (step.ply + 1) / 2
            let dots = step.mover == .white ? "." : "..."
            return "\(moveNum)\(dots) \(step.san) — \(step.annotation)"
        } else {
            if drillCompleted {
                return "Line mastered! You recalled every move of the \(selectedOpening.name) from memory."
            }
            if let fb = drillFeedback {
                return fb
            }
            if currentPly < selectedOpening.steps.count {
                let expected = selectedOpening.steps[currentPly]
                if expected.mover == selectedOpening.side {
                    return "Your turn as \(selectedOpening.side.displayName)! Play the next repertoire move for the \(selectedOpening.name)."
                } else {
                    return "Opponent is playing their theoretical reply..."
                }
            }
            return selectedOpening.overview
        }
    }

    public var body: some View {
        GeometryReader { geo in
            let isWide = geo.size.width >= 760
            VStack(spacing: 0) {
                headerBar(isWide: isWide)
                openingStrip
                Divider().overlay(AcademyTheme.warmDivider)

                if isWide {
                    HStack(alignment: .top, spacing: 24) {
                        boardSection(maxSide: min(geo.size.height - 160, geo.size.width * 0.54))
                        ScrollView {
                            openingCoachPanel
                                .padding(.bottom, 24)
                        }
                        .frame(maxWidth: 440)
                    }
                    .padding(22)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        VStack(spacing: 18) {
                            boardSection(maxSide: min(geo.size.width - 32, 460))
                            openingCoachPanel
                        }
                        .padding(16)
                    }
                }
            }
            .background(AcademyTheme.parchment)
        }
    }

    private func headerBar(isWide: Bool) -> some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Opening Explorer")
                    .font(AcademyTheme.serifTitle(isWide ? 24 : 20))
                    .foregroundColor(AcademyTheme.espressoInk)
                Text("Study the ideas behind 8 classical openings, then drill them from memory.")
                    .font(.caption)
                    .foregroundColor(AcademyTheme.umberSecondary)
                    .lineLimit(1)
            }
            Spacer()

            Picker("Mode", selection: $mode) {
                ForEach(Mode.allCases, id: \.self) { m in
                    Text(m.rawValue).tag(m)
                }
            }
            .pickerStyle(.segmented)
            .frame(width: isWide ? 260 : 210)
            .onChange(of: mode) { _ in
                resetOpeningState()
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 14)
        .padding(.bottom, 10)
        .background(AcademyTheme.cardElevated)
    }

    private var openingStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(OpeningCatalog.allOpenings) { opening in
                    let isSelected = opening.id == selectedOpening.id
                    let mastered = progress.isOpeningMastered(opening.id)
                    Button {
                        selectedOpening = opening
                        resetOpeningState()
                    } label: {
                        HStack(spacing: 8) {
                            Circle()
                                .fill(opening.side == .white ? Color.white : AcademyTheme.walnutDark)
                                .frame(width: 12, height: 12)
                                .overlay(Circle().stroke(AcademyTheme.walnutDark.opacity(0.6), lineWidth: 1))
                            Text(opening.name)
                                .font(.caption.weight(.semibold))
                                .foregroundColor(isSelected ? .white : AcademyTheme.espressoInk)
                            Text(opening.ecoCode)
                                .font(.caption2.monospaced())
                                .foregroundColor(isSelected ? AcademyTheme.brassSoft : AcademyTheme.umberSecondary)
                            if mastered {
                                Image(systemName: "checkmark.seal.fill")
                                    .font(.caption)
                                    .foregroundColor(isSelected ? AcademyTheme.brassSoft : AcademyTheme.coachEmerald)
                            }
                        }
                        .padding(.horizontal, 13)
                        .padding(.vertical, 8)
                        .background(isSelected ? AcademyTheme.walnutDark : AcademyTheme.cardSurface)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(isSelected ? AcademyTheme.walnutDark : AcademyTheme.warmDivider, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
        }
        .background(AcademyTheme.cardElevated)
    }

    private func boardSection(maxSide: CGFloat) -> some View {
        VStack(spacing: 12) {
            ChessBoardView(
                position: position,
                orientation: selectedOpening.side,
                theme: progress.boardTheme,
                showCoordinates: progress.showCoordinates,
                showLegalMoves: progress.showLegalMoves,
                isInteractive: mode == .drill && !drillCompleted && !isAwaitingOpponent,
                allowedMoverColor: selectedOpening.side,
                lastMove: lastMove,
                arrows: activeArrows,
                onMoveSelected: handleDrillMove
            )
            .frame(maxWidth: max(260, maxSide), maxHeight: max(260, maxSide))

            // Move sequence chips
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(selectedOpening.steps) { step in
                        let isPlayed = step.ply <= currentPly
                        let isCurrent = step.ply == currentPly
                        let moveNum = (step.ply + 1) / 2
                        let prefix = step.mover == .white ? "\(moveNum). " : ""
                        let label = mode == .drill && !isPlayed ? "\(prefix)?" : "\(prefix)\(step.san)"

                        Button {
                            if mode == .study {
                                jumpToPly(step.ply)
                            }
                        } label: {
                            Text(label)
                                .font(.caption.monospaced().weight(isCurrent ? .bold : .medium))
                                .foregroundColor(isCurrent ? .white : (isPlayed ? AcademyTheme.espressoInk : AcademyTheme.umberSecondary))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(
                                    isCurrent
                                        ? AcademyTheme.walnutDark
                                        : (isPlayed ? AcademyTheme.brassSoft : AcademyTheme.cardSurface)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(AcademyTheme.warmDivider, lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .frame(maxWidth: max(260, maxSide))
        }
        .frame(maxWidth: .infinity)
    }

    private var openingCoachPanel: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Opening Title Card
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("\(selectedOpening.ecoCode) · \(selectedOpening.side.displayName) Repertoire")
                        .font(.caption.weight(.bold))
                        .foregroundColor(AcademyTheme.brassGold)
                    Spacer()
                    Text(selectedOpening.styleTag)
                        .font(.caption.weight(.semibold))
                        .foregroundColor(AcademyTheme.umberSecondary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(AcademyTheme.cardElevated)
                        .clipShape(Capsule())
                }

                Text(selectedOpening.name)
                    .font(AcademyTheme.serifTitle(23))
                    .foregroundColor(AcademyTheme.espressoInk)

                HStack(alignment: .top, spacing: 10) {
                    CoachAvatarBadge(size: 36)
                    Text(currentAnnotation)
                        .font(.subheadline)
                        .foregroundColor(
                            mode == .drill && !drillFeedbackGood
                                ? AcademyTheme.dangerCrimson
                                : AcademyTheme.espressoInk
                        )
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, 4)
            }
            .academyCard()

            // Controls for Study vs Drill
            if mode == .study {
                HStack(spacing: 10) {
                    Button {
                        jumpToPly(0)
                    } label: {
                        Image(systemName: "backward.end.fill")
                    }
                    .buttonStyle(SecondaryParchmentButtonStyle())
                    .disabled(currentPly == 0)

                    Button {
                        jumpToPly(max(0, currentPly - 1))
                    } label: {
                        Label("Back", systemImage: "chevron.left")
                    }
                    .buttonStyle(SecondaryParchmentButtonStyle())
                    .disabled(currentPly == 0)

                    Button {
                        if currentPly < selectedOpening.steps.count {
                            jumpToPly(currentPly + 1)
                        } else {
                            mode = .drill
                            resetOpeningState()
                        }
                    } label: {
                        HStack {
                            Text(currentPly < selectedOpening.steps.count ? "Next Move" : "Start Memory Drill")
                            Spacer()
                            Image(systemName: "chevron.right")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PrimaryWoodButtonStyle(tint: currentPly < selectedOpening.steps.count ? AcademyTheme.walnutDark : AcademyTheme.coachEmerald))
                }
            } else {
                HStack(spacing: 10) {
                    if drillCompleted {
                        Button {
                            resetOpeningState()
                        } label: {
                            Label("Drill Again", systemImage: "arrow.counterclockwise")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(PrimaryWoodButtonStyle(tint: AcademyTheme.coachEmerald))
                    } else {
                        Button {
                            showDrillHint = true
                            HapticsManager.light(enabled: progress.hapticsEnabled)
                        } label: {
                            Label("Show Hint Arrow", systemImage: "lightbulb")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(SecondaryParchmentButtonStyle())

                        Button {
                            resetOpeningState()
                        } label: {
                            Label("Restart", systemImage: "arrow.counterclockwise")
                        }
                        .buttonStyle(SecondaryParchmentButtonStyle())
                    }
                }
            }

            // Key Strategic Ideas
            VStack(alignment: .leading, spacing: 10) {
                Label("Strategic Blueprint", systemImage: "list.star")
                    .font(.caption.weight(.bold))
                    .foregroundColor(AcademyTheme.brassGold)

                ForEach(selectedOpening.keyIdeas, id: \.self) { idea in
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.caption)
                            .foregroundColor(AcademyTheme.coachEmerald)
                            .padding(.top, 3)
                        Text(idea)
                            .font(.subheadline)
                            .foregroundColor(AcademyTheme.espressoInk)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .academyCard(padding: 15, cornerRadius: 16)
        }
    }

    // MARK: - Playback & Drill Logic

    private func resetOpeningState() {
        currentPly = 0
        position = .starting()
        lastMove = nil
        drillFeedback = nil
        drillFeedbackGood = true
        drillCompleted = false
        showDrillHint = false
        isAwaitingOpponent = false

        if mode == .drill {
            triggerOpponentOpeningMoveIfNeeded()
        }
    }

    private func jumpToPly(_ targetPly: Int) {
        let clamped = max(0, min(selectedOpening.steps.count, targetPly))
        var pos = ChessPosition.starting()
        var lm: ChessMove?
        for i in 0..<clamped {
            let uci = selectedOpening.steps[i].uci
            if let m = pos.move(fromUCI: uci) {
                pos = pos.applying(m)
                lm = m
            }
        }
        position = pos
        lastMove = lm
        currentPly = clamped
        SoundEngine.shared.play(.move, enabled: progress.soundEnabled)
    }

    private func triggerOpponentOpeningMoveIfNeeded() {
        guard mode == .drill, currentPly < selectedOpening.steps.count else { return }
        let nextStep = selectedOpening.steps[currentPly]
        if nextStep.mover != selectedOpening.side {
            isAwaitingOpponent = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                guard mode == .drill, currentPly < selectedOpening.steps.count else {
                    isAwaitingOpponent = false
                    return
                }
                let step = selectedOpening.steps[currentPly]
                if let m = position.move(fromUCI: step.uci) {
                    position = position.applying(m)
                    lastMove = m
                    currentPly += 1
                    SoundEngine.shared.play(.move, enabled: progress.soundEnabled)
                }
                isAwaitingOpponent = false
                if currentPly >= selectedOpening.steps.count {
                    finishDrill()
                }
            }
        }
    }

    private func handleDrillMove(_ move: ChessMove) {
        guard mode == .drill, currentPly < selectedOpening.steps.count else { return }
        let expected = selectedOpening.steps[currentPly]
        if move.uci == expected.uci {
            position = position.applying(move)
            lastMove = move
            showDrillHint = false
            drillFeedbackGood = true
            drillFeedback = "\(expected.san)! \(expected.annotation)"
            currentPly += 1
            SoundEngine.shared.play(move.isCastling ? .castle : .move, enabled: progress.soundEnabled)
            HapticsManager.light(enabled: progress.hapticsEnabled)

            if currentPly >= selectedOpening.steps.count {
                finishDrill()
            } else {
                triggerOpponentOpeningMoveIfNeeded()
            }
        } else {
            SoundEngine.shared.play(.error, enabled: progress.soundEnabled)
            HapticsManager.warning(enabled: progress.hapticsEnabled)
            drillFeedbackGood = false
            let san = position.san(for: move)
            drillFeedback = "\(san) leaves the \(selectedOpening.name) line. Try again or tap Show Hint Arrow!"
        }
    }

    private func finishDrill() {
        drillCompleted = true
        drillFeedbackGood = true
        progress.markOpeningMastered(selectedOpening.id)
        SoundEngine.shared.play(.success, enabled: progress.soundEnabled)
        HapticsManager.success(enabled: progress.hapticsEnabled)
    }
}
