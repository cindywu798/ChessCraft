import Foundation
import SwiftUI

public enum BoardWoodTheme: String, CaseIterable, Identifiable, Codable, Sendable {
    case walnutMaple
    case tournamentFelt
    case oliveBirch

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .walnutMaple: return "Walnut & Maple"
        case .tournamentFelt: return "Tournament Green"
        case .oliveBirch: return "Olive & Birch"
        }
    }

    public var subtitle: String {
        switch self {
        case .walnutMaple: return "Warm hand-oiled walnut and golden maple"
        case .tournamentFelt: return "Classic club green and cream ivory"
        case .oliveBirch: return "Soft Nordic birch with rich olive wood"
        }
    }

    public var lightSquare: Color {
        switch self {
        case .walnutMaple: return Color(red: 0.941, green: 0.855, blue: 0.718) // #F0DAB7
        case .tournamentFelt: return Color(red: 0.933, green: 0.933, blue: 0.824) // #EEEED2
        case .oliveBirch: return Color(red: 0.953, green: 0.910, blue: 0.816) // #F3E8D0
        }
    }

    public var darkSquare: Color {
        switch self {
        case .walnutMaple: return Color(red: 0.710, green: 0.525, blue: 0.384) // #B58662
        case .tournamentFelt: return Color(red: 0.443, green: 0.580, blue: 0.341) // #719457
        case .oliveBirch: return Color(red: 0.561, green: 0.459, blue: 0.345) // #8F7558
        }
    }

    public var frameColor: Color {
        switch self {
        case .walnutMaple: return Color(red: 0.278, green: 0.173, blue: 0.110) // #472C1C
        case .tournamentFelt: return Color(red: 0.180, green: 0.255, blue: 0.165) // #2E412A
        case .oliveBirch: return Color(red: 0.255, green: 0.204, blue: 0.153) // #413427
        }
    }

    public var brassTrim: Color {
        Color(red: 0.796, green: 0.643, blue: 0.353) // #CBA45A
    }
}

public struct AcademyBadge: Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let description: String
    public let iconName: String
    public let isUnlocked: Bool
}

public struct SavedProgress: Codable, Sendable {
    public var completedLessonIDs: Set<String> = []
    public var solvedPuzzleIDs: Set<String> = []
    public var masteredOpeningIDs: Set<String> = []
    public var botWinCounts: [String: Int] = [:]
    public var tacticalRating: Int = 800
    public var currentPuzzleStreak: Int = 0
    public var bestPuzzleStreak: Int = 0
    public var totalXP: Int = 0
    public var activeDays: Set<String> = []

    // Preferences
    public var boardTheme: BoardWoodTheme = .walnutMaple
    public var soundEnabled: Bool = true
    public var hapticsEnabled: Bool = true
    public var showCoordinates: Bool = true
    public var showLegalMoves: Bool = true
    public var coachBlunderAlerts: Bool = true
    public var showEvalBar: Bool = true
}

@MainActor
public final class ProgressStore: ObservableObject {
    private static let storageKey = "com.cindy.ChessCraft.progress.v1"

    @Published public private(set) var data: SavedProgress {
        didSet { save() }
    }

    public init() {
        if let raw = UserDefaults.standard.data(forKey: Self.storageKey),
           let decoded = try? JSONDecoder().decode(SavedProgress.self, from: raw) {
            self.data = decoded
        } else {
            self.data = SavedProgress()
        }
        recordActiveDay()
    }

    private func save() {
        if let encoded = try? JSONEncoder().encode(data) {
            UserDefaults.standard.set(encoded, forKey: Self.storageKey)
        }
    }

    private func recordActiveDay() {
        let fmt = DateFormatter()
        fmt.calendar = Calendar(identifier: .gregorian)
        fmt.dateFormat = "yyyy-MM-dd"
        let today = fmt.string(from: Date())
        if !data.activeDays.contains(today) {
            data.activeDays.insert(today)
        }
    }

    public var boardTheme: BoardWoodTheme {
        get { data.boardTheme }
        set { data.boardTheme = newValue }
    }

    public var soundEnabled: Bool {
        get { data.soundEnabled }
        set { data.soundEnabled = newValue }
    }

    public var hapticsEnabled: Bool {
        get { data.hapticsEnabled }
        set { data.hapticsEnabled = newValue }
    }

    public var showCoordinates: Bool {
        get { data.showCoordinates }
        set { data.showCoordinates = newValue }
    }

    public var showLegalMoves: Bool {
        get { data.showLegalMoves }
        set { data.showLegalMoves = newValue }
    }

    public var coachBlunderAlerts: Bool {
        get { data.coachBlunderAlerts }
        set { data.coachBlunderAlerts = newValue }
    }

    public var showEvalBar: Bool {
        get { data.showEvalBar }
        set { data.showEvalBar = newValue }
    }

    public func isLessonCompleted(_ id: String) -> Bool {
        data.completedLessonIDs.contains(id)
    }

    public func isPuzzleSolved(_ id: String) -> Bool {
        data.solvedPuzzleIDs.contains(id)
    }

    public func isOpeningMastered(_ id: String) -> Bool {
        data.masteredOpeningIDs.contains(id)
    }

    public func markLessonCompleted(_ id: String) {
        let isNew = data.completedLessonIDs.insert(id).inserted
        if isNew {
            data.totalXP += 60
        } else {
            data.totalXP += 10
        }
        recordActiveDay()
    }

    public func recordPuzzleSolved(_ puzzle: ChessPuzzle, usedHint: Bool) {
        let isNew = data.solvedPuzzleIDs.insert(puzzle.id).inserted
        data.currentPuzzleStreak += 1
        data.bestPuzzleStreak = max(data.bestPuzzleStreak, data.currentPuzzleStreak)
        let delta = usedHint ? 6 : 16
        if isNew {
            data.tacticalRating = min(2200, data.tacticalRating + delta)
            data.totalXP += usedHint ? 20 : 40
        } else {
            data.totalXP += 10
        }
        recordActiveDay()
    }

    public func recordPuzzleMistake() {
        data.currentPuzzleStreak = 0
        data.tacticalRating = max(600, data.tacticalRating - 8)
    }

    public func markOpeningMastered(_ id: String) {
        let isNew = data.masteredOpeningIDs.insert(id).inserted
        data.totalXP += isNew ? 80 : 15
        recordActiveDay()
    }

    public func recordBotWin(_ bot: BotProfile) {
        data.botWinCounts[bot.rawValue, default: 0] += 1
        let xp: Int
        switch bot {
        case .pip: xp = 50
        case .clara: xp = 90
        case .arthur: xp = 140
        case .elena: xp = 220
        }
        data.totalXP += xp
        recordActiveDay()
    }

    public func resetAllProgress() {
        let theme = data.boardTheme
        let sound = data.soundEnabled
        let haptics = data.hapticsEnabled
        var fresh = SavedProgress()
        fresh.boardTheme = theme
        fresh.soundEnabled = sound
        fresh.hapticsEnabled = haptics
        data = fresh
        recordActiveDay()
    }

    // MARK: - Derived Academy Metrics

    public var totalBotWins: Int {
        data.botWinCounts.values.reduce(0, +)
    }

    public var academyRankTitle: String {
        switch data.totalXP {
        case 0..<150: return "Woodshop Novice"
        case 150..<450: return "Pawn Explorer"
        case 450..<900: return "Club Tactician"
        case 900..<1500: return "Knight Strategist"
        case 1500..<2400: return "Academy Master"
        default: return "Grand Scholar"
        }
    }

    public var nextRankXP: Int {
        switch data.totalXP {
        case 0..<150: return 150
        case 150..<450: return 450
        case 450..<900: return 900
        case 900..<1500: return 1500
        case 1500..<2400: return 2400
        default: return 3600
        }
    }

    public func completedCount(in chapter: LessonChapter) -> Int {
        LessonCatalog.lessons(in: chapter).filter { data.completedLessonIDs.contains($0.id) }.count
    }

    public var badges: [AcademyBadge] {
        [
            AcademyBadge(
                id: "first-steps",
                title: "First Steps",
                description: "Complete your very first interactive lesson",
                iconName: "figure.walk",
                isUnlocked: !data.completedLessonIDs.isEmpty
            ),
            AcademyBadge(
                id: "piece-master",
                title: "Piece Whisperer",
                description: "Complete all 6 lessons in Meet the Pieces",
                iconName: "checkerboard.rectangle",
                isUnlocked: completedCount(in: .pieces) >= 6
            ),
            AcademyBadge(
                id: "checkmate-artist",
                title: "Checkmate Artist",
                description: "Finish all 5 Essential Checkmates lessons",
                iconName: "crown.fill",
                isUnlocked: completedCount(in: .checkmates) >= 5
            ),
            AcademyBadge(
                id: "tactical-eye",
                title: "Tactical Eye",
                description: "Solve 10 tactical puzzles",
                iconName: "eye.fill",
                isUnlocked: data.solvedPuzzleIDs.count >= 10
            ),
            AcademyBadge(
                id: "hot-streak",
                title: "Sharp Streak",
                description: "Reach a 5-puzzle solving streak",
                iconName: "flame.fill",
                isUnlocked: data.bestPuzzleStreak >= 5
            ),
            AcademyBadge(
                id: "opening-scholar",
                title: "Opening Scholar",
                description: "Master 3 classic chess openings",
                iconName: "compass.drawing",
                isUnlocked: data.masteredOpeningIDs.count >= 3
            ),
            AcademyBadge(
                id: "first-victory",
                title: "First Sparring Win",
                description: "Defeat any Academy AI opponent",
                iconName: "trophy.fill",
                isUnlocked: totalBotWins >= 1
            ),
            AcademyBadge(
                id: "coach-beater",
                title: "Master Challenger",
                description: "Defeat Coach Arthur (1400) or Master Elena (1750)",
                iconName: "star.circle.fill",
                isUnlocked: (data.botWinCounts[BotProfile.arthur.rawValue] ?? 0) > 0 || (data.botWinCounts[BotProfile.elena.rawValue] ?? 0) > 0
            )
        ]
    }
}
