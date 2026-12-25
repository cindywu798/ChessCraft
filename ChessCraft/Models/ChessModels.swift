import Foundation

public enum PieceColor: String, Codable, Hashable, Sendable, CaseIterable {
    case white
    case black

    public var opposite: PieceColor {
        self == .white ? .black : .white
    }

    public var displayName: String {
        self == .white ? "White" : "Black"
    }
}

public enum PieceType: String, Codable, Hashable, Sendable, CaseIterable {
    case pawn
    case knight
    case bishop
    case rook
    case queen
    case king

    public var value: Int {
        switch self {
        case .pawn: return 1
        case .knight: return 3
        case .bishop: return 3
        case .rook: return 5
        case .queen: return 9
        case .king: return 0
        }
    }

    public var centipawnValue: Int {
        switch self {
        case .pawn: return 100
        case .knight: return 320
        case .bishop: return 330
        case .rook: return 500
        case .queen: return 900
        case .king: return 20000
        }
    }

    public var displayName: String {
        switch self {
        case .pawn: return "Pawn"
        case .knight: return "Knight"
        case .bishop: return "Bishop"
        case .rook: return "Rook"
        case .queen: return "Queen"
        case .king: return "King"
        }
    }

    public var sanLetter: String {
        switch self {
        case .pawn: return ""
        case .knight: return "N"
        case .bishop: return "B"
        case .rook: return "R"
        case .queen: return "Q"
        case .king: return "K"
        }
    }

    public var fenLowercaseChar: Character {
        switch self {
        case .pawn: return "p"
        case .knight: return "n"
        case .bishop: return "b"
        case .rook: return "r"
        case .queen: return "q"
        case .king: return "k"
        }
    }

    public static let promotionChoices: [PieceType] = [.queen, .rook, .bishop, .knight]
}

public struct Piece: Codable, Hashable, Sendable {
    public let color: PieceColor
    public let type: PieceType

    public init(color: PieceColor, type: PieceType) {
        self.color = color
        self.type = type
    }

    public var fenChar: Character {
        let ch = type.fenLowercaseChar
        return color == .white ? Character(String(ch).uppercased()) : ch
    }

    public init?(fenChar: Character) {
        let isUpper = fenChar.isUppercase
        let lower = Character(String(fenChar).lowercased())
        let type: PieceType
        switch lower {
        case "p": type = .pawn
        case "n": type = .knight
        case "b": type = .bishop
        case "r": type = .rook
        case "q": type = .queen
        case "k": type = .king
        default: return nil
        }
        self.color = isUpper ? .white : .black
        self.type = type
    }
}

public struct Square: Codable, Hashable, Sendable, Identifiable {
    /// 0 = file 'a' ... 7 = file 'h'
    public let file: Int
    /// 0 = rank '1' ... 7 = rank '8'
    public let rank: Int

    public var id: Int { index }

    public var index: Int {
        rank * 8 + file
    }

    public init?(file: Int, rank: Int) {
        guard (0...7).contains(file), (0...7).contains(rank) else { return nil }
        self.file = file
        self.rank = rank
    }

    public init(index: Int) {
        let clamped = max(0, min(63, index))
        self.file = clamped % 8
        self.rank = clamped / 8
    }

    public init?(algebraic: String) {
        let trimmed = algebraic.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard trimmed.count == 2 else { return nil }
        let chars = Array(trimmed)
        guard let fScalar = chars[0].asciiValue, let rScalar = chars[1].asciiValue else { return nil }
        let f = Int(fScalar) - 97 // 'a'
        let r = Int(rScalar) - 49 // '1'
        guard (0...7).contains(f), (0...7).contains(r) else { return nil }
        self.file = f
        self.rank = r
    }

    public var fileLetter: String {
        let letters = ["a", "b", "c", "d", "e", "f", "g", "h"]
        return letters[file]
    }

    public var rankNumber: String {
        "\(rank + 1)"
    }

    public var algebraic: String {
        "\(fileLetter)\(rankNumber)"
    }

    public var isLightSquare: Bool {
        (file + rank) % 2 == 1
    }
}

public struct ChessMove: Codable, Hashable, Sendable, Identifiable {
    public let from: Square
    public let to: Square
    public let promotion: PieceType?
    public let isEnPassant: Bool
    public let isCastling: Bool

    public var id: String { uci }

    public init(
        from: Square,
        to: Square,
        promotion: PieceType? = nil,
        isEnPassant: Bool = false,
        isCastling: Bool = false
    ) {
        self.from = from
        self.to = to
        self.promotion = promotion
        self.isEnPassant = isEnPassant
        self.isCastling = isCastling
    }

    public var uci: String {
        var result = from.algebraic + to.algebraic
        if let promo = promotion {
            result.append(promo.fenLowercaseChar)
        }
        return result
    }
}

public struct CastlingRights: Codable, Hashable, Sendable {
    public var whiteKingside: Bool
    public var whiteQueenside: Bool
    public var blackKingside: Bool
    public var blackQueenside: Bool

    public init(
        whiteKingside: Bool = true,
        whiteQueenside: Bool = true,
        blackKingside: Bool = true,
        blackQueenside: Bool = true
    ) {
        self.whiteKingside = whiteKingside
        self.whiteQueenside = whiteQueenside
        self.blackKingside = blackKingside
        self.blackQueenside = blackQueenside
    }

    public static let none = CastlingRights(
        whiteKingside: false,
        whiteQueenside: false,
        blackKingside: false,
        blackQueenside: false
    )

    public init(fenPart: String) {
        self.whiteKingside = fenPart.contains("K")
        self.whiteQueenside = fenPart.contains("Q")
        self.blackKingside = fenPart.contains("k")
        self.blackQueenside = fenPart.contains("q")
    }

    public var fenString: String {
        var s = ""
        if whiteKingside { s.append("K") }
        if whiteQueenside { s.append("Q") }
        if blackKingside { s.append("k") }
        if blackQueenside { s.append("q") }
        return s.isEmpty ? "-" : s
    }
}

public enum GameStatus: Equatable, Sendable {
    case playing
    case check(PieceColor)
    case checkmate(winner: PieceColor)
    case stalemate
    case drawInsufficientMaterial
    case drawFiftyMoveRule
    case drawThreefoldRepetition

    public var isTerminal: Bool {
        switch self {
        case .playing, .check:
            return false
        case .checkmate, .stalemate, .drawInsufficientMaterial, .drawFiftyMoveRule, .drawThreefoldRepetition:
            return true
        }
    }

    public var title: String {
        switch self {
        case .playing: return "In Progress"
        case .check(let side): return "\(side.displayName) in Check"
        case .checkmate(let winner): return "Checkmate — \(winner.displayName) Wins!"
        case .stalemate: return "Draw by Stalemate"
        case .drawInsufficientMaterial: return "Draw — Insufficient Material"
        case .drawFiftyMoveRule: return "Draw — 50-Move Rule"
        case .drawThreefoldRepetition: return "Draw — Threefold Repetition"
        }
    }
}

public enum BoardArrowStyle: String, Codable, Hashable, Sendable {
    case coachGreen
    case tacticGold
    case dangerRed
    case hintBlue
}

public struct BoardArrow: Identifiable, Hashable, Sendable {
    public let id: String
    public let from: Square
    public let to: Square
    public let style: BoardArrowStyle

    public init(from: Square, to: Square, style: BoardArrowStyle = .coachGreen) {
        self.from = from
        self.to = to
        self.style = style
        self.id = "\(from.algebraic)-\(to.algebraic)-\(style.rawValue)"
    }

    public init?(uci: String, style: BoardArrowStyle = .coachGreen) {
        let clean = uci.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard clean.count >= 4 else { return nil }
        let fStr = String(clean.prefix(2))
        let tStr = String(clean.dropFirst(2).prefix(2))
        guard let f = Square(algebraic: fStr), let t = Square(algebraic: tStr) else { return nil }
        self.init(from: f, to: t, style: style)
    }
}

public enum SquareHighlightStyle: String, Codable, Hashable, Sendable {
    case target
    case focus
    case threat
    case safe
}

public struct SquareHighlight: Identifiable, Hashable, Sendable {
    public let square: Square
    public let style: SquareHighlightStyle
    public var id: String { "\(square.algebraic)-\(style.rawValue)" }

    public init(square: Square, style: SquareHighlightStyle) {
        self.square = square
        self.style = style
    }
}

public struct MoveRecord: Identifiable, Hashable, Sendable {
    public let id = UUID()
    public let ply: Int
    public let move: ChessMove
    public let san: String
    public let movedColor: PieceColor
    public let capturedPiece: Piece?
    public let fenAfter: String
}
