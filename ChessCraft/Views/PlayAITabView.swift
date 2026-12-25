import SwiftUI

public struct PlayAITabView: View {
    @EnvironmentObject private var progress: ProgressStore

    @State private var selectedBot: BotProfile = .clara
    @State private var playerColor: PieceColor = .white
    @State private var selectedDrill: EndgameDrill = EndgameDrill.allDrills[0]
    @State private var boardOrientation: PieceColor = .white

    @State private var position: ChessPosition = .starting()
    @State private var historyPositions: [ChessPosition] = [.starting()]
    @State private var moveRecords: [MoveRecord] = []
    @State private var positionCounts: [String: Int] = [ChessPosition.starting().repetitionKey(): 1]
    @State private var lastMove: ChessMove?

    @State private var evalCentipawns: Int = 0
    @State private var isAIThinking: Bool = false
    @State private var coachHint: CoachHint?
    @State private var moveFeedback: MoveFeedback?
    @State private var showThreatWarnings: Bool = false
    @State private var showSetupSheet: Bool = false
    @State private var gameStatus: GameStatus = .playing
    @State private var didRecordVictory: Bool = false
    @State private var aiGenerationToken: UUID = UUID()

    public init() {}

    private var activeArrows: [BoardArrow] {
        var result: [BoardArrow] = []
        if let hint = coachHint {
            result.append(BoardArrow(from: hint.move.from, to: hint.move.to, style: .coachGreen))
        } else if let fb = moveFeedback, let better = fb.betterMove {
            result.append(BoardArrow(from: better.from, to: better.to, style: .hintBlue))
        }
        return result
    }

    private var threatSquares: Set<Square> {
        guard showThreatWarnings, !gameStatus.isTerminal else { return [] }
        return Set(position.hangingSquares(for: playerColor))
    }

    public var body: some View {
        GeometryReader { geo in
            let isWide = geo.size.width >= 780
            VStack(spacing: 0) {
                topBar(isWide: isWide)
                Divider().overlay(AcademyTheme.warmDivider)

                if isWide {
                    HStack(alignment: .top, spacing: 22) {
                        boardArea(maxSide: min(geo.size.height - 160, geo.size.width * 0.54))
                        ScrollView {
                            rightStudioPanel
                                .padding(.bottom, 24)
                        }
                        .frame(maxWidth: 420)
                    }
                    .padding(22)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        VStack(spacing: 16) {
                            boardArea(maxSide: min(geo.size.width - 52, 440))
                            rightStudioPanel
                        }
                        .padding(16)
                    }
                }
            }
            .background(AcademyTheme.parchment)
        }
        .sheet(isPresented: $showSetupSheet) {
            newMatchSheet
        }
    }

    private func topBar(isWide: Bool) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Sparring Studio")
                    .font(AcademyTheme.serifTitle(isWide ? 24 : 20))
                    .foregroundColor(AcademyTheme.espressoInk)
                Text("Playing \(selectedBot.name) (\(selectedBot.elo)) · \(selectedDrill.title)")
                    .font(.caption)
                    .foregroundColor(AcademyTheme.umberSecondary)
                    .lineLimit(1)
            }

            Spacer()

            Button {
                showSetupSheet = true
            } label: {
                Label("New Match", systemImage: "slider.horizontal.3")
                    .font(.caption.weight(.bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(AcademyTheme.walnutDark)
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(AcademyTheme.cardElevated)
    }

    private func boardArea(maxSide: CGFloat) -> some View {
        let clampedSide = max(250, maxSide)
        let captured = position.capturedPiecesFromStandard()
        let topColor = boardOrientation.opposite
        let bottomColor = boardOrientation
        let material = position.materialBalance()

        return VStack(spacing: 10) {
            playerStrip(
                name: topColor == playerColor ? "You (\(topColor.displayName))" : "\(selectedBot.name) (\(selectedBot.elo))",
                isBot: topColor != playerColor,
                isTurn: position.activeColor == topColor && !gameStatus.isTerminal,
                capturedPieces: topColor == .white ? captured.capturedByWhite : captured.capturedByBlack,
                capturedColor: topColor.opposite,
                advantage: topColor == .white ? material : -material
            )
            .frame(maxWidth: clampedSide + (progress.showEvalBar ? 36 : 0))

            HStack(spacing: 10) {
                if progress.showEvalBar {
                    EvaluationBarView(centipawns: evalCentipawns, orientation: boardOrientation)
                        .frame(height: clampedSide)
                }

                ChessBoardView(
                    position: position,
                    orientation: boardOrientation,
                    theme: progress.boardTheme,
                    showCoordinates: progress.showCoordinates,
                    showLegalMoves: progress.showLegalMoves,
                    isInteractive: !isAIThinking && !gameStatus.isTerminal && position.activeColor == playerColor,
                    allowedMoverColor: playerColor,
                    lastMove: lastMove,
                    arrows: activeArrows,
                    threatSquares: threatSquares,
                    onMoveSelected: handlePlayerMove
                )
                .frame(width: clampedSide, height: clampedSide)
            }

            playerStrip(
                name: bottomColor == playerColor ? "You (\(bottomColor.displayName))" : "\(selectedBot.name) (\(selectedBot.elo))",
                isBot: bottomColor != playerColor,
                isTurn: position.activeColor == bottomColor && !gameStatus.isTerminal,
                capturedPieces: bottomColor == .white ? captured.capturedByWhite : captured.capturedByBlack,
                capturedColor: bottomColor.opposite,
                advantage: bottomColor == .white ? material : -material
            )
            .frame(maxWidth: clampedSide + (progress.showEvalBar ? 36 : 0))
        }
        .frame(maxWidth: .infinity)
    }

    private func playerStrip(
        name: String,
        isBot: Bool,
        isTurn: Bool,
        capturedPieces: [PieceType],
        capturedColor: PieceColor,
        advantage: Int
    ) -> some View {
        HStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(isBot ? AcademyTheme.walnutDark : AcademyTheme.brassSoft)
                    .frame(width: 30, height: 30)
                Image(systemName: isBot ? selectedBot.iconName : "person.fill")
                    .font(.caption.weight(.bold))
                    .foregroundColor(isBot ? AcademyTheme.brassSoft : AcademyTheme.walnutDark)
            }

            Text(name)
                .font(.subheadline.weight(.bold))
                .foregroundColor(AcademyTheme.espressoInk)

            if isBot && isAIThinking {
                ProgressView()
                    .scaleEffect(0.75)
            } else if isTurn {
                Circle()
                    .fill(AcademyTheme.coachEmerald)
                    .frame(width: 8, height: 8)
            }

            Spacer()

            if selectedDrill.id == "standard" {
                HStack(spacing: -4) {
                    ForEach(Array(capturedPieces.prefix(8).enumerated()), id: \.offset) { _, pt in
                        StauntonPieceView(piece: Piece(color: capturedColor, type: pt))
                            .frame(width: 18, height: 18)
                    }
                }
                if advantage > 0 {
                    Text("+\(advantage)")
                        .font(.caption.monospaced().weight(.bold))
                        .foregroundColor(AcademyTheme.coachEmerald)
                        .padding(.leading, 6)
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(AcademyTheme.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(isTurn ? AcademyTheme.brassGold : AcademyTheme.warmDivider, lineWidth: isTurn ? 1.5 : 1)
        )
    }

    private var rightStudioPanel: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Game Over Banner if finished
            if gameStatus.isTerminal {
                gameOverCard
            }

            // Coach Arthur Live Assistant Card
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 10) {
                    CoachAvatarBadge(size: 38)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Coach Arthur · Live Assistant")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(AcademyTheme.espressoInk)
                        Text(selectedDrill.id == "standard" ? "Tap Coach Hint anytime for the best move & why." : selectedDrill.goalDescription)
                            .font(.caption)
                            .foregroundColor(AcademyTheme.umberSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                if let hint = coachHint {
                    VStack(alignment: .leading, spacing: 4) {
                        Label(hint.headline, systemImage: "sparkles")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(AcademyTheme.coachEmerald)
                        Text(hint.explanation)
                            .font(.subheadline)
                            .foregroundColor(AcademyTheme.espressoInk)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(AcademyTheme.coachEmeraldSoft)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                } else if let fb = moveFeedback {
                    VStack(alignment: .leading, spacing: 6) {
                        Label(fb.quality.rawValue, systemImage: fb.quality == .blunder ? "exclamationmark.triangle.fill" : "info.circle.fill")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(fb.quality == .blunder ? AcademyTheme.dangerCrimson : AcademyTheme.walnutMedium)
                        Text(fb.message)
                            .font(.subheadline)
                            .foregroundColor(AcademyTheme.espressoInk)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(fb.quality == .blunder ? AcademyTheme.dangerSoft : AcademyTheme.brassSoft.opacity(0.65))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }

                // Quick action buttons
                HStack(spacing: 10) {
                    Button {
                        requestCoachHint()
                    } label: {
                        Label("Coach Hint", systemImage: "lightbulb.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PrimaryWoodButtonStyle(tint: AcademyTheme.coachEmerald))
                    .disabled(isAIThinking || gameStatus.isTerminal || position.activeColor != playerColor)

                    Button {
                        undoLastTurn()
                    } label: {
                        Label("Undo", systemImage: "arrow.uturn.backward")
                    }
                    .buttonStyle(SecondaryParchmentButtonStyle())
                    .disabled(historyPositions.count <= 1 || isAIThinking)
                }

                HStack(spacing: 10) {
                    Button {
                        showThreatWarnings.toggle()
                    } label: {
                        Label(
                            showThreatWarnings ? "Threats On" : "Threats Off",
                            systemImage: showThreatWarnings ? "exclamationmark.shield.fill" : "exclamationmark.shield"
                        )
                        .font(.caption.weight(.semibold))
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(SecondaryParchmentButtonStyle())

                    Button {
                        boardOrientation = boardOrientation.opposite
                    } label: {
                        Label("Flip", systemImage: "arrow.up.arrow.down")
                            .font(.caption.weight(.semibold))
                    }
                    .buttonStyle(SecondaryParchmentButtonStyle())

                    Button {
                        startMatch(bot: selectedBot, side: playerColor, drill: selectedDrill)
                    } label: {
                        Image(systemName: "arrow.counterclockwise")
                    }
                    .buttonStyle(SecondaryParchmentButtonStyle())
                }
            }
            .academyCard()

            // Move History Table (SAN)
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Label("Move Notation (SAN)", systemImage: "list.number")
                        .font(.caption.weight(.bold))
                        .foregroundColor(AcademyTheme.brassGold)
                    Spacer()
                    Text("\(moveRecords.count) plies")
                        .font(.caption2.monospaced())
                        .foregroundColor(AcademyTheme.umberSecondary)
                }

                if moveRecords.isEmpty {
                    Text("Make your opening move on the board to begin recording algebraic notation.")
                        .font(.caption)
                        .foregroundColor(AcademyTheme.umberSecondary)
                        .padding(.vertical, 8)
                } else {
                    let paired = stride(from: 0, to: moveRecords.count, by: 2).map { idx in
                        (
                            moveNumber: idx / 2 + 1,
                            white: moveRecords[idx],
                            black: idx + 1 < moveRecords.count ? moveRecords[idx + 1] : nil
                        )
                    }
                    ScrollView {
                        LazyVStack(spacing: 4) {
                            ForEach(paired, id: \.moveNumber) { row in
                                HStack {
                                    Text("\(row.moveNumber).")
                                        .font(.caption.monospaced())
                                        .foregroundColor(AcademyTheme.umberSecondary)
                                        .frame(width: 32, alignment: .leading)
                                    Text(row.white.san)
                                        .font(.subheadline.monospaced().weight(.semibold))
                                        .foregroundColor(AcademyTheme.espressoInk)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                    Text(row.black?.san ?? "")
                                        .font(.subheadline.monospaced().weight(.semibold))
                                        .foregroundColor(AcademyTheme.espressoInk)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(row.moveNumber % 2 == 0 ? AcademyTheme.cardElevated : Color.clear)
                                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                            }
                        }
                    }
                    .frame(maxHeight: 190)
                }
            }
            .academyCard(padding: 14, cornerRadius: 16)
        }
    }

    private var gameOverCard: some View {
        let playerWon: Bool = {
            if case .checkmate(let winner) = gameStatus { return winner == playerColor }
            return false
        }()

        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: playerWon ? "trophy.fill" : "flag.checkered")
                    .font(.title2)
                    .foregroundColor(playerWon ? AcademyTheme.brassGold : AcademyTheme.walnutMedium)
                VStack(alignment: .leading, spacing: 2) {
                    Text(gameStatus.title)
                        .font(AcademyTheme.serifTitle(18))
                        .foregroundColor(AcademyTheme.espressoInk)
                    Text(playerWon ? "Victory recorded! Great focus and technique." : "Good practice — try a rematch or switch opponents!")
                        .font(.caption)
                        .foregroundColor(AcademyTheme.umberSecondary)
                }
            }

            HStack(spacing: 10) {
                Button {
                    startMatch(bot: selectedBot, side: playerColor, drill: selectedDrill)
                } label: {
                    Label("Rematch", systemImage: "arrow.counterclockwise")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(PrimaryWoodButtonStyle(tint: AcademyTheme.coachEmerald))

                Button {
                    showSetupSheet = true
                } label: {
                    Text("Change Setup")
                }
                .buttonStyle(SecondaryParchmentButtonStyle())
            }
        }
        .academyCard()
    }

    private var newMatchSheet: some View {
        NavigationStack {
            Form {
                Section("Choose AI Opponent") {
                    ForEach(BotProfile.allCases) { bot in
                        Button {
                            selectedBot = bot
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: bot.iconName)
                                    .foregroundColor(AcademyTheme.walnutDark)
                                    .frame(width: 26)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(bot.name) · \(bot.elo) Elo")
                                        .font(.subheadline.weight(.bold))
                                        .foregroundColor(AcademyTheme.espressoInk)
                                    Text(bot.tagline)
                                        .font(.caption)
                                        .foregroundColor(AcademyTheme.umberSecondary)
                                }
                                Spacer()
                                if selectedBot == bot {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(AcademyTheme.coachEmerald)
                                }
                            }
                        }
                    }
                }

                Section("Starting Position") {
                    ForEach(EndgameDrill.allDrills) { drill in
                        Button {
                            selectedDrill = drill
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(drill.title)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundColor(AcademyTheme.espressoInk)
                                    Text(drill.subtitle)
                                        .font(.caption)
                                        .foregroundColor(AcademyTheme.umberSecondary)
                                }
                                Spacer()
                                if selectedDrill.id == drill.id {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(AcademyTheme.coachEmerald)
                                }
                            }
                        }
                    }
                }

                if selectedDrill.id == "standard" {
                    Section("Play As") {
                        Picker("Your Side", selection: $playerColor) {
                            Text("White (Moves First)").tag(PieceColor.white)
                            Text("Black").tag(PieceColor.black)
                        }
                        .pickerStyle(.segmented)
                    }
                }

                Section {
                    Button {
                        let side = selectedDrill.id == "standard" ? playerColor : selectedDrill.playerColor
                        startMatch(bot: selectedBot, side: side, drill: selectedDrill)
                        showSetupSheet = false
                    } label: {
                        Text("Start Match")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                    }
                    .listRowBackground(AcademyTheme.walnutDark)
                    .foregroundColor(.white)
                }
            }
            .navigationTitle("Match Setup")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showSetupSheet = false }
                }
            }
        }
    }

    // MARK: - Match Engine Loop

    private func startMatch(bot: BotProfile, side: PieceColor, drill: EndgameDrill) {
        aiGenerationToken = UUID()
        selectedBot = bot
        playerColor = side
        selectedDrill = drill
        boardOrientation = side

        let startPos = ChessPosition(fen: drill.fen) ?? .starting()
        position = startPos
        historyPositions = [startPos]
        moveRecords = []
        positionCounts = [startPos.repetitionKey(): 1]
        lastMove = nil
        coachHint = nil
        moveFeedback = nil
        evalCentipawns = ChessAI.evaluate(startPos)
        gameStatus = startPos.gameStatus(positionCounts: positionCounts)
        didRecordVictory = false
        isAIThinking = false

        if startPos.activeColor != playerColor && !gameStatus.isTerminal {
            triggerAIMove()
        }
    }

    private func handlePlayerMove(_ move: ChessMove) {
        let before = position
        applyMoveOnMain(move)
        let after = position

        if progress.coachBlunderAlerts && !gameStatus.isTerminal {
            Task.detached(priority: .userInitiated) {
                let fb = ChessAI.assessPlayerMove(before: before, played: move, after: after)
                await MainActor.run {
                    if self.position == after {
                        self.moveFeedback = fb
                    }
                }
            }
        }

        if !gameStatus.isTerminal && position.activeColor != playerColor {
            triggerAIMove()
        }
    }

    private func applyMoveOnMain(_ move: ChessMove) {
        let san = position.san(for: move)
        let captured = position.piece(at: move.to)
        let next = position.applying(move)

        position = next
        historyPositions.append(next)
        lastMove = move
        coachHint = nil

        let key = next.repetitionKey()
        positionCounts[key, default: 0] += 1

        moveRecords.append(
            MoveRecord(
                ply: moveRecords.count + 1,
                move: move,
                san: san,
                movedColor: next.activeColor.opposite,
                capturedPiece: captured,
                fenAfter: next.toFEN()
            )
        )

        evalCentipawns = ChessAI.evaluate(next)
        gameStatus = next.gameStatus(positionCounts: positionCounts)

        if case .checkmate(let winner) = gameStatus {
            SoundEngine.shared.play(.success, enabled: progress.soundEnabled)
            HapticsManager.success(enabled: progress.hapticsEnabled)
            if winner == playerColor && !didRecordVictory {
                didRecordVictory = true
                progress.recordBotWin(selectedBot)
            }
        } else if next.isInCheck(next.activeColor) {
            SoundEngine.shared.play(.check, enabled: progress.soundEnabled)
        } else if move.isCastling {
            SoundEngine.shared.play(.castle, enabled: progress.soundEnabled)
        } else if captured != nil || move.isEnPassant {
            SoundEngine.shared.play(.capture, enabled: progress.soundEnabled)
        } else {
            SoundEngine.shared.play(.move, enabled: progress.soundEnabled)
        }
    }

    private func triggerAIMove() {
        let token = UUID()
        aiGenerationToken = token
        isAIThinking = true
        let snapshot = position
        let counts = positionCounts
        let bot = selectedBot

        Task.detached(priority: .userInitiated) {
            try? await Task.sleep(nanoseconds: 340_000_000)
            let chosen = ChessAI.bestMove(for: snapshot, profile: bot, positionCounts: counts)
            await MainActor.run {
                guard self.aiGenerationToken == token else { return }
                self.isAIThinking = false
                if let aiMove = chosen, !self.gameStatus.isTerminal {
                    self.applyMoveOnMain(aiMove)
                }
            }
        }
    }

    private func requestCoachHint() {
        let snapshot = position
        Task.detached(priority: .userInitiated) {
            let hint = ChessAI.coachHint(for: snapshot)
            await MainActor.run {
                if self.position == snapshot {
                    self.coachHint = hint
                    if let eval = hint?.evalCentipawns {
                        self.evalCentipawns = eval
                    }
                    HapticsManager.light(enabled: self.progress.hapticsEnabled)
                }
            }
        }
    }

    private func undoLastTurn() {
        aiGenerationToken = UUID()
        isAIThinking = false
        coachHint = nil
        moveFeedback = nil

        // Pop back to player's turn (usually 2 plies, or 1 if player just moved into terminal state)
        var popCount = 1
        if position.activeColor == playerColor && historyPositions.count >= 3 {
            popCount = 2
        }

        for _ in 0..<popCount where historyPositions.count > 1 {
            if let removed = historyPositions.popLast() {
                let k = removed.repetitionKey()
                positionCounts[k] = max(0, (positionCounts[k] ?? 1) - 1)
            }
            if !moveRecords.isEmpty {
                moveRecords.removeLast()
            }
        }

        if let current = historyPositions.last {
            position = current
            lastMove = moveRecords.last?.move
            evalCentipawns = ChessAI.evaluate(current)
            gameStatus = current.gameStatus(positionCounts: positionCounts)
        }
    }
}
