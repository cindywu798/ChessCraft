import Foundation

public enum LessonCatalog {
    public static func lessons(in chapter: LessonChapter) -> [ChessLesson] {
        allLessons.filter { $0.chapter == chapter }
    }

    public static let allLessons: [ChessLesson] = [
        ChessLesson(
            id: "L01",
            number: 1,
            chapter: .pieces,
            title: "The Rook: Straight-Line Power",
            subtitle: "Files, ranks, and open highways",
            durationMinutes: 3,
            orientation: .white,
            intro: "The Rook glides any number of open squares vertically along files or horizontally along ranks. Worth 5 points, Rooks dominate once files open up.",
            keyPrinciple: "Place Rooks on open files and active ranks where no friendly pawns block their sightlines.",
            steps: [
                LessonStep(
                    id: "L01-1",
                    fen: "4k3/8/8/4p3/8/8/8/4R1K1 w - - 0 1",
                    prompt: "Your Rook on e1 lines up with an undefended Black pawn on e5. Slide straight up the e-file to capture it!",
                    expectedMoves: ["e1e5"],
                    opponentReply: nil,
                    hint: "Tap the Rook on e1 and slide straight up to e5.",
                    successMessage: "Clean strike! Capturing on e5 also delivers Check to the Black King on e8 down the open file.",
                    arrows: [ArrowSpec(from: "e1", to: "e5", style: .coachGreen)],
                    highlights: ["e5"]
                ),
                LessonStep(
                    id: "L01-2",
                    fen: "6k1/8/8/r3R3/8/8/8/6K1 w - - 0 1",
                    prompt: "Rooks sweep horizontally too. Capture the Black Rook across the 5th rank!",
                    expectedMoves: ["e5a5"],
                    opponentReply: nil,
                    hint: "Slide your Rook straight left from e5 to a5.",
                    successMessage: "Well played! An unobstructed Rook crosses the entire width of the board in one move.",
                    arrows: [ArrowSpec(from: "e5", to: "a5", style: .coachGreen)],
                    highlights: ["a5"]
                ),
            ]
        ),
        ChessLesson(
            id: "L02",
            number: 2,
            chapter: .pieces,
            title: "The Bishop: Diagonal Slicer",
            subtitle: "Color-bound long-range precision",
            durationMinutes: 3,
            orientation: .white,
            intro: "A Bishop slides diagonally as far as its path stays clear. Each Bishop stays on its starting color for the whole game — one light-squared, one dark-squared.",
            keyPrinciple: "Open long diagonals turn Bishops into board-spanning snipers.",
            steps: [
                LessonStep(
                    id: "L02-1",
                    fen: "6k1/8/5n2/8/8/2B5/8/6K1 w - - 0 1",
                    prompt: "Your dark-squared Bishop on c3 lines up with the Black Knight on f6. Slice up the diagonal to capture it!",
                    expectedMoves: ["c3f6"],
                    opponentReply: nil,
                    hint: "Move the Bishop diagonally from c3 to f6.",
                    successMessage: "Bullseye! Both c3 and f6 are dark squares — a dark-squared Bishop controls dark diagonals across the board.",
                    arrows: [ArrowSpec(from: "c3", to: "f6", style: .coachGreen)],
                    highlights: ["f6"]
                ),
                LessonStep(
                    id: "L02-2",
                    fen: "6k1/p4ppp/8/8/3p4/8/1B3PPP/6K1 w - - 0 1",
                    prompt: "Now use your Bishop from b2 to win the central Black pawn on d4.",
                    expectedMoves: ["b2d4"],
                    opponentReply: nil,
                    hint: "Slide diagonally up-right from b2 to d4.",
                    successMessage: "Excellent! Bishops stationed on b2 or g2 control the longest diagonals on the entire board.",
                    arrows: [ArrowSpec(from: "b2", to: "d4", style: .coachGreen)],
                    highlights: ["d4"]
                ),
            ]
        ),
        ChessLesson(
            id: "L03",
            number: 3,
            chapter: .pieces,
            title: "The Queen: Ruler of the Board",
            subtitle: "Combining Rook and Bishop reach",
            durationMinutes: 3,
            orientation: .white,
            intro: "Worth 9 points, the Queen merges a Rook and a Bishop into one piece. She moves in all 8 straight and diagonal directions.",
            keyPrinciple: "Use the Queen's immense reach to attack multiple targets at once, while keeping her safe from lesser pieces.",
            steps: [
                LessonStep(
                    id: "L03-1",
                    fen: "6k1/5ppp/8/8/3Q4/8/5PPP/6K1 w - - 0 1",
                    prompt: "Use the Queen's straight-line power: glide up the d-file to d8 for an instant checkmate!",
                    expectedMoves: ["d4d8"],
                    opponentReply: nil,
                    hint: "Move the Queen straight up from d4 to d8.",
                    successMessage: "Checkmate! Black's King is trapped behind its own pawns along the 8th rank.",
                    arrows: [ArrowSpec(from: "d4", to: "d8", style: .coachGreen)],
                    highlights: ["d8"]
                ),
                LessonStep(
                    id: "L03-2",
                    fen: "r5k1/5ppp/8/8/4Q3/8/5PPP/6K1 w - - 0 1",
                    prompt: "Now unleash the Queen's diagonal reach! Capture the undefended Black Rook on a8.",
                    expectedMoves: ["e4a8"],
                    opponentReply: nil,
                    hint: "Slide diagonally up-left from e4 all the way to a8.",
                    successMessage: "Decisive! That single diagonal strike captures a Rook AND delivers checkmate.",
                    arrows: [ArrowSpec(from: "e4", to: "a8", style: .coachGreen)],
                    highlights: ["a8"]
                ),
            ]
        ),
        ChessLesson(
            id: "L04",
            number: 4,
            chapter: .pieces,
            title: "The King: Protect the Crown",
            subtitle: "One square at a time, never into danger",
            durationMinutes: 3,
            orientation: .white,
            intro: "The King steps one square in any direction, but may never move onto an attacked square. Keep him sheltered early, then activate him in the endgame.",
            keyPrinciple: "The King cannot step into check — and two Kings can never stand on adjacent squares.",
            steps: [
                LessonStep(
                    id: "L04-1",
                    fen: "7k/8/8/8/3p4/4K3/8/8 w - - 0 1",
                    prompt: "An undefended pawn sits right next to your King on d4. Step diagonally to capture it.",
                    expectedMoves: ["e3d4"],
                    opponentReply: nil,
                    hint: "Move your King one square diagonally from e3 to d4.",
                    successMessage: "Well done! Once most pieces are traded, an active King becomes a match-winning force.",
                    arrows: [ArrowSpec(from: "e3", to: "d4", style: .coachGreen)],
                    highlights: ["d4"]
                ),
                LessonStep(
                    id: "L04-2",
                    fen: "4r2k/8/8/8/8/8/5P2/4K3 w - - 0 1",
                    prompt: "Black's Rook on e8 puts your King in Check! Step off the e-file to f1 behind your pawn shield.",
                    expectedMoves: ["e1f1"],
                    opponentReply: nil,
                    hint: "Move your King one square right from e1 to f1.",
                    successMessage: "Safe! Notice e2 was illegal because the Black Rook controls the entire e-file.",
                    arrows: [ArrowSpec(from: "e8", to: "e1", style: .dangerRed), ArrowSpec(from: "e1", to: "f1", style: .coachGreen)],
                    highlights: ["f1"]
                ),
            ]
        ),
        ChessLesson(
            id: "L05",
            number: 5,
            chapter: .pieces,
            title: "The Knight: The L-Shape Leaper",
            subtitle: "Jumping obstacles and flipping colors",
            durationMinutes: 4,
            orientation: .white,
            intro: "Knights jump in an L-shape: 2 squares along one axis and 1 square perpendicular. They are the ONLY pieces that leap over others, always switching square colors.",
            keyPrinciple: "Keep Knights near the center — a central Knight controls 8 squares, while a corner Knight controls only 2.",
            steps: [
                LessonStep(
                    id: "L05-1",
                    fen: "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1",
                    prompt: "Even behind a full row of pawns, your g1 Knight can jump right into the game! Develop it to f3.",
                    expectedMoves: ["g1f3"],
                    opponentReply: nil,
                    hint: "Jump from g1 up two squares and left one square to f3.",
                    successMessage: "Great development! Nf3 leaps cleanly over your pawns and eyes central squares d4 and e5.",
                    arrows: [ArrowSpec(from: "g1", to: "f3", style: .coachGreen)],
                    highlights: ["f3"]
                ),
                LessonStep(
                    id: "L05-2",
                    fen: "6k1/8/3p4/8/4N3/8/8/6K1 w - - 0 1",
                    prompt: "Leap from e4 in an L-shape to capture the Black pawn on d6.",
                    expectedMoves: ["e4d6"],
                    opponentReply: nil,
                    hint: "Jump two squares up and one square left: e4 to d6.",
                    successMessage: "Precision leap! Notice e4 is a light square and d6 is a dark square — Knights flip colors every single move.",
                    arrows: [ArrowSpec(from: "e4", to: "d6", style: .coachGreen)],
                    highlights: ["d6"]
                ),
            ]
        ),
        ChessLesson(
            id: "L06",
            number: 6,
            chapter: .pieces,
            title: "The Pawn: Soul of Chess",
            subtitle: "Forward marches and diagonal captures",
            durationMinutes: 4,
            orientation: .white,
            intro: "Pawns march straight forward 1 square (or 2 on their very first move), capture 1 square diagonally forward, and never retreat.",
            keyPrinciple: "Pawns are the skeleton of your position — push central pawns early to claim space for your pieces.",
            steps: [
                LessonStep(
                    id: "L06-1",
                    fen: "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1",
                    prompt: "Start with chess's most famous first move: push your King's pawn two squares from e2 to e4!",
                    expectedMoves: ["e2e4"],
                    opponentReply: nil,
                    hint: "Tap the pawn on e2 and advance it two squares to e4.",
                    successMessage: "1. e4! This single push stakes a claim in the center and opens diagonals for your Queen and f1 Bishop.",
                    arrows: [ArrowSpec(from: "e2", to: "e4", style: .coachGreen)],
                    highlights: ["e4"]
                ),
                LessonStep(
                    id: "L06-2",
                    fen: "6k1/8/8/3p4/4P3/8/8/6K1 w - - 0 1",
                    prompt: "Pawns capture one square diagonally forward. Capture Black's d5 pawn with your e4 pawn!",
                    expectedMoves: ["e4d5"],
                    opponentReply: nil,
                    hint: "Move your e4 pawn diagonally up-left onto d5.",
                    successMessage: "Textbook capture! Pawns cannot capture straight ahead — only diagonally.",
                    arrows: [ArrowSpec(from: "e4", to: "d5", style: .coachGreen)],
                    highlights: ["d5"]
                ),
            ]
        ),
        ChessLesson(
            id: "L07",
            number: 7,
            chapter: .specialRules,
            title: "Check! Defending the King",
            subtitle: "Capture, Block, or Run (C-B-R)",
            durationMinutes: 4,
            orientation: .white,
            intro: "When your King is in Check, you must answer immediately using one of three escapes: Capture the checking piece, Block the attack line, or Run with the King.",
            keyPrinciple: "Check C-B-R in order: Capturing often wins a free piece, Blocking keeps your King sheltered, and Running is your fallback.",
            steps: [
                LessonStep(
                    id: "L07-1",
                    fen: "6k1/8/8/8/1b6/8/1R6/4K3 w - - 0 1",
                    prompt: "CAPTURE: Black's Bishop on b4 checks your King on e1! Capture the attacker right away with your Rook.",
                    expectedMoves: ["b2b4"],
                    opponentReply: nil,
                    hint: "Move your Rook on b2 straight up to capture the Bishop on b4.",
                    successMessage: "Best defense! Capturing the checking piece eliminates the threat and wins a free Bishop.",
                    arrows: [ArrowSpec(from: "b4", to: "e1", style: .dangerRed), ArrowSpec(from: "b2", to: "b4", style: .coachGreen)],
                    highlights: ["b4"]
                ),
                LessonStep(
                    id: "L07-2",
                    fen: "4r1k1/8/8/8/8/8/2B5/4K3 w - - 0 1",
                    prompt: "BLOCK: Black's Rook on e8 checks your King! You can't capture it, so block the e-file with your Bishop.",
                    expectedMoves: ["c2e4"],
                    opponentReply: nil,
                    hint: "Slide your Bishop diagonally from c2 to e4 to shield your King.",
                    successMessage: "Smart shield! Blocking works against sliding pieces (Queen, Rook, Bishop) — though remember, a Knight check can never be blocked.",
                    arrows: [ArrowSpec(from: "e8", to: "e1", style: .dangerRed), ArrowSpec(from: "c2", to: "e4", style: .coachGreen)],
                    highlights: ["e4"]
                ),
                LessonStep(
                    id: "L07-3",
                    fen: "6k1/8/8/8/8/5n2/8/4K3 w - - 0 1",
                    prompt: "RUN: A Knight on f3 checks your King! Since Knights jump over blockers and nothing can capture it, move your King safely to f1.",
                    expectedMoves: ["e1f1", "e1e2", "e1d1", "e1f2"],
                    opponentReply: nil,
                    hint: "Step your King to any safe adjacent square such as f1.",
                    successMessage: "Escaped cleanly! Always remember: Knight checks can only be captured or dodged, never blocked.",
                    arrows: [ArrowSpec(from: "f3", to: "e1", style: .dangerRed), ArrowSpec(from: "e1", to: "f1", style: .coachGreen)],
                    highlights: ["f1"]
                ),
            ]
        ),
        ChessLesson(
            id: "L08",
            number: 8,
            chapter: .specialRules,
            title: "Checkmate vs. Stalemate",
            subtitle: "Winning cleanly without giving away a draw",
            durationMinutes: 4,
            orientation: .white,
            intro: "Checkmate means the enemy King is in Check with ZERO legal moves (you win!). Stalemate means the enemy is NOT in Check yet has ZERO legal moves (an instant Draw!).",
            keyPrinciple: "When completely winning, keep giving Checks or leave the enemy King a safe breathing square until you deliver Checkmate.",
            steps: [
                LessonStep(
                    id: "L08-1",
                    fen: "7k/5Q2/5K2/8/8/8/8/8 w - - 0 1",
                    prompt: "Careful! Moving Qg6 or Qf8 without check? No, Qf8 is check, while Qg6 leaves Black with no moves — Stalemate! Deliver Checkmate on g7 instead.",
                    expectedMoves: ["f7g7"],
                    opponentReply: nil,
                    hint: "Move your Queen from f7 to g7, protected by your King on f6.",
                    successMessage: "Checkmate! Your King guards g7 so Black can't capture the Queen, and h7/g8 are completely covered.",
                    arrows: [ArrowSpec(from: "f7", to: "g7", style: .coachGreen), ArrowSpec(from: "f6", to: "g7", style: .tacticGold)],
                    highlights: ["g7"]
                ),
                LessonStep(
                    id: "L08-2",
                    fen: "k7/2Q5/2K5/8/8/8/8/8 w - - 0 1",
                    prompt: "Finish the game cleanly! Avoid stalemate and deliver Checkmate in one move.",
                    expectedMoves: ["c7b7", "c7c8", "c7b8", "c7a7"],
                    opponentReply: nil,
                    hint: "Slide your Queen to b7 (guarded by your King on c6) for checkmate!",
                    successMessage: "Clean checkmate! Checking the enemy King guarantees you will never accidentally cause a stalemate.",
                    arrows: [ArrowSpec(from: "c7", to: "b7", style: .coachGreen)],
                    highlights: ["b7"]
                ),
            ]
        ),
        ChessLesson(
            id: "L09",
            number: 9,
            chapter: .specialRules,
            title: "Castling to Safety",
            subtitle: "The only two-piece move in chess",
            durationMinutes: 4,
            orientation: .white,
            intro: "Castling moves your King 2 squares toward a Rook while the Rook hops over to the other side. Neither piece may have moved before, squares between must be empty, and the King cannot castle out of, through, or into Check.",
            keyPrinciple: "Castle early (usually by move 10) to tuck your King behind pawns and activate your Rook simultaneously.",
            steps: [
                LessonStep(
                    id: "L09-1",
                    fen: "r1bqk2r/pppp1ppp/2n2n2/2b1p3/2B1P3/5N2/PPPP1PPP/RNBQK2R w KQkq - 4 4",
                    prompt: "Your Kingside path between e1 and h1 is completely clear! Move your King two squares right (e1 to g1) to Castle Kingside (O-O).",
                    expectedMoves: ["e1g1"],
                    opponentReply: nil,
                    hint: "Tap your King on e1 and tap g1 — the h1 Rook will automatically hop to f1.",
                    successMessage: "O-O! In a single turn your King is sheltered behind f2-g2-h2 and your Rook enters the center.",
                    arrows: [ArrowSpec(from: "e1", to: "g1", style: .coachGreen)],
                    highlights: ["g1"]
                ),
                LessonStep(
                    id: "L09-2",
                    fen: "r3k2r/pppq1ppp/2npbn2/4p3/4P3/2NPBN2/PPPQ1PPP/R3K2R w KQkq - 6 8",
                    prompt: "Now practice Queenside Castling (O-O-O)! Move your King two squares left from e1 to c1.",
                    expectedMoves: ["e1c1"],
                    opponentReply: nil,
                    hint: "Tap your King on e1 and move two squares left to c1.",
                    successMessage: "O-O-O! Queenside castling automatically lands your Rook on the central d1 file, immediately aiming at Black's Queen.",
                    arrows: [ArrowSpec(from: "e1", to: "c1", style: .coachGreen)],
                    highlights: ["c1"]
                ),
            ]
        ),
        ChessLesson(
            id: "L10",
            number: 10,
            chapter: .specialRules,
            title: "En Passant Capture",
            subtitle: "Catching a passing pawn in flight",
            durationMinutes: 4,
            orientation: .white,
            intro: "When an enemy pawn uses its two-square initial leap to land directly beside your pawn on the 5th rank, you may capture it on the very next turn as if it had moved only one square.",
            keyPrinciple: "En passant ('in passing') is available ONLY on the immediate next move — wait one turn and the chance disappears!",
            steps: [
                LessonStep(
                    id: "L10-1",
                    fen: "rnbqkbnr/ppp1p1pp/8/3pPp2/8/8/PPPP1PPP/RNBQKBNR w KQkq f6 0 3",
                    prompt: "Black just pushed f7–f5 right past your e5 pawn! Capture it en passant by moving your e5 pawn diagonally onto f6.",
                    expectedMoves: ["e5f6"],
                    opponentReply: nil,
                    hint: "Tap your pawn on e5 and move diagonally to the empty square f6.",
                    successMessage: "En passant! Your pawn lands on f6 and the Black f5 pawn is lifted right off the board.",
                    arrows: [ArrowSpec(from: "e5", to: "f6", style: .coachGreen)],
                    highlights: ["f6"]
                ),
                LessonStep(
                    id: "L10-2",
                    fen: "6k1/pp3ppp/8/2pP4/8/8/PP3PPP/6K1 w - c6 0 1",
                    prompt: "Black just pushed c7–c5 to dodge your d5 pawn! Capture en passant onto c6 to create a passed pawn.",
                    expectedMoves: ["d5c6"],
                    opponentReply: nil,
                    hint: "Move your d5 pawn diagonally up-left onto c6.",
                    successMessage: "Brilliant! Now your c6 pawn has a clear road toward promotion.",
                    arrows: [ArrowSpec(from: "d5", to: "c6", style: .coachGreen)],
                    highlights: ["c6"]
                ),
            ]
        ),
        ChessLesson(
            id: "L11",
            number: 11,
            chapter: .specialRules,
            title: "Pawn Promotion Power",
            subtitle: "Crowning a new Queen or a tactical Knight",
            durationMinutes: 4,
            orientation: .white,
            intro: "When a pawn reaches the far edge of the board, it immediately promotes into a Queen, Rook, Bishop, or Knight — you can even own two or more Queens at once!",
            keyPrinciple: "Promote to a Queen 95% of the time, but check Knight underpromotion when a Knight fork or check wins immediately.",
            steps: [
                LessonStep(
                    id: "L11-1",
                    fen: "6k1/3P4/8/8/8/8/8/6K1 w - - 0 1",
                    prompt: "Push your d7 pawn to d8 and promote it to a Queen!",
                    expectedMoves: ["d7d8q"],
                    opponentReply: nil,
                    hint: "Move the d7 pawn to d8 and choose Queen in the promotion picker.",
                    successMessage: "Long live the Queen! Promoting to a Queen instantly gives you overwhelming material.",
                    arrows: [ArrowSpec(from: "d7", to: "d8", style: .coachGreen)],
                    highlights: ["d8"]
                ),
                LessonStep(
                    id: "L11-2",
                    fen: "2q3k1/3P4/6K1/8/8/8/8/8 w - - 0 1",
                    prompt: "You can also promote by capturing diagonally! Capture Black's Queen on c8 and promote to a new Queen.",
                    expectedMoves: ["d7c8q"],
                    opponentReply: nil,
                    hint: "Move your d7 pawn diagonally to c8 and pick Queen.",
                    successMessage: "Double swing! You captured Black's Queen AND crowned your own on the very same move.",
                    arrows: [ArrowSpec(from: "d7", to: "c8", style: .coachGreen)],
                    highlights: ["c8"]
                ),
            ]
        ),
        ChessLesson(
            id: "L12",
            number: 12,
            chapter: .checkmates,
            title: "Back-Rank Checkmate",
            subtitle: "Punishing a King walled in by its own pawns",
            durationMinutes: 4,
            orientation: .white,
            intro: "A castled King sheltered behind three unmoved pawns (f7-g7-h7) has no escape forward. If the 8th rank is unguarded, a single Rook or Queen ends the game!",
            keyPrinciple: "Always watch both back ranks — create a tiny breathing hole ('luft', like h3) before enemy Rooks invade!",
            steps: [
                LessonStep(
                    id: "L12-1",
                    fen: "6k1/5ppp/8/8/8/8/5PPP/3R2K1 w - - 0 1",
                    prompt: "Black's pawns on f7, g7, and h7 lock their own King onto the 8th rank. Deliver Back-Rank Checkmate!",
                    expectedMoves: ["d1d8"],
                    opponentReply: nil,
                    hint: "Slide your Rook straight up to d8.",
                    successMessage: "Checkmate! The Black King has zero escape squares because its own pawns act like prison bars.",
                    arrows: [ArrowSpec(from: "d1", to: "d8", style: .coachGreen)],
                    highlights: ["d8"]
                ),
                LessonStep(
                    id: "L12-2",
                    fen: "r5k1/5ppp/8/8/8/8/3R1PPP/3R2K1 w - - 0 1",
                    prompt: "Black's Rook on a8 guards the 8th rank, but your doubled Rooks outnumber it 2-to-1! Invade with Rd8+ first.",
                    expectedMoves: ["d2d8"],
                    opponentReply: "a8d8",
                    hint: "Move the front Rook from d2 to d8 to force Black's Rook to trade.",
                    successMessage: "Black had to capture on d8 — now your second Rook finishes the job!",
                    arrows: [ArrowSpec(from: "d2", to: "d8", style: .coachGreen)],
                    highlights: ["d8"]
                ),
                LessonStep(
                    id: "L12-3",
                    fen: "3r2k1/5ppp/8/8/8/8/5PPP/3R2K1 w - - 0 1",
                    prompt: "Now recapture on d8 with your remaining Rook for Checkmate!",
                    expectedMoves: ["d1d8"],
                    opponentReply: nil,
                    hint: "Capture the Black Rook on d8 with your d1 Rook.",
                    successMessage: "Checkmate! Doubled Rooks on an open file are an unstoppable battering ram.",
                    arrows: [ArrowSpec(from: "d1", to: "d8", style: .coachGreen)],
                    highlights: ["d8"]
                ),
            ]
        ),
        ChessLesson(
            id: "L13",
            number: 13,
            chapter: .checkmates,
            title: "Queen & King Checkmate",
            subtitle: "The helper-king kiss of death",
            durationMinutes: 4,
            orientation: .white,
            intro: "A Queen alone cannot checkmate a King because the King would simply capture her. Bring your own King close so he protects the Queen right in front of the enemy King!",
            keyPrinciple: "Pin the enemy King to an edge, walk your King up to support, and deliver the protected Queen mate.",
            steps: [
                LessonStep(
                    id: "L13-1",
                    fen: "4k3/8/4K3/2Q5/8/8/8/8 w - - 0 1",
                    prompt: "Your King on e6 directly opposes Black's King on e8, guarding d7, e7, and f7. Slide your Queen diagonally to e7 for Checkmate!",
                    expectedMoves: ["c5e7", "c5c8", "c5f8"],
                    opponentReply: nil,
                    hint: "Slide your Queen diagonally from c5 to e7 right in front of Black's King — your King on e6 protects her!",
                    successMessage: "Textbook Helper-King Checkmate! Black cannot capture your Queen on e7 because your King guards that square.",
                    arrows: [ArrowSpec(from: "c5", to: "e7", style: .coachGreen), ArrowSpec(from: "e6", to: "e7", style: .tacticGold)],
                    highlights: ["e7"]
                ),
                LessonStep(
                    id: "L13-2",
                    fen: "8/8/8/5K1k/8/8/8/6Q1 w - - 0 1",
                    prompt: "Black's King is pushed to the edge on h5, and your King stands ready on f5. Deliver the protected Queen checkmate!",
                    expectedMoves: ["g1g5", "g1h2", "g1h1"],
                    opponentReply: nil,
                    hint: "Slide your Queen straight up to g5 — your King on f5 guards g5 and takes away g6 and g4!",
                    successMessage: "Flawless! Notice how the King + Queen work as a team along any edge of the board.",
                    arrows: [ArrowSpec(from: "g1", to: "g5", style: .coachGreen), ArrowSpec(from: "f5", to: "g5", style: .tacticGold)],
                    highlights: ["g5"]
                ),
            ]
        ),
        ChessLesson(
            id: "L14",
            number: 14,
            chapter: .checkmates,
            title: "Two-Rook Ladder Mate",
            subtitle: "Rolling your Rooks like a staircase",
            durationMinutes: 4,
            orientation: .white,
            intro: "With two Rooks against a lone King, you don't even need your own King! One Rook acts as a wall cutting off a rank while the other Rook delivers Check, pushing the enemy King step by step off the board.",
            keyPrinciple: "Leapfrog your two Rooks one rank at a time: one Rook builds the fence, the other pushes the King back.",
            steps: [
                LessonStep(
                    id: "L14-1",
                    fen: "8/4k3/R7/8/8/8/1R6/4K3 w - - 0 1",
                    prompt: "Your a6 Rook builds an invisible wall along the 6th rank. Leapfrog your b2 Rook up to the 7th rank to force the King to the back edge!",
                    expectedMoves: ["b2b7"],
                    opponentReply: "e7f8",
                    hint: "Move your b2 Rook straight up to b7.",
                    successMessage: "Step 1 complete! The Black King is forced onto the 8th rank with nowhere to go back.",
                    arrows: [ArrowSpec(from: "a6", to: "h6", style: .tacticGold), ArrowSpec(from: "b2", to: "b7", style: .coachGreen)],
                    highlights: ["b7"]
                ),
                LessonStep(
                    id: "L14-2",
                    fen: "5k2/1R6/R7/8/8/8/8/4K3 w - - 0 1",
                    prompt: "Now your b7 Rook holds the 7th-rank fence! Leapfrog the a6 Rook to the 8th rank for Checkmate!",
                    expectedMoves: ["a6a8"],
                    opponentReply: nil,
                    hint: "Slide your a6 Rook straight up to a8.",
                    successMessage: "Ladder Checkmate! Master this simple leapfrog and you'll convert winning endgames effortlessly.",
                    arrows: [ArrowSpec(from: "b7", to: "h7", style: .tacticGold), ArrowSpec(from: "a6", to: "a8", style: .coachGreen)],
                    highlights: ["a8"]
                ),
            ]
        ),
        ChessLesson(
            id: "L15",
            number: 15,
            chapter: .checkmates,
            title: "Smothered Mate",
            subtitle: "The Knight's unforgettable ambush",
            durationMinutes: 4,
            orientation: .white,
            intro: "When a King is completely hemmed in ('smothered') by its own pieces in the corner, a single leaping Knight delivers Checkmate — because no piece can block a Knight!",
            keyPrinciple: "Watch for cramped corner Kings: if all escape squares are occupied by friendly pieces, a Knight check can end the game instantly.",
            steps: [
                LessonStep(
                    id: "L15-1",
                    fen: "6rk/6pp/8/6N1/8/8/5PPP/6K1 w - - 0 1",
                    prompt: "Black's King on h8 is trapped by its own g8 Rook and g7/h7 pawns. Jump your Knight to f7 for Smothered Checkmate!",
                    expectedMoves: ["g5f7"],
                    opponentReply: nil,
                    hint: "Jump your Knight from g5 to f7.",
                    successMessage: "Smothered Checkmate! Black's own pieces block every escape square, and nothing can capture your Knight.",
                    arrows: [ArrowSpec(from: "g5", to: "f7", style: .coachGreen)],
                    highlights: ["f7"]
                ),
                LessonStep(
                    id: "L15-2",
                    fen: "5r1k/6pp/7N/3Q4/8/8/5PPP/6K1 w - - 0 1",
                    prompt: "The famous Philidor Legacy! Sacrifice your Queen on g8 to FORCE Black's Rook to seal the King's coffin!",
                    expectedMoves: ["d5g8"],
                    opponentReply: "f8g8",
                    hint: "Play Qg8+! Your Knight on h6 protects g8 so Black's King cannot take — only the Rook can capture.",
                    successMessage: "Rxg8 was completely forced! Now Black's King is completely smothered...",
                    arrows: [ArrowSpec(from: "d5", to: "g8", style: .coachGreen), ArrowSpec(from: "h6", to: "g8", style: .tacticGold)],
                    highlights: ["g8"]
                ),
                LessonStep(
                    id: "L15-3",
                    fen: "6rk/6pp/7N/8/8/8/5PPP/6K1 w - - 0 1",
                    prompt: "Finish the masterpiece! Leap your Knight to f7 for Smothered Checkmate!",
                    expectedMoves: ["h6f7"],
                    opponentReply: nil,
                    hint: "Jump your Knight from h6 to f7.",
                    successMessage: "Bravo!! Queen sacrifice into Smothered Mate — one of the most celebrated combinations in all of chess.",
                    arrows: [ArrowSpec(from: "h6", to: "f7", style: .coachGreen)],
                    highlights: ["f7"]
                ),
            ]
        ),
        ChessLesson(
            id: "L16",
            number: 16,
            chapter: .checkmates,
            title: "Scholar's Mate & How to Stop It",
            subtitle: "Spotting and crushing the f7 attack",
            durationMinutes: 5,
            orientation: .white,
            intro: "At the start of a chess game, the f7 (and f2) pawn is guarded ONLY by the King. Scholar's Mate aims both Queen and Bishop at f7 — learn to recognize it AND calmly defeat it!",
            keyPrinciple: "Always watch your f2/f7 square! Against an early Queen attack, defend calmly and gain free tempo attacking the Queen.",
            steps: [
                LessonStep(
                    id: "L16-1",
                    fen: "r1bqkb1r/pppp1ppp/2n2n2/4p2Q/2B1P3/8/PPPP1PPP/RNB1K1NR w KQkq - 4 4",
                    prompt: "Black missed the threat on f7! Your Queen on h5 and Bishop on c4 both target f7. Capture f7 with your Queen for Checkmate!",
                    expectedMoves: ["h5f7"],
                    opponentReply: nil,
                    hint: "Capture on f7 with your Queen — your c4 Bishop protects her.",
                    successMessage: "Scholar's Mate! Notice how the King can't capture on f7 because the c4 Bishop defends it.",
                    arrows: [ArrowSpec(from: "h5", to: "f7", style: .coachGreen), ArrowSpec(from: "c4", to: "f7", style: .tacticGold)],
                    highlights: ["f7"]
                ),
                LessonStep(
                    id: "L16-2",
                    fen: "r1bqkbnr/pppp1ppp/2n5/4p2Q/2B1P3/8/PPPP1PPP/RNB1K1NR b KQkq - 3 3",
                    prompt: "Now YOU are Black defending against Scholar's Mate! Don't panic — push g7–g6 to block the Queen's path and attack her at the same time!",
                    expectedMoves: ["g7g6"],
                    opponentReply: nil,
                    hint: "Push the g7 pawn one square forward to g6.",
                    successMessage: "Ice-cold defense! g6 blocks the f7 mate AND forces White's Queen to retreat while you develop smoothly.",
                    arrows: [ArrowSpec(from: "h5", to: "f7", style: .dangerRed), ArrowSpec(from: "g7", to: "g6", style: .coachGreen)],
                    highlights: ["g6"]
                ),
            ]
        ),
        ChessLesson(
            id: "L17",
            number: 17,
            chapter: .tactics,
            title: "The Knight Fork",
            subtitle: "Attacking two royal targets at once",
            durationMinutes: 4,
            orientation: .white,
            intro: "A Fork is a double attack by one piece against two (or more) enemy targets simultaneously. Knights are the ultimate forking machines because neither target can block a Knight!",
            keyPrinciple: "Look for enemy King, Queen, and Rooks sitting on the same color squares — they are prime Knight fork targets!",
            steps: [
                LessonStep(
                    id: "L17-1",
                    fen: "r3k3/ppp2ppp/8/3N4/8/8/PPP2PPP/4R1K1 w - - 0 1",
                    prompt: "Black's King on e8 and Rook on a8 both stand on light squares. Jump your Knight to c7 to fork BOTH with Check!",
                    expectedMoves: ["d5c7"],
                    opponentReply: "e8d7",
                    hint: "Leap your Knight from d5 to c7, checking the King and attacking the a8 Rook.",
                    successMessage: "Royal Fork! Black's King must flee the check, leaving the Rook defenseless.",
                    arrows: [ArrowSpec(from: "d5", to: "c7", style: .coachGreen), ArrowSpec(from: "c7", to: "e8", style: .tacticGold), ArrowSpec(from: "c7", to: "a8", style: .tacticGold)],
                    highlights: ["c7"]
                ),
                LessonStep(
                    id: "L17-2",
                    fen: "r7/ppNk1ppp/8/8/8/8/PPP2PPP/4R1K1 w - - 1 2",
                    prompt: "Black's King had to dodge to d7. Now collect the free Rook on a8!",
                    expectedMoves: ["c7a8"],
                    opponentReply: nil,
                    hint: "Jump your Knight from c7 to capture the Rook on a8.",
                    successMessage: "Clean +5 material win! Forks with Check are almost impossible to defend.",
                    arrows: [ArrowSpec(from: "c7", to: "a8", style: .coachGreen)],
                    highlights: ["a8"]
                ),
            ]
        ),
        ChessLesson(
            id: "L18",
            number: 18,
            chapter: .tactics,
            title: "The Royal Pin",
            subtitle: "Freezing an enemy piece in its tracks",
            durationMinutes: 4,
            orientation: .white,
            intro: "A Pin happens when a sliding piece (Bishop, Rook, or Queen) attacks an enemy piece that CANNOT move without exposing a more valuable piece (or the King!) behind it.",
            keyPrinciple: "PP on the PP — Put Pressure on the Pinned Piece! A pinned defender is frozen and ripe to be piled on.",
            steps: [
                LessonStep(
                    id: "L18-1",
                    fen: "4k3/4r3/8/8/8/8/8/2R3K1 w - - 0 1",
                    prompt: "Black's Rook on e7 sits directly in front of the Black King on e8. Slide your Rook to e1 to pin it to the King!",
                    expectedMoves: ["c1e1"],
                    opponentReply: nil,
                    hint: "Move your Rook from c1 to e1 along the 1st rank.",
                    successMessage: "Absolute Pin! Black's Rook is legally forbidden from leaving the e-file, and since it's undefended you'll win it next move!",
                    arrows: [ArrowSpec(from: "c1", to: "e1", style: .coachGreen), ArrowSpec(from: "e1", to: "e8", style: .tacticGold)],
                    highlights: ["e1"]
                ),
                LessonStep(
                    id: "L18-2",
                    fen: "7k/6q1/8/8/8/2B5/5PPP/6K1 w - - 0 1",
                    prompt: "Look! Your Bishop on c3 ALREADY pins Black's Queen on g7 to the King on h8 — Black's Queen can't step off the diagonal! Capture the pinned Queen now.",
                    expectedMoves: ["c3g7"],
                    opponentReply: nil,
                    hint: "Slide your Bishop along the a1–h8 diagonal to capture Black's Queen on g7.",
                    successMessage: "Surgical! Long-diagonal pins against a cornered King win countless games.",
                    arrows: [ArrowSpec(from: "c3", to: "g7", style: .coachGreen), ArrowSpec(from: "c3", to: "h8", style: .tacticGold)],
                    highlights: ["g7"]
                ),
            ]
        ),
        ChessLesson(
            id: "L19",
            number: 19,
            chapter: .tactics,
            title: "The Skewer",
            subtitle: "Reverse-pinning through the King or Queen",
            durationMinutes: 4,
            orientation: .white,
            intro: "A Skewer is the twin of a Pin: you attack a HIGH-value piece (like the King or Queen) so it MUST step out of the way, exposing a valuable piece behind it!",
            keyPrinciple: "Whenever the opponent's King and Rook or Queen align on a rank, file, or diagonal, check for a Skewer!",
            steps: [
                LessonStep(
                    id: "L19-1",
                    fen: "4k2r/8/8/8/8/8/8/R5K1 w - - 0 1",
                    prompt: "Black's King on e8 and Rook on h8 sit on the exact same 8th rank! Check the King from a8 to skewer through to the Rook!",
                    expectedMoves: ["a1a8"],
                    opponentReply: "e8d7",
                    hint: "Slide your Rook straight up from a1 to a8.",
                    successMessage: "Classic Skewer! Black's King had to step aside, leaving the h8 Rook completely exposed.",
                    arrows: [ArrowSpec(from: "a1", to: "a8", style: .coachGreen), ArrowSpec(from: "a8", to: "h8", style: .tacticGold)],
                    highlights: ["a8"]
                ),
                LessonStep(
                    id: "L19-2",
                    fen: "R6r/3k4/8/8/8/8/8/6K1 w - - 1 2",
                    prompt: "Sweep right across the 8th rank and capture the skewered Rook on h8!",
                    expectedMoves: ["a8h8"],
                    opponentReply: nil,
                    hint: "Slide your Rook from a8 all the way to h8.",
                    successMessage: "Boom! Pin = cheaper piece in front; Skewer = more valuable piece in front.",
                    arrows: [ArrowSpec(from: "a8", to: "h8", style: .coachGreen)],
                    highlights: ["h8"]
                ),
            ]
        ),
        ChessLesson(
            id: "L20",
            number: 20,
            chapter: .tactics,
            title: "Discovered Attack",
            subtitle: "Unleashing a hidden battery",
            durationMinutes: 4,
            orientation: .white,
            intro: "A Discovered Attack occurs when moving one piece clears the line for a Rook, Bishop, or Queen waiting behind it. When the uncovered attack is Check, the front piece gets a free strike!",
            keyPrinciple: "A Discovered Check lets your moving piece attack almost anything with impunity because the opponent must answer the Check first.",
            steps: [
                LessonStep(
                    id: "L20-1",
                    fen: "4k3/8/8/q3B3/8/8/5PPP/4R1K1 w - - 0 1",
                    prompt: "Your Rook on e1 lines up with Black's King behind your Bishop on e5! Move your Bishop to c7 to attack Black's Queen on a5 while unleashing a Discovered Check from your Rook!",
                    expectedMoves: ["e5c7"],
                    opponentReply: "e8d7",
                    hint: "Move your Bishop from e5 to c7 — it attacks the a5 Queen while revealing Check from e1!",
                    successMessage: "Discovered Check! Black's King had to escape check first, leaving the Queen helpless on a5.",
                    arrows: [ArrowSpec(from: "e5", to: "c7", style: .coachGreen), ArrowSpec(from: "e1", to: "e8", style: .tacticGold), ArrowSpec(from: "c7", to: "a5", style: .tacticGold)],
                    highlights: ["c7"]
                ),
                LessonStep(
                    id: "L20-2",
                    fen: "8/2Bk4/8/q7/8/8/5PPP/4R1K1 w - - 1 2",
                    prompt: "Now capture the stranded Black Queen on a5!",
                    expectedMoves: ["c7a5"],
                    opponentReply: nil,
                    hint: "Slide your Bishop from c7 to capture the Queen on a5.",
                    successMessage: "Clean Queen win! That's the magic of lining up a hidden battery toward the enemy King.",
                    arrows: [ArrowSpec(from: "c7", to: "a5", style: .coachGreen)],
                    highlights: ["a5"]
                ),
            ]
        ),
        ChessLesson(
            id: "L21",
            number: 21,
            chapter: .tactics,
            title: "Removing the Defender",
            subtitle: "Knock out the sole bodyguard",
            durationMinutes: 4,
            orientation: .white,
            intro: "A target guarded by a single defender isn't truly safe. If you capture that defender first, the piece behind it is left hanging!",
            keyPrinciple: "Always count defenders: eliminating a key bodyguard with a trade often wins a free piece on the very next move.",
            steps: [
                LessonStep(
                    id: "L21-1",
                    fen: "6k1/5ppp/5n2/3r2B1/8/8/3Q1PPP/6K1 w - - 0 1",
                    prompt: "Black's Rook on d5 is guarded ONLY by the Knight on f6. Remove that defender right now with Bxf6!",
                    expectedMoves: ["g5f6"],
                    opponentReply: "g7f6",
                    hint: "Capture the Knight on f6 with your g5 Bishop.",
                    successMessage: "Bodyguard eliminated! Black recaptured your Bishop, leaving the d5 Rook completely undefended.",
                    arrows: [ArrowSpec(from: "g5", to: "f6", style: .coachGreen), ArrowSpec(from: "f6", to: "d5", style: .dangerRed)],
                    highlights: ["f6"]
                ),
                LessonStep(
                    id: "L21-2",
                    fen: "6k1/5p1p/5p2/3r4/8/8/3Q1PPP/6K1 w - - 0 2",
                    prompt: "Now scoop up the undefended Black Rook on d5 with your Queen!",
                    expectedMoves: ["d2d5"],
                    opponentReply: nil,
                    hint: "Move your Queen straight up the d-file to capture on d5.",
                    successMessage: "Clean Rook win! Trading a Bishop for a Knight to win a Rook leaves you +5 points ahead.",
                    arrows: [ArrowSpec(from: "d2", to: "d5", style: .coachGreen)],
                    highlights: ["d5"]
                ),
            ]
        ),
        ChessLesson(
            id: "L22",
            number: 22,
            chapter: .tactics,
            title: "Deflection & Decoy",
            subtitle: "Luring a key defender off duty",
            durationMinutes: 4,
            orientation: .white,
            intro: "A Deflection forces an opponent's overworked defender to leave a critical square or piece behind. Once distracted, your second piece strikes the decisive blow!",
            keyPrinciple: "When one enemy piece guards a checkmate square, attack or sacrifice to lure that guardian away!",
            steps: [
                LessonStep(
                    id: "L22-1",
                    fen: "6k1/4qppp/8/8/8/8/3Q1PPP/4R1K1 w - - 0 1",
                    prompt: "Black's Queen on e7 is the ONLY piece stopping Re8#. Lure her off the e-file by sliding your Queen to d6, attacking her!",
                    expectedMoves: ["d2d6"],
                    opponentReply: "e7d6",
                    hint: "Move your Queen from d2 to d6 — if Black takes your Queen, e8 falls!",
                    successMessage: "Black took the bait with Qxd6, abandoning the 8th rank!",
                    arrows: [ArrowSpec(from: "d2", to: "d6", style: .coachGreen), ArrowSpec(from: "e1", to: "e8", style: .tacticGold)],
                    highlights: ["d6"]
                ),
                LessonStep(
                    id: "L22-2",
                    fen: "6k1/5ppp/3q4/8/8/8/5PPP/4R1K1 w - - 0 2",
                    prompt: "Black's Queen is deflected to d6 and can no longer stop your Rook. Deliver Checkmate on e8!",
                    expectedMoves: ["e1e8"],
                    opponentReply: nil,
                    hint: "Slide your Rook straight up from e1 to e8.",
                    successMessage: "Checkmate! Even sacrificing a Queen is glorious when it deflects the lone defender of a mate.",
                    arrows: [ArrowSpec(from: "e1", to: "e8", style: .coachGreen)],
                    highlights: ["e8"]
                ),
            ]
        ),
        ChessLesson(
            id: "L23",
            number: 23,
            chapter: .openings,
            title: "Control the Center",
            subtitle: "Why e4, d4, e5, and d5 rule the board",
            durationMinutes: 4,
            orientation: .white,
            intro: "The four central squares — e4, d4, e5, and d5 — are the high ground of the chessboard. Pieces placed near the center reach both sides of the board quickly.",
            keyPrinciple: "Occupy or challenge the center with a pawn on move 1, then reinforce it with Knights and Bishops.",
            steps: [
                LessonStep(
                    id: "L23-1",
                    fen: "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1",
                    prompt: "Claim central space immediately! Push your King's pawn to e4 (or Queen's pawn to d4).",
                    expectedMoves: ["e2e4", "d2d4"],
                    opponentReply: "e7e5",
                    hint: "Push e2 to e4 to seize central control and open piece lines.",
                    successMessage: "Strong start! Black fights back with 1...e5.",
                    arrows: [ArrowSpec(from: "e2", to: "e4", style: .coachGreen)],
                    highlights: ["e4", "d4", "e5", "d5"]
                ),
                LessonStep(
                    id: "L23-2",
                    fen: "rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq e6 0 2",
                    prompt: "Develop a piece AND attack Black's central e5 pawn at the same time! Play Nf3.",
                    expectedMoves: ["g1f3"],
                    opponentReply: nil,
                    hint: "Develop your Kingside Knight from g1 to f3.",
                    successMessage: "Active development! Nf3 improves your Knight while forcing Black to defend the center.",
                    arrows: [ArrowSpec(from: "g1", to: "f3", style: .coachGreen), ArrowSpec(from: "f3", to: "e5", style: .tacticGold)],
                    highlights: ["f3"]
                ),
            ]
        ),
        ChessLesson(
            id: "L24",
            number: 24,
            chapter: .openings,
            title: "Develop Knights Before Bishops",
            subtitle: "Fast, harmonious piece activation",
            durationMinutes: 4,
            orientation: .white,
            intro: "Knights have one best home early (f3 and c3 for White), whereas Bishops have several good diagonals depending on what your opponent does. Develop every minor piece once before moving the same piece twice!",
            keyPrinciple: "Bring out Knights first, then Bishops toward active central diagonals — avoid moving the same piece twice in the opening.",
            steps: [
                LessonStep(
                    id: "L24-1",
                    fen: "r1bqkbnr/pppp1ppp/2n5/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R w KQkq - 2 3",
                    prompt: "Your Kingside Knight is already active on f3. Now develop your light-squared Bishop to c4, aiming at Black's vulnerable f7 pawn!",
                    expectedMoves: ["f1c4"],
                    opponentReply: "f8c5",
                    hint: "Slide your f1 Bishop diagonally to c4 (the Italian Game).",
                    successMessage: "Italian Game! Bc4 develops with purpose, eyes f7, and clears the path for Kingside Castling.",
                    arrows: [ArrowSpec(from: "f1", to: "c4", style: .coachGreen), ArrowSpec(from: "c4", to: "f7", style: .tacticGold)],
                    highlights: ["c4"]
                ),
                LessonStep(
                    id: "L24-2",
                    fen: "r1bqk1nr/pppp1ppp/2n5/2b1p3/2B1P3/5N2/PPPP1PPP/RNBQK2R w KQkq - 4 4",
                    prompt: "Keep developing! Bring your Queenside Knight out toward the center to c3 (or castle right away with O-O).",
                    expectedMoves: ["b1c3", "e1g1"],
                    opponentReply: nil,
                    hint: "Develop your b1 Knight to c3 (or Castle Kingside on g1).",
                    successMessage: "Harmonious setup! Every piece works together around the center.",
                    arrows: [ArrowSpec(from: "b1", to: "c3", style: .coachGreen)],
                    highlights: ["c3"]
                ),
            ]
        ),
        ChessLesson(
            id: "L25",
            number: 25,
            chapter: .openings,
            title: "Castle Early & Connect Rooks",
            subtitle: "Finishing the opening phase like a pro",
            durationMinutes: 4,
            orientation: .white,
            intro: "Your opening is truly complete once your minor pieces are developed, your King is castled, and your Queen steps up so both Rooks see and protect each other!",
            keyPrinciple: "Connected Rooks on the back rank double your tactical power and shield you against back-rank traps.",
            steps: [
                LessonStep(
                    id: "L25-1",
                    fen: "r1bq1rk1/ppp2ppp/2np1n2/2b1p3/2B1P3/2NP1N2/PPP2PPP/R1BQK2R w KQ - 0 6",
                    prompt: "Black has already castled. Don't leave your King in the center — Castle Kingside (O-O) right now!",
                    expectedMoves: ["e1g1"],
                    opponentReply: "c8g4",
                    hint: "Move your King from e1 to g1 to Castle Kingside.",
                    successMessage: "King tucked safely away! Next, let's connect your Rooks.",
                    arrows: [ArrowSpec(from: "e1", to: "g1", style: .coachGreen)],
                    highlights: ["g1"]
                ),
                LessonStep(
                    id: "L25-2",
                    fen: "r2q1rk1/ppp2ppp/2np1n2/2b1p3/2B1P1b1/2NP1N2/PPP2PPP/R1BQ1RK1 w - - 2 7",
                    prompt: "Develop your last minor piece — move your c1 Bishop to e3 to challenge Black's active c5 Bishop!",
                    expectedMoves: ["c1e3"],
                    opponentReply: nil,
                    hint: "Slide your c1 Bishop to e3.",
                    successMessage: "Every minor piece is now developed! One Queen move away from fully connected Rooks.",
                    arrows: [ArrowSpec(from: "c1", to: "e3", style: .coachGreen)],
                    highlights: ["e3"]
                ),
            ]
        ),
        ChessLesson(
            id: "L26",
            number: 26,
            chapter: .openings,
            title: "Punishing Early Queen Raids",
            subtitle: "Gain free development while chasing the Queen",
            durationMinutes: 4,
            orientation: .black,
            intro: "Beginners often rush their Queen out on move 2 looking for quick tricks. Don't fear it! Defend solidly and develop your Knights and Bishops WITH TEMPO by attacking the exposed Queen.",
            keyPrinciple: "When your opponent brings the Queen out too early, chase her with developing moves — every move builds your army while wasting theirs.",
            steps: [
                LessonStep(
                    id: "L26-1",
                    fen: "rnbqkbnr/pppp1ppp/8/4p2Q/4P3/8/PPPP1PPP/RNB1KBNR b KQkq - 1 2",
                    prompt: "White rushed 2. Qh5 attacking your e5 pawn! Defend e5 AND develop a piece at the same time with Nc6.",
                    expectedMoves: ["b8c6"],
                    opponentReply: "f1c4",
                    hint: "Develop your b8 Knight to c6 to calmly guard e5.",
                    successMessage: "Calm and accurate! You defended e5 while developing a Knight. Now White threatens Qxf7#...",
                    arrows: [ArrowSpec(from: "b8", to: "c6", style: .coachGreen), ArrowSpec(from: "c6", to: "e5", style: .tacticGold)],
                    highlights: ["c6"]
                ),
                LessonStep(
                    id: "L26-2",
                    fen: "r1bqkbnr/pppp1ppp/2n5/4p2Q/2B1P3/8/PPPP1PPP/RNB1K1NR b KQkq - 3 3",
                    prompt: "Block the f7 mate AND kick White's Queen away with g6!",
                    expectedMoves: ["g7g6"],
                    opponentReply: "h5f3",
                    hint: "Push g7 to g6.",
                    successMessage: "White's Queen retreats to f3, STILL aiming at f7!",
                    arrows: [ArrowSpec(from: "g7", to: "g6", style: .coachGreen)],
                    highlights: ["g6"]
                ),
                LessonStep(
                    id: "L26-3",
                    fen: "r1bqkbnr/pppp1p1p/2n3p1/4p3/2B1P3/5Q2/PPPP1PPP/RNB1K1NR b KQkq - 1 4",
                    prompt: "Now block the f-file AND develop another piece in one stroke: play Nf6!",
                    expectedMoves: ["g8f6"],
                    opponentReply: nil,
                    hint: "Develop your g8 Knight to f6.",
                    successMessage: "Masterclass! You have two developed Knights, zero weaknesses, and White's Queen is blocking their own Knight's square!",
                    arrows: [ArrowSpec(from: "g8", to: "f6", style: .coachGreen)],
                    highlights: ["f6"]
                ),
            ]
        ),
        ChessLesson(
            id: "L27",
            number: 27,
            chapter: .endgames,
            title: "The Rule of the Square",
            subtitle: "Calculating pawn races in 2 seconds",
            durationMinutes: 4,
            orientation: .white,
            intro: "Can a lone King catch a runaway passed pawn? Imagine a square stretching from the pawn to its promotion rank and equally wide toward the enemy King. If the King can step INSIDE that square, it catches the pawn!",
            keyPrinciple: "When the enemy King is outside your pawn's square, don't wait — sprint straight to promotion!",
            steps: [
                LessonStep(
                    id: "L27-1",
                    fen: "8/8/8/1P6/8/6k1/8/4K3 w - - 0 1",
                    prompt: "Your b5 pawn needs 3 steps to reach b8, so its square runs from b5–b8–e8–e5. Black's King on g3 is OUTSIDE the square! Sprint forward with b6!",
                    expectedMoves: ["b5b6"],
                    opponentReply: "g3f4",
                    hint: "Push your b5 pawn immediately to b6.",
                    successMessage: "Unstoppable! Now your pawn's square shrinks to b6–d8 — Black's King on f4 can never catch it.",
                    arrows: [ArrowSpec(from: "b5", to: "b6", style: .coachGreen), ArrowSpec(from: "b6", to: "b8", style: .tacticGold)],
                    highlights: ["b6"]
                ),
                LessonStep(
                    id: "L27-2",
                    fen: "8/8/1P6/8/5k2/8/8/4K3 w - - 0 2",
                    prompt: "Keep sprinting! Push to b7 — next move you crown a brand-new Queen.",
                    expectedMoves: ["b6b7"],
                    opponentReply: nil,
                    hint: "Advance your pawn from b6 to b7.",
                    successMessage: "Promoted next move! The Rule of the Square saves tons of calculation in pawn endgames.",
                    arrows: [ArrowSpec(from: "b6", to: "b7", style: .coachGreen)],
                    highlights: ["b7"]
                ),
            ]
        ),
        ChessLesson(
            id: "L28",
            number: 28,
            chapter: .endgames,
            title: "King & Pawn: Opposition",
            subtitle: "Escorting your pawn with King power",
            durationMinutes: 5,
            orientation: .white,
            intro: "In King-and-Pawn endgames, push your KING ahead of your pawn! When two Kings stand face-to-face with one square between them, the player who DOES NOT have to move holds the Opposition and forces the rival King aside.",
            keyPrinciple: "Always lead with your King in front of your pawn and seize Opposition to clear the promotion square!",
            steps: [
                LessonStep(
                    id: "L28-1",
                    fen: "8/5k2/8/4K3/4P3/8/8/8 w - - 0 1",
                    prompt: "Black's King just yielded to f7 after losing the Opposition! Don't push your pawn yet — outflank Black by stepping your King to d6!",
                    expectedMoves: ["e5d6"],
                    opponentReply: "f7e8",
                    hint: "Advance your King diagonally forward to d6, opposite Black's King.",
                    successMessage: "Outflanked! Your King now dominates the 6th rank and controls d7 and e7 ahead of your pawn.",
                    arrows: [ArrowSpec(from: "e5", to: "d6", style: .coachGreen)],
                    highlights: ["d6"]
                ),
                LessonStep(
                    id: "L28-2",
                    fen: "4k3/8/3K4/8/4P3/8/8/8 w - - 2 2",
                    prompt: "Black stepped back to e8. Now push your pawn safely forward to e5!",
                    expectedMoves: ["e4e5"],
                    opponentReply: nil,
                    hint: "Advance your e4 pawn to e5 — your King on d6 already dominates the promotion path.",
                    successMessage: "Winning easily! Because your King stands on the 6th rank ahead of your pawn, promotion is guaranteed.",
                    arrows: [ArrowSpec(from: "e4", to: "e5", style: .coachGreen)],
                    highlights: ["e5"]
                ),
            ]
        ),
        ChessLesson(
            id: "L29",
            number: 29,
            chapter: .endgames,
            title: "Rook Behind the Passed Pawn",
            subtitle: "Tarrasch's golden Rook endgame rule",
            durationMinutes: 4,
            orientation: .white,
            intro: "Grandmaster Siegbert Tarrasch gave chess one of its most dependable rules: ALWAYS put your Rook BEHIND a passed pawn — both to escort your own pawn and to tie down an enemy pawn!",
            keyPrinciple: "A Rook behind your own passed pawn gains MORE freedom with every step the pawn takes.",
            steps: [
                LessonStep(
                    id: "L29-1",
                    fen: "r7/6pk/8/P7/8/8/6PP/3R2K1 w - - 0 1",
                    prompt: "Black's Rook sits passively in FRONT of your a5 pawn on a8. Swing your Rook to a1 directly BEHIND your passed pawn!",
                    expectedMoves: ["d1a1"],
                    opponentReply: "h7g6",
                    hint: "Move your d1 Rook over to a1 behind your a5 pawn.",
                    successMessage: "Tarrasch's Rule in action! Now Black's Rook is trapped in front while your Rook powers the pawn forward.",
                    arrows: [ArrowSpec(from: "d1", to: "a1", style: .coachGreen), ArrowSpec(from: "a1", to: "a8", style: .tacticGold)],
                    highlights: ["a1"]
                ),
                LessonStep(
                    id: "L29-2",
                    fen: "r7/6p1/6k1/P7/8/8/6PP/R5K1 w - - 2 2",
                    prompt: "With your Rook guarding every square along the a-file, push your passed pawn forward to a6!",
                    expectedMoves: ["a5a6"],
                    opponentReply: nil,
                    hint: "Advance your a5 pawn to a6.",
                    successMessage: "Notice how your a1 Rook just got MORE active while Black's a8 Rook got MORE cramped!",
                    arrows: [ArrowSpec(from: "a5", to: "a6", style: .coachGreen)],
                    highlights: ["a6"]
                ),
            ]
        ),
        ChessLesson(
            id: "L30",
            number: 30,
            chapter: .endgames,
            title: "Converting an Extra Piece",
            subtitle: "Trade pieces, keep pawns, win cleanly",
            durationMinutes: 4,
            orientation: .white,
            intro: "When you're ahead in material, eliminate your opponent's counterplay by trading off Queens and Rooks! Keep your pawns on the board so you can promote and checkmate effortlessly.",
            keyPrinciple: "When ahead a piece, trade pieces — not pawns. Once the Queens leave the board, your extra piece decides the game easily.",
            steps: [
                LessonStep(
                    id: "L30-1",
                    fen: "6k1/5ppp/3p4/4q3/8/2N5/4QPPP/6K1 w - - 0 1",
                    prompt: "You're already up a whole Knight! Black's Queen on e5 is their last threat. Force a winning simplification by trading Queens on e5!",
                    expectedMoves: ["e2e5"],
                    opponentReply: "d6e5",
                    hint: "Capture Black's Queen on e5 with your Queen on e2.",
                    successMessage: "Smart trade! Even though Black recaptured, you've eliminated every Queen trick and remain a clean Knight ahead.",
                    arrows: [ArrowSpec(from: "e2", to: "e5", style: .coachGreen)],
                    highlights: ["e5"]
                ),
                LessonStep(
                    id: "L30-2",
                    fen: "6k1/5ppp/8/4p3/8/2N5/5PPP/6K1 w - - 0 2",
                    prompt: "In the endgame, bring your King toward the center right away! Step Kf1.",
                    expectedMoves: ["g1f1"],
                    opponentReply: nil,
                    hint: "Walk your King from g1 toward the center onto f1.",
                    successMessage: "Academy Graduate! Trading down when ahead and activating your King is how masters turn small edges into effortless wins.",
                    arrows: [ArrowSpec(from: "g1", to: "f1", style: .coachGreen)],
                    highlights: ["f1"]
                ),
            ]
        ),
    ]
}
