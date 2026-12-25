import Foundation

public struct ArrowSpec: Codable, Hashable, Sendable {
    public let from: String
    public let to: String
    public let style: BoardArrowStyle

    public init(from: String, to: String, style: BoardArrowStyle = .coachGreen) {
        self.from = from
        self.to = to
        self.style = style
    }

    public func toBoardArrow() -> BoardArrow? {
        guard let f = Square(algebraic: from), let t = Square(algebraic: to) else { return nil }
        return BoardArrow(from: f, to: t, style: style)
    }
}

public enum LessonChapter: String, CaseIterable, Identifiable, Codable, Sendable {
    case pieces
    case specialRules
    case checkmates
    case tactics
    case openings
    case endgames

    public var id: String { rawValue }

    public var number: Int {
        switch self {
        case .pieces: return 1
        case .specialRules: return 2
        case .checkmates: return 3
        case .tactics: return 4
        case .openings: return 5
        case .endgames: return 6
        }
    }

    public var title: String {
        switch self {
        case .pieces: return "Meet the Pieces"
        case .specialRules: return "Special Rules & Check"
        case .checkmates: return "Essential Checkmates"
        case .tactics: return "Core Tactics"
        case .openings: return "Opening Mastery"
        case .endgames: return "Winning Endgames"
        }
    }

    public var subtitle: String {
        switch self {
        case .pieces: return "How every piece moves, captures, and controls space"
        case .specialRules: return "Check defense, castling, en passant, and promotion"
        case .checkmates: return "Classic mating patterns every chess player must know"
        case .tactics: return "Forks, pins, skewers, discoveries, and deflection"
        case .openings: return "Center control, rapid development, and King safety"
        case .endgames: return "Opposition, passed pawns, and clean conversions"
        }
    }

    public var iconName: String {
        switch self {
        case .pieces: return "checkerboard.rectangle"
        case .specialRules: return "shield.lefthalf.filled"
        case .checkmates: return "crown.fill"
        case .tactics: return "bolt.fill"
        case .openings: return "compass.drawing"
        case .endgames: return "flag.checkered"
        }
    }

    public var levelLabel: String {
        switch self {
        case .pieces, .specialRules: return "Beginner"
        case .checkmates, .tactics: return "Club Foundation"
        case .openings, .endgames: return "Intermediate"
        }
    }
}

public struct LessonStep: Identifiable, Hashable, Sendable {
    public let id: String
    public let fen: String
    public let prompt: String
    public let expectedMoves: [String]
    public let opponentReply: String?
    public let hint: String
    public let successMessage: String
    public let arrows: [ArrowSpec]
    public let highlights: [String]

    public init(
        id: String,
        fen: String,
        prompt: String,
        expectedMoves: [String],
        opponentReply: String? = nil,
        hint: String,
        successMessage: String,
        arrows: [ArrowSpec] = [],
        highlights: [String] = []
    ) {
        self.id = id
        self.fen = fen
        self.prompt = prompt
        self.expectedMoves = expectedMoves
        self.opponentReply = opponentReply
        self.hint = hint
        self.successMessage = successMessage
        self.arrows = arrows
        self.highlights = highlights
    }
}

public struct ChessLesson: Identifiable, Hashable, Sendable {
    public let id: String
    public let number: Int
    public let chapter: LessonChapter
    public let title: String
    public let subtitle: String
    public let durationMinutes: Int
    public let orientation: PieceColor
    public let intro: String
    public let keyPrinciple: String
    public let steps: [LessonStep]
}

public enum PuzzleCategory: String, CaseIterable, Identifiable, Codable, Sendable {
    case mateIn1
    case mateIn2
    case fork
    case pinAndSkewer
    case discoveredAttack
    case endgame

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .mateIn1: return "Mate in 1"
        case .mateIn2: return "Mate in 2"
        case .fork: return "Forks"
        case .pinAndSkewer: return "Pins & Skewers"
        case .discoveredAttack: return "Discovered Attacks"
        case .endgame: return "Endgame Tactics"
        }
    }

    public var iconName: String {
        switch self {
        case .mateIn1: return "crown.fill"
        case .mateIn2: return "sparkles"
        case .fork: return "arrow.triangle.branch"
        case .pinAndSkewer: return "scope"
        case .discoveredAttack: return "eye.fill"
        case .endgame: return "flag.checkered"
        }
    }
}

public struct ChessPuzzle: Identifiable, Hashable, Sendable {
    public let id: String
    public let number: Int
    public let title: String
    public let category: PuzzleCategory
    public let rating: Int
    public let fen: String
    public let orientation: PieceColor
    /// Alternating player move, opponent auto-reply, player move...
    public let solutionLine: [String]
    public let prompt: String
    public let hintText: String
    public let explanation: String
    public let motifTag: String
}

public struct OpeningStep: Identifiable, Hashable, Sendable {
    public let id: String
    public let ply: Int
    public let uci: String
    public let san: String
    public let mover: PieceColor
    public let annotation: String
    public let arrows: [ArrowSpec]
}

public struct ChessOpening: Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let ecoCode: String
    public let side: PieceColor
    public let styleTag: String
    public let difficulty: String
    public let overview: String
    public let keyIdeas: [String]
    public let steps: [OpeningStep]
}

public struct EndgameDrill: Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let subtitle: String
    public let fen: String
    public let playerColor: PieceColor
    public let goalDescription: String
    public let recommendedBot: BotProfile

    public static let allDrills: [EndgameDrill] = [
        EndgameDrill(
            id: "standard",
            title: "Standard Full Game",
            subtitle: "Classic 32-piece starting position",
            fen: ChessPosition.startingFEN,
            playerColor: .white,
            goalDescription: "Play a full game from move 1 with optional Coach Arthur hints.",
            recommendedBot: .clara
        ),
        EndgameDrill(
            id: "drill-kq-vs-k",
            title: "Queen & King Checkmate",
            subtitle: "Box the lone King to the edge",
            fen: "8/8/4k3/8/8/8/3Q4/4K3 w - - 0 1",
            playerColor: .white,
            goalDescription: "Use your Queen to shrink the enemy King's box, then bring your King close to deliver checkmate without stalemating.",
            recommendedBot: .arthur
        ),
        EndgameDrill(
            id: "drill-kr-vs-k",
            title: "Rook & King Checkmate",
            subtitle: "Master the box & opposition technique",
            fen: "8/8/3k4/8/8/8/7R/4K3 w - - 0 1",
            playerColor: .white,
            goalDescription: "Cut off the Black King rank by rank with your Rook, use King opposition, and force checkmate on the edge.",
            recommendedBot: .arthur
        ),
        EndgameDrill(
            id: "drill-two-rooks",
            title: "Two Rooks Ladder Mate",
            subtitle: "Rolling staircase to the back rank",
            fen: "8/8/8/4k3/8/8/R6R/4K3 w - - 0 1",
            playerColor: .white,
            goalDescription: "Alternate your two Rooks rank by rank to push the enemy King smoothly to the 8th rank.",
            recommendedBot: .clara
        ),
        EndgameDrill(
            id: "drill-kp-vs-k",
            title: "King & Pawn Promotion",
            subtitle: "Lead with your King, seize opposition",
            fen: "8/8/4k3/8/4K3/4P3/8/8 w - - 0 1",
            playerColor: .white,
            goalDescription: "Keep your King in front of your e-pawn, gain opposition, promote to a Queen, and finish the mate.",
            recommendedBot: .arthur
        )
    ]
}
