import Foundation

public struct ChessPosition: Hashable, Sendable {
    public static let startingFEN = "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"

    /// 64 squares indexed by `rank * 8 + file` (rank 0 = '1', rank 7 = '8'; file 0 = 'a', file 7 = 'h')
    public var board: [Piece?]
    public var activeColor: PieceColor
    public var castling: CastlingRights
    public var enPassantTarget: Square?
    public var halfMoveClock: Int
    public var fullMoveNumber: Int

    public init(
        board: [Piece?] = Array(repeating: nil, count: 64),
        activeColor: PieceColor = .white,
        castling: CastlingRights = .none,
        enPassantTarget: Square? = nil,
        halfMoveClock: Int = 0,
        fullMoveNumber: Int = 1
    ) {
        self.board = board.count == 64 ? board : Array(repeating: nil, count: 64)
        self.activeColor = activeColor
        self.castling = castling
        self.enPassantTarget = enPassantTarget
        self.halfMoveClock = halfMoveClock
        self.fullMoveNumber = fullMoveNumber
    }

    public static func starting() -> ChessPosition {
        ChessPosition(fen: startingFEN) ?? ChessPosition()
    }

    public init?(fen: String) {
        let parts = fen.trimmingCharacters(in: .whitespacesAndNewlines).split(separator: " ")
        guard parts.count >= 4 else { return nil }

        let ranks = parts[0].split(separator: "/")
        guard ranks.count == 8 else { return nil }

        var squares: [Piece?] = Array(repeating: nil, count: 64)
        for (rankOffset, rankStr) in ranks.enumerated() {
            let rank = 7 - rankOffset
            var file = 0
            for ch in rankStr {
                if let emptyCount = ch.wholeNumberValue {
                    file += emptyCount
                } else if let piece = Piece(fenChar: ch) {
                    guard file < 8 else { return nil }
                    squares[rank * 8 + file] = piece
                    file += 1
                } else {
                    return nil
                }
            }
            guard file == 8 else { return nil }
        }

        let side: PieceColor
        if parts[1] == "w" {
            side = .white
        } else if parts[1] == "b" {
            side = .black
        } else {
            return nil
        }

        let castlingRights = CastlingRights(fenPart: String(parts[2]))
        let epTarget: Square? = parts[3] == "-" ? nil : Square(algebraic: String(parts[3]))
        let halfMove = parts.count > 4 ? (Int(parts[4]) ?? 0) : 0
        let fullMove = parts.count > 5 ? (Int(parts[5]) ?? 1) : 1

        self.board = squares
        self.activeColor = side
        self.castling = castlingRights
        self.enPassantTarget = epTarget
        self.halfMoveClock = halfMove
        self.fullMoveNumber = fullMove
    }

    public func piece(at square: Square) -> Piece? {
        board[square.index]
    }

    public mutating func setPiece(_ piece: Piece?, at square: Square) {
        board[square.index] = piece
    }

    public func toFEN() -> String {
        var rankStrings: [String] = []
        for rank in stride(from: 7, through: 0, by: -1) {
            var line = ""
            var empty = 0
            for file in 0..<8 {
                if let p = board[rank * 8 + file] {
                    if empty > 0 {
                        line.append("\(empty)")
                        empty = 0
                    }
                    line.append(p.fenChar)
                } else {
                    empty += 1
                }
            }
            if empty > 0 {
                line.append("\(empty)")
            }
            rankStrings.append(line)
        }
        let sideStr = activeColor == .white ? "w" : "b"
        let epStr = enPassantTarget?.algebraic ?? "-"
        return "\(rankStrings.joined(separator: "/")) \(sideStr) \(castling.fenString) \(epStr) \(halfMoveClock) \(fullMoveNumber)"
    }

    /// Position key for threefold repetition (ignores move clocks)
    public func repetitionKey() -> String {
        let fenParts = toFEN().split(separator: " ")
        return fenParts.prefix(4).joined(separator: " ")
    }

    public func kingSquare(for color: PieceColor) -> Square? {
        for idx in 0..<64 {
            if let p = board[idx], p.color == color, p.type == .king {
                return Square(index: idx)
            }
        }
        return nil
    }

    public func isSquareAttacked(_ target: Square, by attacker: PieceColor) -> Bool {
        let tf = target.file
        let tr = target.rank

        // Pawn attacks
        let pawnSourceRank = attacker == .white ? tr - 1 : tr + 1
        if (0...7).contains(pawnSourceRank) {
            for df in [-1, 1] {
                let pf = tf + df
                if (0...7).contains(pf),
                   let p = board[pawnSourceRank * 8 + pf],
                   p.color == attacker, p.type == .pawn {
                    return true
                }
            }
        }

        // Knight attacks
        let knightOffsets = [(-2, -1), (-2, 1), (-1, -2), (-1, 2), (1, -2), (1, 2), (2, -1), (2, 1)]
        for (df, dr) in knightOffsets {
            let nf = tf + df
            let nr = tr + dr
            if (0...7).contains(nf), (0...7).contains(nr),
               let p = board[nr * 8 + nf],
               p.color == attacker, p.type == .knight {
                return true
            }
        }

        // King attacks
        for df in -1...1 {
            for dr in -1...1 where !(df == 0 && dr == 0) {
                let kf = tf + df
                let kr = tr + dr
                if (0...7).contains(kf), (0...7).contains(kr),
                   let p = board[kr * 8 + kf],
                   p.color == attacker, p.type == .king {
                    return true
                }
            }
        }

        // Orthogonal sliders (Rook / Queen)
        let orthoDirs = [(1, 0), (-1, 0), (0, 1), (0, -1)]
        for (df, dr) in orthoDirs {
            var f = tf + df
            var r = tr + dr
            while (0...7).contains(f), (0...7).contains(r) {
                if let p = board[r * 8 + f] {
                    if p.color == attacker && (p.type == .rook || p.type == .queen) {
                        return true
                    }
                    break
                }
                f += df
                r += dr
            }
        }

        // Diagonal sliders (Bishop / Queen)
        let diagDirs = [(1, 1), (1, -1), (-1, 1), (-1, -1)]
        for (df, dr) in diagDirs {
            var f = tf + df
            var r = tr + dr
            while (0...7).contains(f), (0...7).contains(r) {
                if let p = board[r * 8 + f] {
                    if p.color == attacker && (p.type == .bishop || p.type == .queen) {
                        return true
                    }
                    break
                }
                f += df
                r += dr
            }
        }

        return false
    }

    public func isInCheck(_ color: PieceColor) -> Bool {
        guard let kSq = kingSquare(for: color) else { return false }
        return isSquareAttacked(kSq, by: color.opposite)
    }

    public func legalMoves(from filterSquare: Square? = nil) -> [ChessMove] {
        var result: [ChessMove] = []
        let side = activeColor
        let enemy = side.opposite

        let indices: [Int]
        if let sq = filterSquare {
            indices = [sq.index]
        } else {
            indices = Array(0..<64)
        }

        for idx in indices {
            guard let piece = board[idx], piece.color == side else { continue }
            let from = Square(index: idx)
            let pseudo = pseudoLegalMoves(for: piece, from: from)
            for move in pseudo {
                let next = applying(move)
                // If side has a king on the board, ensure it's not left in check.
                // (Training lessons without kings still allow legal piece-movement drills!)
                if let kingSq = next.kingSquare(for: side) {
                    if !next.isSquareAttacked(kingSq, by: enemy) {
                        result.append(move)
                    }
                } else {
                    result.append(move)
                }
            }
        }
        return result
    }

    private func pseudoLegalMoves(for piece: Piece, from: Square) -> [ChessMove] {
        var moves: [ChessMove] = []
        let side = piece.color
        let enemy = side.opposite

        switch piece.type {
        case .pawn:
            let dir = side == .white ? 1 : -1
            let startRank = side == .white ? 1 : 6
            let promoRank = side == .white ? 7 : 0

            // Forward 1
            if let oneAhead = Square(file: from.file, rank: from.rank + dir),
               board[oneAhead.index] == nil {
                if oneAhead.rank == promoRank {
                    for promo in PieceType.promotionChoices {
                        moves.append(ChessMove(from: from, to: oneAhead, promotion: promo))
                    }
                } else {
                    moves.append(ChessMove(from: from, to: oneAhead))
                    // Forward 2 from start rank
                    if from.rank == startRank,
                       let twoAhead = Square(file: from.file, rank: from.rank + dir * 2),
                       board[twoAhead.index] == nil {
                        moves.append(ChessMove(from: from, to: twoAhead))
                    }
                }
            }

            // Diagonal captures & en passant
            for df in [-1, 1] {
                if let diag = Square(file: from.file + df, rank: from.rank + dir) {
                    if let targetPiece = board[diag.index], targetPiece.color == enemy {
                        if diag.rank == promoRank {
                            for promo in PieceType.promotionChoices {
                                moves.append(ChessMove(from: from, to: diag, promotion: promo))
                            }
                        } else {
                            moves.append(ChessMove(from: from, to: diag))
                        }
                    } else if let ep = enPassantTarget, ep == diag {
                        moves.append(ChessMove(from: from, to: diag, isEnPassant: true))
                    }
                }
            }

        case .knight:
            let offsets = [(-2, -1), (-2, 1), (-1, -2), (-1, 2), (1, -2), (1, 2), (2, -1), (2, 1)]
            for (df, dr) in offsets {
                if let dest = Square(file: from.file + df, rank: from.rank + dr) {
                    if let occupant = board[dest.index] {
                        if occupant.color == enemy {
                            moves.append(ChessMove(from: from, to: dest))
                        }
                    } else {
                        moves.append(ChessMove(from: from, to: dest))
                    }
                }
            }

        case .bishop:
            appendSlidingMoves(from: from, directions: [(1, 1), (1, -1), (-1, 1), (-1, -1)], enemy: enemy, into: &moves)

        case .rook:
            appendSlidingMoves(from: from, directions: [(1, 0), (-1, 0), (0, 1), (0, -1)], enemy: enemy, into: &moves)

        case .queen:
            appendSlidingMoves(
                from: from,
                directions: [(1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (1, -1), (-1, 1), (-1, -1)],
                enemy: enemy,
                into: &moves
            )

        case .king:
            for df in -1...1 {
                for dr in -1...1 where !(df == 0 && dr == 0) {
                    if let dest = Square(file: from.file + df, rank: from.rank + dr) {
                        if let occupant = board[dest.index] {
                            if occupant.color == enemy {
                                moves.append(ChessMove(from: from, to: dest))
                            }
                        } else {
                            moves.append(ChessMove(from: from, to: dest))
                        }
                    }
                }
            }

            // Castling
            let homeRank = side == .white ? 0 : 7
            if from.file == 4 && from.rank == homeRank && !isSquareAttacked(from, by: enemy) {
                let canKS = side == .white ? castling.whiteKingside : castling.blackKingside
                let canQS = side == .white ? castling.whiteQueenside : castling.blackQueenside

                if canKS,
                   let fSq = Square(file: 5, rank: homeRank),
                   let gSq = Square(file: 6, rank: homeRank),
                   let hSq = Square(file: 7, rank: homeRank),
                   board[fSq.index] == nil,
                   board[gSq.index] == nil,
                   board[hSq.index] == Piece(color: side, type: .rook),
                   !isSquareAttacked(fSq, by: enemy),
                   !isSquareAttacked(gSq, by: enemy) {
                    moves.append(ChessMove(from: from, to: gSq, isCastling: true))
                }

                if canQS,
                   let dSq = Square(file: 3, rank: homeRank),
                   let cSq = Square(file: 2, rank: homeRank),
                   let bSq = Square(file: 1, rank: homeRank),
                   let aSq = Square(file: 0, rank: homeRank),
                   board[dSq.index] == nil,
                   board[cSq.index] == nil,
                   board[bSq.index] == nil,
                   board[aSq.index] == Piece(color: side, type: .rook),
                   !isSquareAttacked(dSq, by: enemy),
                   !isSquareAttacked(cSq, by: enemy) {
                    moves.append(ChessMove(from: from, to: cSq, isCastling: true))
                }
            }
        }

        return moves
    }

    private func appendSlidingMoves(
        from: Square,
        directions: [(Int, Int)],
        enemy: PieceColor,
        into moves: inout [ChessMove]
    ) {
        for (df, dr) in directions {
            var f = from.file + df
            var r = from.rank + dr
            while (0...7).contains(f), (0...7).contains(r) {
                let dest = Square(index: r * 8 + f)
                if let occupant = board[dest.index] {
                    if occupant.color == enemy {
                        moves.append(ChessMove(from: from, to: dest))
                    }
                    break
                } else {
                    moves.append(ChessMove(from: from, to: dest))
                }
                f += df
                r += dr
            }
        }
    }

    public func applying(_ move: ChessMove) -> ChessPosition {
        var next = self
        guard let movingPiece = board[move.from.index] else { return next }

        let targetBefore = board[move.to.index]
        let isCapture = targetBefore != nil || move.isEnPassant

        // Clear source square
        next.board[move.from.index] = nil

        // En passant capture removes the passed pawn
        if move.isEnPassant {
            let capturedPawnRank = movingPiece.color == .white ? move.to.rank - 1 : move.to.rank + 1
            if let capSq = Square(file: move.to.file, rank: capturedPawnRank) {
                next.board[capSq.index] = nil
            }
        }

        // Place moved or promoted piece
        if let promo = move.promotion {
            next.board[move.to.index] = Piece(color: movingPiece.color, type: promo)
        } else {
            next.board[move.to.index] = movingPiece
        }

        // Castling rook shift
        if move.isCastling && movingPiece.type == .king {
            let homeRank = movingPiece.color == .white ? 0 : 7
            if move.to.file == 6 {
                // Kingside
                let rookFrom = homeRank * 8 + 7
                let rookTo = homeRank * 8 + 5
                next.board[rookTo] = next.board[rookFrom]
                next.board[rookFrom] = nil
            } else if move.to.file == 2 {
                // Queenside
                let rookFrom = homeRank * 8 + 0
                let rookTo = homeRank * 8 + 3
                next.board[rookTo] = next.board[rookFrom]
                next.board[rookFrom] = nil
            }
        }

        // Update castling rights
        if movingPiece.type == .king {
            if movingPiece.color == .white {
                next.castling.whiteKingside = false
                next.castling.whiteQueenside = false
            } else {
                next.castling.blackKingside = false
                next.castling.blackQueenside = false
            }
        }
        if move.from.index == 0 || move.to.index == 0 { next.castling.whiteQueenside = false }
        if move.from.index == 7 || move.to.index == 7 { next.castling.whiteKingside = false }
        if move.from.index == 56 || move.to.index == 56 { next.castling.blackQueenside = false }
        if move.from.index == 63 || move.to.index == 63 { next.castling.blackKingside = false }

        // Update en passant target
        if movingPiece.type == .pawn && abs(move.to.rank - move.from.rank) == 2 {
            let epRank = (move.from.rank + move.to.rank) / 2
            next.enPassantTarget = Square(file: move.from.file, rank: epRank)
        } else {
            next.enPassantTarget = nil
        }

        // Update clocks and active side
        if movingPiece.type == .pawn || isCapture {
            next.halfMoveClock = 0
        } else {
            next.halfMoveClock += 1
        }

        if activeColor == .black {
            next.fullMoveNumber += 1
        }
        next.activeColor = activeColor.opposite
        return next
    }

    public func move(fromUCI uci: String) -> ChessMove? {
        let lower = uci.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let legal = legalMoves()
        if let exact = legal.first(where: { $0.uci == lower }) {
            return exact
        }
        // If promotion omitted in 4-char UCI, default to Queen promotion when legal
        if lower.count == 4 {
            return legal.first(where: { $0.uci == lower + "q" })
        }
        return nil
    }

    public func san(for move: ChessMove) -> String {
        guard let piece = board[move.from.index] else { return move.uci }
        let after = applying(move)
        let enemy = piece.color.opposite
        let givesCheck = after.isInCheck(enemy)
        let isMate = givesCheck && after.legalMoves().isEmpty
        let suffix = isMate ? "#" : (givesCheck ? "+" : "")

        if move.isCastling {
            return (move.to.file == 6 ? "O-O" : "O-O-O") + suffix
        }

        let isCapture = board[move.to.index] != nil || move.isEnPassant
        var text = ""

        if piece.type == .pawn {
            if isCapture {
                text += "\(move.from.fileLetter)x"
            }
            text += move.to.algebraic
            if let promo = move.promotion {
                text += "=\(promo.sanLetter)"
            }
        } else {
            text += piece.type.sanLetter
            // Disambiguation if another identical piece can reach `move.to`
            let ambiguous = legalMoves().filter { other in
                other.from != move.from &&
                other.to == move.to &&
                board[other.from.index] == piece
            }
            if !ambiguous.isEmpty {
                let sameFile = ambiguous.contains { $0.from.file == move.from.file }
                let sameRank = ambiguous.contains { $0.from.rank == move.from.rank }
                if !sameFile {
                    text += move.from.fileLetter
                } else if !sameRank {
                    text += move.from.rankNumber
                } else {
                    text += move.from.algebraic
                }
            }
            if isCapture {
                text += "x"
            }
            text += move.to.algebraic
        }

        return text + suffix
    }

    public func isInsufficientMaterial() -> Bool {
        var whiteMinors: [(PieceType, Bool)] = []
        var blackMinors: [(PieceType, Bool)] = []

        for idx in 0..<64 {
            guard let p = board[idx] else { continue }
            switch p.type {
            case .king:
                continue
            case .pawn, .rook, .queen:
                return false
            case .knight, .bishop:
                let isLight = Square(index: idx).isLightSquare
                if p.color == .white {
                    whiteMinors.append((p.type, isLight))
                } else {
                    blackMinors.append((p.type, isLight))
                }
            }
        }

        let total = whiteMinors.count + blackMinors.count
        if total <= 1 { return true } // K vs K, K+B vs K, K+N vs K
        if total == 2 && whiteMinors.count == 1 && blackMinors.count == 1 {
            if whiteMinors[0].0 == .bishop && blackMinors[0].0 == .bishop {
                return whiteMinors[0].1 == blackMinors[0].1
            }
        }
        return false
    }

    public func gameStatus(positionCounts: [String: Int] = [:]) -> GameStatus {
        let moves = legalMoves()
        let inCheck = isInCheck(activeColor)

        if moves.isEmpty {
            if inCheck {
                return .checkmate(winner: activeColor.opposite)
            } else {
                return .stalemate
            }
        }
        if isInsufficientMaterial() {
            return .drawInsufficientMaterial
        }
        if halfMoveClock >= 100 {
            return .drawFiftyMoveRule
        }
        let key = repetitionKey()
        if (positionCounts[key] ?? 0) >= 3 {
            return .drawThreefoldRepetition
        }
        if inCheck {
            return .check(activeColor)
        }
        return .playing
    }

    /// Material score in pawns (positive favors White)
    public func materialBalance() -> Int {
        var score = 0
        for p in board {
            guard let p else { continue }
            score += p.color == .white ? p.type.value : -p.type.value
        }
        return score
    }

    /// Returns squares containing undefended pieces of `color` that are currently attacked by the opponent.
    public func hangingSquares(for color: PieceColor) -> [Square] {
        var result: [Square] = []
        let enemy = color.opposite
        for idx in 0..<64 {
            guard let p = board[idx], p.color == color, p.type != .king else { continue }
            let sq = Square(index: idx)
            if isSquareAttacked(sq, by: enemy) && !isSquareAttacked(sq, by: color) {
                result.append(sq)
            }
        }
        return result
    }

    /// Standard starting-set difference to show captured pieces in Play AI mode
    public func capturedPiecesFromStandard() -> (capturedByWhite: [PieceType], capturedByBlack: [PieceType]) {
        let standardCounts: [PieceType: Int] = [
            .queen: 1, .rook: 2, .bishop: 2, .knight: 2, .pawn: 8
        ]
        var whiteOnBoard: [PieceType: Int] = [:]
        var blackOnBoard: [PieceType: Int] = [:]
        for p in board {
            guard let p, p.type != .king else { continue }
            if p.color == .white {
                whiteOnBoard[p.type, default: 0] += 1
            } else {
                blackOnBoard[p.type, default: 0] += 1
            }
        }

        let order: [PieceType] = [.queen, .rook, .bishop, .knight, .pawn]
        var byWhite: [PieceType] = []
        var byBlack: [PieceType] = []
        for t in order {
            let expected = standardCounts[t] ?? 0
            let missingBlack = max(0, expected - (blackOnBoard[t] ?? 0))
            let missingWhite = max(0, expected - (whiteOnBoard[t] ?? 0))
            if missingBlack > 0 {
                byWhite.append(contentsOf: Array(repeating: t, count: missingBlack))
            }
            if missingWhite > 0 {
                byBlack.append(contentsOf: Array(repeating: t, count: missingWhite))
            }
        }
        return (byWhite, byBlack)
    }
}
