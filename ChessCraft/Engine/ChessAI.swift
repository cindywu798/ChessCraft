import Foundation

public enum BotProfile: String, CaseIterable, Identifiable, Codable, Sendable {
    case pip
    case clara
    case arthur
    case elena

    public var id: String { rawValue }

    public var name: String {
        switch self {
        case .pip: return "Pip"
        case .clara: return "Clara"
        case .arthur: return "Coach Arthur"
        case .elena: return "Master Elena"
        }
    }

    public var title: String {
        switch self {
        case .pip: return "Friendly Beginner"
        case .clara: return "Club Novice"
        case .arthur: return "Academy Tactician"
        case .elena: return "Senior Master"
        }
    }

    public var elo: Int {
        switch self {
        case .pip: return 650
        case .clara: return 1050
        case .arthur: return 1400
        case .elena: return 1750
        }
    }

    public var tagline: String {
        switch self {
        case .pip: return "Learns alongside you and leaves gentle openings for your tactics."
        case .clara: return "Develops pieces naturally and captures undefended pieces."
        case .arthur: return "Spots forks, pins, and checkmates — a great tactical workout."
        case .elena: return "Plays classical openings, sharp tactics, and solid endgames."
        }
    }

    public var iconName: String {
        switch self {
        case .pip: return "leaf.fill"
        case .clara: return "book.fill"
        case .arthur: return "graduationcap.fill"
        case .elena: return "crown.fill"
        }
    }

    public var searchDepth: Int {
        switch self {
        case .pip: return 1
        case .clara: return 2
        case .arthur: return 3
        case .elena: return 4
        }
    }

    public var usesQuiescence: Bool {
        self == .arthur || self == .elena
    }

    public var usesOpeningBook: Bool {
        self == .arthur || self == .elena
    }
}

public struct CoachHint: Sendable {
    public let move: ChessMove
    public let san: String
    public let headline: String
    public let explanation: String
    public let evalCentipawns: Int
}

public struct MoveFeedback: Sendable {
    public enum Quality: String, Sendable {
        case brilliant = "Strong Move"
        case good = "Solid Move"
        case inaccuracy = "Coach Tip"
        case blunder = "Watch Out!"
    }

    public let quality: Quality
    public let message: String
    public let betterMove: ChessMove?
    public let betterSAN: String?
}

public enum ChessAI {
    // Piece-Square Tables (indexed rank 7 -> rank 0, file a -> h for White; mirrored vertically for Black)
    private static let pawnPST: [Int] = [
         0,  0,  0,  0,  0,  0,  0,  0,
        50, 50, 50, 50, 50, 50, 50, 50,
        10, 10, 20, 30, 30, 20, 10, 10,
         5,  5, 10, 27, 27, 10,  5,  5,
         0,  0,  0, 24, 24,  0,  0,  0,
         5, -5,-10,  0,  0,-10, -5,  5,
         5, 10, 10,-20,-20, 10, 10,  5,
         0,  0,  0,  0,  0,  0,  0,  0
    ]

    private static let knightPST: [Int] = [
        -50,-40,-30,-30,-30,-30,-40,-50,
        -40,-20,  0,  0,  0,  0,-20,-40,
        -30,  0, 12, 16, 16, 12,  0,-30,
        -30,  5, 16, 22, 22, 16,  5,-30,
        -30,  0, 16, 22, 22, 16,  0,-30,
        -30,  5, 12, 16, 16, 12,  5,-30,
        -40,-20,  0,  5,  5,  0,-20,-40,
        -50,-40,-30,-30,-30,-30,-40,-50
    ]

    private static let bishopPST: [Int] = [
        -20,-10,-10,-10,-10,-10,-10,-20,
        -10,  0,  0,  0,  0,  0,  0,-10,
        -10,  0,  8, 12, 12,  8,  0,-10,
        -10,  6,  8, 12, 12,  8,  6,-10,
        -10,  0, 12, 12, 12, 12,  0,-10,
        -10, 10, 10, 10, 10, 10, 10,-10,
        -10,  6,  0,  0,  0,  0,  6,-10,
        -20,-10,-10,-10,-10,-10,-10,-20
    ]

    private static let rookPST: [Int] = [
         0,  0,  0,  0,  0,  0,  0,  0,
         6, 12, 12, 12, 12, 12, 12,  6,
        -5,  0,  0,  0,  0,  0,  0, -5,
        -5,  0,  0,  0,  0,  0,  0, -5,
        -5,  0,  0,  0,  0,  0,  0, -5,
        -5,  0,  0,  0,  0,  0,  0, -5,
        -5,  0,  0,  0,  0,  0,  0, -5,
         0,  0,  0,  6,  6,  0,  0,  0
    ]

    private static let queenPST: [Int] = [
        -20,-10,-10, -5, -5,-10,-10,-20,
        -10,  0,  0,  0,  0,  0,  0,-10,
        -10,  0,  5,  5,  5,  5,  0,-10,
         -5,  0,  5,  5,  5,  5,  0, -5,
          0,  0,  5,  5,  5,  5,  0, -5,
        -10,  5,  5,  5,  5,  5,  0,-10,
        -10,  0,  5,  0,  0,  0,  0,-10,
        -20,-10,-10, -5, -5,-10,-10,-20
    ]

    private static let kingMidPST: [Int] = [
        -30,-40,-40,-50,-50,-40,-40,-30,
        -30,-40,-40,-50,-50,-40,-40,-30,
        -30,-40,-40,-50,-50,-40,-40,-30,
        -30,-40,-40,-50,-50,-40,-40,-30,
        -20,-30,-30,-40,-40,-30,-30,-20,
        -10,-20,-20,-20,-20,-20,-20,-10,
         20, 20,  0,  0,  0,  0, 20, 20,
         20, 32, 10,  0,  0, 10, 32, 20
    ]

    private static let kingEndPST: [Int] = [
        -50,-40,-30,-20,-20,-30,-40,-50,
        -30,-20,-10,  0,  0,-10,-20,-30,
        -30,-10, 20, 30, 30, 20,-10,-30,
        -30,-10, 30, 40, 40, 30,-10,-30,
        -30,-10, 30, 40, 40, 30,-10,-30,
        -30,-10, 20, 30, 30, 20,-10,-30,
        -30,-30,  0,  0,  0,  0,-30,-30,
        -50,-30,-30,-30,-30,-30,-30,-50
    ]

    private static let openingBook: [String: [String]] = [
        "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq -": ["e2e4", "d2d4", "g1f3", "c2c4"],
        "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3": ["e7e5", "c7c5", "e7e6", "c7c6"],
        "rnbqkbnr/pppppppp/8/8/3P4/8/PPP1PPPP/RNBQKBNR b KQkq d3": ["d7d5", "g8f6"],
        "rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq e6": ["g1f3", "f1c4"],
        "rnbqkbnr/pppp1ppp/8/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R b KQkq -": ["b8c6", "g8f6"],
        "r1bqkbnr/pppp1ppp/2n5/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R w KQkq -": ["f1c4", "f1b5", "d2d4"],
        "r1bqkbnr/pppp1ppp/2n5/4p3/2B1P3/5N2/PPPP1PPP/RNBQK2R b KQkq -": ["f8c5", "g8f6"],
        "rnbqkbnr/ppp1pppp/8/3p4/3P4/8/PPP1PPPP/RNBQKBNR w KQkq d6": ["c2c4", "c1f4", "g1f3"],
        "rnbqkbnr/pp1ppppp/8/2p5/4P3/8/PPPP1PPP/RNBQKBNR w KQkq c6": ["g1f3", "b1c3"]
    ]

    /// Static evaluation in centipawns from White's perspective (+ favors White, - favors Black).
    public static func evaluate(_ position: ChessPosition) -> Int {
        var score = 0
        var nonPawnMaterial = 0
        var whiteBishops = 0
        var blackBishops = 0

        for idx in 0..<64 {
            guard let p = position.board[idx] else { continue }
            if p.type != .pawn && p.type != .king {
                nonPawnMaterial += p.type.centipawnValue
            }
            if p.type == .bishop {
                if p.color == .white { whiteBishops += 1 } else { blackBishops += 1 }
            }
        }
        let isEndgame = nonPawnMaterial <= 2600

        for idx in 0..<64 {
            guard let p = position.board[idx] else { continue }
            let file = idx % 8
            let rank = idx / 8
            let pstIndex = p.color == .white ? ((7 - rank) * 8 + file) : (rank * 8 + file)

            let positional: Int
            switch p.type {
            case .pawn: positional = pawnPST[pstIndex]
            case .knight: positional = knightPST[pstIndex]
            case .bishop: positional = bishopPST[pstIndex]
            case .rook: positional = rookPST[pstIndex]
            case .queen: positional = queenPST[pstIndex]
            case .king: positional = isEndgame ? kingEndPST[pstIndex] : kingMidPST[pstIndex]
            }

            let val = p.type.centipawnValue + positional
            score += p.color == .white ? val : -val
        }

        // Bishop pair bonus
        if whiteBishops >= 2 { score += 30 }
        if blackBishops >= 2 { score -= 30 }

        return score
    }

    public static func bestMove(
        for position: ChessPosition,
        profile: BotProfile,
        positionCounts: [String: Int] = [:]
    ) -> ChessMove? {
        let legal = position.legalMoves()
        guard !legal.isEmpty else { return nil }
        if legal.count == 1 { return legal[0] }

        // Check opening book for stronger bots
        if profile.usesOpeningBook {
            let key = position.repetitionKey()
            if let candidates = openingBook[key] {
                let valid = candidates.compactMap { position.move(fromUCI: $0) }
                if let pick = valid.randomElement() {
                    return pick
                }
            }
        }

        let ordered = orderMoves(legal, in: position)
        let maximizing = position.activeColor == .white

        // Pip (beginner): evaluates at depth 1 and intentionally picks among top moves with soft noise
        if profile == .pip {
            var scored: [(ChessMove, Int)] = []
            for m in ordered {
                let next = position.applying(m)
                if next.legalMoves().isEmpty && next.isInCheck(next.activeColor) {
                    return m // Even Pip takes immediate checkmate
                }
                let raw = evaluate(next)
                let noise = Int.random(in: -140...140)
                scored.append((m, raw + noise))
            }
            scored.sort { maximizing ? ($0.1 > $1.1) : ($0.1 < $1.1) }
            let poolCount = min(3, scored.count)
            return scored[Int.random(in: 0..<poolCount)].0
        }

        var bestMoveChoice = ordered[0]
        var bestScore = maximizing ? Int.min + 1 : Int.max - 1
        var alpha = -1_000_000
        var beta = 1_000_000
        let depth = profile.searchDepth

        for move in ordered {
            let next = position.applying(move)
            let nextKey = next.repetitionKey()
            let score: Int
            if (positionCounts[nextKey] ?? 0) >= 2 {
                score = 0 // Avoid unintended threefold repetition when winning
            } else {
                score = minimax(
                    position: next,
                    depth: depth - 1,
                    alpha: alpha,
                    beta: beta,
                    maximizing: !maximizing,
                    useQuiescence: profile.usesQuiescence
                )
            }

            if maximizing {
                if score > bestScore {
                    bestScore = score
                    bestMoveChoice = move
                }
                alpha = max(alpha, bestScore)
            } else {
                if score < bestScore {
                    bestScore = score
                    bestMoveChoice = move
                }
                beta = min(beta, bestScore)
            }
        }

        return bestMoveChoice
    }

    public static func bestMoveAndEval(for position: ChessPosition, depth: Int = 3) -> (move: ChessMove, eval: Int)? {
        let legal = position.legalMoves()
        guard !legal.isEmpty else { return nil }
        let ordered = orderMoves(legal, in: position)
        let maximizing = position.activeColor == .white

        var bestMoveChoice = ordered[0]
        var bestScore = maximizing ? -1_000_000 : 1_000_000
        var alpha = -1_000_000
        var beta = 1_000_000

        for move in ordered {
            let next = position.applying(move)
            let score = minimax(
                position: next,
                depth: max(0, depth - 1),
                alpha: alpha,
                beta: beta,
                maximizing: !maximizing,
                useQuiescence: true
            )
            if maximizing {
                if score > bestScore {
                    bestScore = score
                    bestMoveChoice = move
                }
                alpha = max(alpha, bestScore)
            } else {
                if score < bestScore {
                    bestScore = score
                    bestMoveChoice = move
                }
                beta = min(beta, bestScore)
            }
        }
        return (bestMoveChoice, bestScore)
    }

    public static func coachHint(for position: ChessPosition) -> CoachHint? {
        guard let result = bestMoveAndEval(for: position, depth: 3) else { return nil }
        let move = result.move
        let san = position.san(for: move)
        let piece = position.piece(at: move.from)
        let captured = position.piece(at: move.to)
        let after = position.applying(move)

        let headline: String
        let explanation: String

        if san.hasSuffix("#") {
            headline = "Checkmate in One!"
            explanation = "Play \(san) to trap the opponent's King with no legal escape."
        } else if move.isCastling {
            headline = "Tuck Your King to Safety"
            explanation = "Castling (\(san)) shields your King behind pawns and brings your Rook into the game."
        } else if move.promotion != nil {
            headline = "Promote Your Pawn!"
            explanation = "Push to \(move.to.algebraic) (\(san)) to crown a new powerhouse piece."
        } else if san.hasSuffix("+") && (captured != nil || move.isEnPassant) {
            headline = "Winning Check & Capture"
            explanation = "\(san) captures material while forcing the opponent's King to respond immediately."
        } else if let cap = captured {
            headline = "Win Material with \(san)"
            explanation = "Capture the \(cap.type.displayName.lowercased()) on \(move.to.algebraic) to gain a decisive edge."
        } else if move.isEnPassant {
            headline = "En Passant Capture"
            explanation = "Capture the passing pawn with \(san) to open lines."
        } else if san.hasSuffix("+") {
            headline = "Seize the Initiative"
            explanation = "Play \(san) to put the enemy King under pressure and take control."
        } else if let p = piece, (p.type == .knight || p.type == .bishop) && (move.from.rank == 0 || move.from.rank == 7) {
            headline = "Develop Your \(p.type.displayName)"
            explanation = "Bring your \(p.type.displayName.lowercased()) to \(move.to.algebraic) (\(san)) to control key central squares."
        } else if ["d4", "e4", "d5", "e5", "c4", "c5", "f4", "f5"].contains(move.to.algebraic) {
            headline = "Claim the Center"
            explanation = "\(san) strengthens your grip on the center and gives your pieces more room."
        } else if after.isInCheck(position.activeColor) == false && position.isInCheck(position.activeColor) {
            headline = "Defend the Check"
            explanation = "\(san) safely resolves the check while keeping your position coordinated."
        } else {
            headline = "Best Positional Move: \(san)"
            explanation = "Moving to \(move.to.algebraic) improves your piece coordination and limits opponent counterplay."
        }

        return CoachHint(
            move: move,
            san: san,
            headline: headline,
            explanation: explanation,
            evalCentipawns: result.eval
        )
    }

    public static func assessPlayerMove(
        before: ChessPosition,
        played: ChessMove,
        after: ChessPosition
    ) -> MoveFeedback? {
        let playerColor = before.activeColor
        guard let best = bestMoveAndEval(for: before, depth: 2) else { return nil }
        let bestForPlayer = playerColor == .white ? best.eval : -best.eval

        let afterEval: Int
        if let reply = bestMoveAndEval(for: after, depth: 1) {
            afterEval = playerColor == .white ? reply.eval : -reply.eval
        } else {
            let raw = evaluate(after)
            afterEval = playerColor == .white ? raw : -raw
        }

        let drop = bestForPlayer - afterEval
        let betterSAN = before.san(for: best.move)

        if played == best.move || drop <= 45 {
            if before.san(for: played).hasSuffix("#") {
                return MoveFeedback(quality: .brilliant, message: "Checkmate! Beautiful finishing touch.", betterMove: nil, betterSAN: nil)
            }
            return nil // Keep quiet on normal good moves to avoid clutter
        } else if drop >= 240 {
            return MoveFeedback(
                quality: .blunder,
                message: "That move drops material or misses a big threat. Coach Arthur preferred \(betterSAN) — tap Undo if you'd like to retry!",
                betterMove: best.move,
                betterSAN: betterSAN
            )
        } else if drop >= 130 {
            return MoveFeedback(
                quality: .inaccuracy,
                message: "Playable, though \(betterSAN) kept stronger control of the board.",
                betterMove: best.move,
                betterSAN: betterSAN
            )
        }
        return nil
    }

    private static func minimax(
        position: ChessPosition,
        depth: Int,
        alpha: Int,
        beta: Int,
        maximizing: Bool,
        useQuiescence: Bool
    ) -> Int {
        let legal = position.legalMoves()
        if legal.isEmpty {
            if position.isInCheck(position.activeColor) {
                // Prefer faster mates
                return maximizing ? (-90_000 - depth * 100) : (90_000 + depth * 100)
            }
            return 0 // Stalemate
        }

        if position.isInsufficientMaterial() || position.halfMoveClock >= 100 {
            return 0
        }

        if depth <= 0 {
            return useQuiescence
                ? quiescence(position: position, alpha: alpha, beta: beta, maximizing: maximizing, qDepth: 2)
                : evaluate(position)
        }

        var alpha = alpha
        var beta = beta
        let ordered = orderMoves(legal, in: position)

        if maximizing {
            var value = -1_000_000
            for move in ordered {
                let next = position.applying(move)
                let score = minimax(
                    position: next,
                    depth: depth - 1,
                    alpha: alpha,
                    beta: beta,
                    maximizing: false,
                    useQuiescence: useQuiescence
                )
                value = max(value, score)
                alpha = max(alpha, value)
                if alpha >= beta { break }
            }
            return value
        } else {
            var value = 1_000_000
            for move in ordered {
                let next = position.applying(move)
                let score = minimax(
                    position: next,
                    depth: depth - 1,
                    alpha: alpha,
                    beta: beta,
                    maximizing: true,
                    useQuiescence: useQuiescence
                )
                value = min(value, score)
                beta = min(beta, value)
                if beta <= alpha { break }
            }
            return value
        }
    }

    private static func quiescence(
        position: ChessPosition,
        alpha: Int,
        beta: Int,
        maximizing: Bool,
        qDepth: Int
    ) -> Int {
        let standPat = evaluate(position)
        if qDepth <= 0 { return standPat }

        var alpha = alpha
        var beta = beta

        if maximizing {
            if standPat >= beta { return beta }
            if standPat > alpha { alpha = standPat }
        } else {
            if standPat <= alpha { return alpha }
            if standPat < beta { beta = standPat }
        }

        let captures = position.legalMoves().filter { move in
            position.board[move.to.index] != nil || move.isEnPassant || move.promotion != nil
        }
        if captures.isEmpty { return standPat }

        let ordered = orderMoves(captures, in: position)
        if maximizing {
            var best = standPat
            for move in ordered {
                let score = quiescence(position: position.applying(move), alpha: alpha, beta: beta, maximizing: false, qDepth: qDepth - 1)
                best = max(best, score)
                alpha = max(alpha, best)
                if alpha >= beta { break }
            }
            return best
        } else {
            var best = standPat
            for move in ordered {
                let score = quiescence(position: position.applying(move), alpha: alpha, beta: beta, maximizing: true, qDepth: qDepth - 1)
                best = min(best, score)
                beta = min(beta, best)
                if beta <= alpha { break }
            }
            return best
        }
    }

    private static func orderMoves(_ moves: [ChessMove], in position: ChessPosition) -> [ChessMove] {
        moves.sorted { a, b in
            movePriority(a, in: position) > movePriority(b, in: position)
        }
    }

    private static func movePriority(_ move: ChessMove, in position: ChessPosition) -> Int {
        var score = 0
        if let target = position.board[move.to.index] {
            let attacker = position.board[move.from.index]?.type.centipawnValue ?? 100
            score += 10_000 + target.type.centipawnValue * 10 - attacker
        } else if move.isEnPassant {
            score += 10_500
        }
        if let promo = move.promotion {
            score += 8_000 + promo.centipawnValue
        }
        if move.isCastling {
            score += 400
        }
        return score
    }
}
