import SwiftUI

public struct PuzzlesTabView: View {
    @EnvironmentObject private var progress: ProgressStore

    @State private var selectedCategory: PuzzleCategory? = nil
    @State private var currentPuzzle: ChessPuzzle = PuzzleCatalog.allPuzzles[0]
    @State private var position: ChessPosition = ChessPosition(fen: PuzzleCatalog.allPuzzles[0].fen) ?? .starting()
    @State private var plyIndex: Int = 0
    @State private var lastMove: ChessMove?
    @State private var hintStage: Int = 0 // 0 = none, 1 = text + piece highlight, 2 = exact arrow
    @State private var usedHintInPuzzle: Bool = false
    @State private var statusMessage: String?
    @State private var statusIsSuccess: Bool = false
    @State private var isSolved: Bool = false
    @State private var isAnimatingReply: Bool = false
    @State private var showPuzzlePickerSheet: Bool = false

    public init() {}

    private var filteredPuzzles: [ChessPuzzle] {
        if let cat = selectedCategory {
            return PuzzleCatalog.puzzles(in: cat)
        }
        return PuzzleCatalog.allPuzzles
    }

    private var expectedCurrentUCI: String? {
        guard plyIndex < currentPuzzle.solutionLine.count else { return nil }
        return currentPuzzle.solutionLine[plyIndex]
    }

    private var hintArrows: [BoardArrow] {
        guard hintStage >= 2, !isSolved, let uci = expectedCurrentUCI,
              let arrow = BoardArrow(uci: uci, style: .coachGreen) else { return [] }
        return [arrow]
    }

    private var hintHighlights: [SquareHighlight] {
        guard hintStage >= 1, !isSolved, let uci = expectedCurrentUCI,
              let fromSq = Square(algebraic: String(uci.prefix(2))) else { return [] }
        return [SquareHighlight(square: fromSq, style: .target)]
    }

    public var body: some View {
        GeometryReader { geo in
            let isWide = geo.size.width >= 760
            VStack(spacing: 0) {
                topBar(isWide: isWide)
                categoryFilterBar
                Divider().overlay(AcademyTheme.warmDivider)

                if isWide {
                    HStack(alignment: .top, spacing: 24) {
                        boardSection(maxSide: min(geo.size.height - 150, geo.size.width * 0.54))
                        ScrollView {
                            puzzleCoachPanel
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
                            puzzleCoachPanel
                        }
                        .padding(16)
                    }
                }
            }
            .background(AcademyTheme.parchment)
        }
        .sheet(isPresented: $showPuzzlePickerSheet) {
            puzzlePickerSheet
        }
    }

    private func topBar(isWide: Bool) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Tactical Puzzles")
                    .font(AcademyTheme.serifTitle(isWide ? 24 : 20))
                    .foregroundColor(AcademyTheme.espressoInk)
                Text("Sharpen your eye for checkmates, forks, pins, and discoveries.")
                    .font(.caption)
                    .foregroundColor(AcademyTheme.umberSecondary)
                    .lineLimit(1)
            }

            Spacer()

            HStack(spacing: 10) {
                statPill(icon: "chart.line.uptrend.xyaxis", label: "Rating", value: "\(progress.data.tacticalRating)", tint: AcademyTheme.walnutDark)
                statPill(icon: "flame.fill", label: "Streak", value: "\(progress.data.currentPuzzleStreak)", tint: AcademyTheme.brassGold)
                if isWide {
                    Button {
                        loadPuzzle(PuzzleCatalog.dailyPuzzle())
                    } label: {
                        Label("Daily Puzzle", systemImage: "sun.max.fill")
                            .font(.caption.weight(.bold))
                            .foregroundColor(AcademyTheme.walnutDark)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(AcademyTheme.brassSoft)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 14)
        .padding(.bottom, 10)
        .background(AcademyTheme.cardElevated)
    }

    private func statPill(icon: String, label: String, value: String, tint: Color) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption.weight(.bold))
                .foregroundColor(tint)
            Text(value)
                .font(.subheadline.weight(.bold))
                .foregroundColor(AcademyTheme.espressoInk)
        }
        .padding(.horizontal, 11)
        .padding(.vertical, 6)
        .background(AcademyTheme.cardSurface)
        .clipShape(Capsule())
        .overlay(Capsule().stroke(AcademyTheme.warmDivider, lineWidth: 1))
    }

    private var categoryFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                filterChip(title: "All (\(PuzzleCatalog.allPuzzles.count))", isSelected: selectedCategory == nil) {
                    selectedCategory = nil
                }
                ForEach(PuzzleCategory.allCases) { cat in
                    let total = PuzzleCatalog.puzzles(in: cat).count
                    let solved = PuzzleCatalog.puzzles(in: cat).filter { progress.isPuzzleSolved($0.id) }.count
                    filterChip(title: "\(cat.title) \(solved)/\(total)", isSelected: selectedCategory == cat) {
                        selectedCategory = cat
                        if let first = PuzzleCatalog.puzzles(in: cat).first(where: { !progress.isPuzzleSolved($0.id) })
                            ?? PuzzleCatalog.puzzles(in: cat).first {
                            loadPuzzle(first)
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
        }
        .background(AcademyTheme.cardElevated)
    }

    private func filterChip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundColor(isSelected ? .white : AcademyTheme.espressoInk)
                .padding(.horizontal, 13)
                .padding(.vertical, 7)
                .background(isSelected ? AcademyTheme.walnutDark : AcademyTheme.cardSurface)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(isSelected ? AcademyTheme.walnutDark : AcademyTheme.warmDivider, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func boardSection(maxSide: CGFloat) -> some View {
        VStack(spacing: 12) {
            ChessBoardView(
                position: position,
                orientation: currentPuzzle.orientation,
                theme: progress.boardTheme,
                showCoordinates: progress.showCoordinates,
                showLegalMoves: progress.showLegalMoves,
                isInteractive: !isSolved && !isAnimatingReply,
                allowedMoverColor: currentPuzzle.orientation,
                lastMove: lastMove,
                arrows: hintArrows,
                highlights: hintHighlights,
                onMoveSelected: handlePuzzleMove
            )
            .frame(maxWidth: max(260, maxSide), maxHeight: max(260, maxSide))

            HStack {
                Label(
                    currentPuzzle.orientation == .white ? "Find the best move for White" : "Find the best move for Black",
                    systemImage: currentPuzzle.orientation == .white ? "circle" : "circle.fill"
                )
                .font(.caption.weight(.semibold))
                .foregroundColor(AcademyTheme.umberSecondary)

                Spacer()

                Button {
                    showPuzzlePickerSheet = true
                } label: {
                    Label("Browse All \(filteredPuzzles.count)", systemImage: "list.bullet")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(AcademyTheme.walnutDark)
                        .padding(.horizontal, 11)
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

    private var puzzleCoachPanel: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("#\(currentPuzzle.number) · \(currentPuzzle.category.title)")
                        .font(.caption.weight(.bold))
                        .foregroundColor(AcademyTheme.brassGold)
                    Spacer()
                    Text("Elo \(currentPuzzle.rating)")
                        .font(.caption.weight(.bold))
                        .foregroundColor(AcademyTheme.umberSecondary)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(AcademyTheme.cardElevated)
                        .clipShape(Capsule())
                    if progress.isPuzzleSolved(currentPuzzle.id) {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundColor(AcademyTheme.coachEmerald)
                    }
                }

                Text(currentPuzzle.title)
                    .font(AcademyTheme.serifTitle(22))
                    .foregroundColor(AcademyTheme.espressoInk)

                Text(currentPuzzle.prompt)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(AcademyTheme.umberSecondary)

                if currentPuzzle.solutionLine.count > 1 {
                    let movesNeeded = (currentPuzzle.solutionLine.count + 1) / 2
                    let movesDone = min(movesNeeded, (plyIndex + 1) / 2)
                    Label(
                        "Multi-move tactic: \(movesDone)/\(movesNeeded) moves found",
                        systemImage: "sparkles"
                    )
                    .font(.caption.weight(.semibold))
                    .foregroundColor(AcademyTheme.walnutMedium)
                }
            }
            .academyCard()

            if let msg = statusMessage {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: statusIsSuccess ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .font(.system(size: 18))
                        .foregroundColor(statusIsSuccess ? AcademyTheme.coachEmerald : AcademyTheme.dangerCrimson)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(msg)
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(AcademyTheme.espressoInk)
                        if isSolved {
                            Text(currentPuzzle.explanation)
                                .font(.subheadline)
                                .foregroundColor(AcademyTheme.umberSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(statusIsSuccess ? AcademyTheme.coachEmeraldSoft : AcademyTheme.dangerSoft)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }

            if hintStage >= 1 && !isSolved {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "lightbulb.fill")
                        .foregroundColor(AcademyTheme.brassGold)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(hintStage == 1 ? "Hint 1 — Highlighted Piece" : "Hint 2 — Suggested Move Arrow")
                            .font(.caption.weight(.bold))
                            .foregroundColor(AcademyTheme.walnutMedium)
                        Text(currentPuzzle.hintText)
                            .font(.subheadline)
                            .foregroundColor(AcademyTheme.espressoInk)
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AcademyTheme.brassSoft.opacity(0.68))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }

            // Controls
            if isSolved {
                HStack(spacing: 10) {
                    Button {
                        goToNextPuzzle()
                    } label: {
                        HStack {
                            Text("Next Puzzle")
                            Spacer()
                            Image(systemName: "arrow.right")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PrimaryWoodButtonStyle(tint: AcademyTheme.coachEmerald))

                    Button {
                        loadPuzzle(currentPuzzle)
                    } label: {
                        Image(systemName: "arrow.counterclockwise")
                    }
                    .buttonStyle(SecondaryParchmentButtonStyle())
                }
            } else {
                HStack(spacing: 10) {
                    Button {
                        hintStage = min(2, hintStage + 1)
                        usedHintInPuzzle = true
                        HapticsManager.light(enabled: progress.hapticsEnabled)
                    } label: {
                        Label(
                            hintStage == 0 ? "Hint (Piece)" : "Show Move Arrow",
                            systemImage: hintStage == 0 ? "lightbulb" : "arrow.up.right"
                        )
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(SecondaryParchmentButtonStyle())

                    Button {
                        loadPuzzle(currentPuzzle)
                    } label: {
                        Image(systemName: "arrow.counterclockwise")
                    }
                    .buttonStyle(SecondaryParchmentButtonStyle())

                    Button {
                        goToNextPuzzle()
                    } label: {
                        Image(systemName: "forward.fill")
                    }
                    .buttonStyle(SecondaryParchmentButtonStyle())
                }
            }

            // Motif tag card
            HStack(spacing: 10) {
                Image(systemName: currentPuzzle.category.iconName)
                    .foregroundColor(AcademyTheme.brassGold)
                Text("Tactical Motif:")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(AcademyTheme.umberSecondary)
                Text(isSolved ? currentPuzzle.motifTag : "Solve to reveal motif")
                    .font(.caption.weight(.bold))
                    .foregroundColor(AcademyTheme.espressoInk)
                Spacer()
            }
            .academyCard(padding: 13, cornerRadius: 14)
        }
    }

    private var puzzlePickerSheet: some View {
        NavigationStack {
            List(filteredPuzzles) { puz in
                Button {
                    loadPuzzle(puz)
                    showPuzzlePickerSheet = false
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: progress.isPuzzleSolved(puz.id) ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(progress.isPuzzleSolved(puz.id) ? AcademyTheme.coachEmerald : AcademyTheme.umberSecondary)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("#\(puz.number) · \(puz.title)")
                                .font(.subheadline.weight(.semibold))
                                .foregroundColor(AcademyTheme.espressoInk)
                            Text("\(puz.category.title) · Elo \(puz.rating)")
                                .font(.caption)
                                .foregroundColor(AcademyTheme.umberSecondary)
                        }
                        Spacer()
                        if puz.id == currentPuzzle.id {
                            Text("Active")
                                .font(.caption2.weight(.bold))
                                .foregroundColor(AcademyTheme.brassGold)
                        }
                    }
                }
            }
            .navigationTitle("Select Puzzle")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { showPuzzlePickerSheet = false }
                }
            }
        }
    }

    // MARK: - Logic

    private func handlePuzzleMove(_ move: ChessMove) {
        guard let expected = expectedCurrentUCI else { return }
        let after = position.applying(move)
        // Also accept any alternative immediate checkmate in Mate-in-1 puzzles!
        let isImmediateMate = (currentPuzzle.category == .mateIn1) && after.isInCheck(after.activeColor) && after.legalMoves().isEmpty
        let isExactMatch = move.uci == expected.lowercased()

        if isExactMatch || isImmediateMate {
            let captured = position.piece(at: move.to) != nil || move.isEnPassant
            position = after
            lastMove = move
            hintStage = 0

            if after.isInCheck(after.activeColor) {
                SoundEngine.shared.play(.check, enabled: progress.soundEnabled)
            } else if captured {
                SoundEngine.shared.play(.capture, enabled: progress.soundEnabled)
            } else {
                SoundEngine.shared.play(.move, enabled: progress.soundEnabled)
            }

            plyIndex += 1
            if plyIndex >= currentPuzzle.solutionLine.count || isImmediateMate {
                isSolved = true
                statusIsSuccess = true
                statusMessage = "Puzzle Solved! \(usedHintInPuzzle ? "+20 XP" : "+40 XP")"
                progress.recordPuzzleSolved(currentPuzzle, usedHint: usedHintInPuzzle)
                SoundEngine.shared.play(.success, enabled: progress.soundEnabled)
                HapticsManager.success(enabled: progress.hapticsEnabled)
            } else {
                statusIsSuccess = true
                statusMessage = "Great move! Opponent responds..."
                isAnimatingReply = true
                let replyUCI = currentPuzzle.solutionLine[plyIndex]
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.52) {
                    if let replyMove = position.move(fromUCI: replyUCI) {
                        position = position.applying(replyMove)
                        lastMove = replyMove
                        plyIndex += 1
                        SoundEngine.shared.play(.move, enabled: progress.soundEnabled)
                    }
                    isAnimatingReply = false
                    statusMessage = "Now find the finishing blow!"
                }
            }
        } else {
            SoundEngine.shared.play(.error, enabled: progress.soundEnabled)
            HapticsManager.warning(enabled: progress.hapticsEnabled)
            progress.recordPuzzleMistake()
            statusIsSuccess = false
            let san = position.san(for: move)
            statusMessage = "\(san) isn't the strongest tactic here. Look closely at checks, captures, and threats!"
        }
    }

    private func loadPuzzle(_ puzzle: ChessPuzzle) {
        currentPuzzle = puzzle
        position = ChessPosition(fen: puzzle.fen) ?? .starting()
        plyIndex = 0
        lastMove = nil
        hintStage = 0
        usedHintInPuzzle = false
        statusMessage = nil
        isSolved = false
        isAnimatingReply = false
    }

    private func goToNextPuzzle() {
        let list = filteredPuzzles
        guard !list.isEmpty else { return }
        if let idx = list.firstIndex(where: { $0.id == currentPuzzle.id }) {
            let next = list[(idx + 1) % list.count]
            loadPuzzle(next)
        } else {
            loadPuzzle(list[0])
        }
    }
}
