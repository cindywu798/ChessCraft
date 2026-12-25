import Foundation

public enum OpeningCatalog {
    public static let allOpenings: [ChessOpening] = [
        ChessOpening(
            id: "OP01",
            name: "Italian Game",
            ecoCode: "C50",
            side: .white,
            styleTag: "Classical & Tactical",
            difficulty: "Beginner",
            overview: "Chess's oldest and friendliest classical opening. White develops swiftly, targets the vulnerable f7 square, castles early, and strikes the center with c3 and d4.",
            keyIdeas: ["Aim your c4 Bishop directly at Black's f7 square.", "Castle Kingside quickly so your Rook can join the e-file.", "Prepare c3 followed by d4 to build a dominant two-pawn center."],
            steps: [
                OpeningStep(
                    id: "OP01-1",
                    ply: 1,
                    uci: "e2e4",
                    san: "e4",
                    mover: .white,
                    annotation: "Claim the center immediately and open diagonals for your Queen and f1 Bishop.",
                    arrows: [ArrowSpec(from: "e2", to: "e4", style: .coachGreen)]
                ),
                OpeningStep(
                    id: "OP01-2",
                    ply: 2,
                    uci: "e7e5",
                    san: "e5",
                    mover: .black,
                    annotation: "Black mirrors you to fight for equal central space.",
                    arrows: [ArrowSpec(from: "e7", to: "e5", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP01-3",
                    ply: 3,
                    uci: "g1f3",
                    san: "Nf3",
                    mover: .white,
                    annotation: "Develop your Kingside Knight with tempo by attacking Black's e5 pawn.",
                    arrows: [ArrowSpec(from: "g1", to: "f3", style: .coachGreen), ArrowSpec(from: "f3", to: "e5", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP01-4",
                    ply: 4,
                    uci: "b8c6",
                    san: "Nc6",
                    mover: .black,
                    annotation: "Black develops a Knight to defend the e5 pawn.",
                    arrows: [ArrowSpec(from: "b8", to: "c6", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP01-5",
                    ply: 5,
                    uci: "f1c4",
                    san: "Bc4",
                    mover: .white,
                    annotation: "The signature Italian move! Your Bishop targets f7 and clears the path for castling.",
                    arrows: [ArrowSpec(from: "f1", to: "c4", style: .coachGreen), ArrowSpec(from: "c4", to: "f7", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP01-6",
                    ply: 6,
                    uci: "f8c5",
                    san: "Bc5",
                    mover: .black,
                    annotation: "Black mirrors with the active Giuoco Piano Bishop.",
                    arrows: [ArrowSpec(from: "f8", to: "c5", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP01-7",
                    ply: 7,
                    uci: "c2c3",
                    san: "c3",
                    mover: .white,
                    annotation: "Prepare to push d4 with pawn support, building a rock-solid central duo.",
                    arrows: [ArrowSpec(from: "c2", to: "c3", style: .coachGreen), ArrowSpec(from: "d2", to: "d4", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP01-8",
                    ply: 8,
                    uci: "g8f6",
                    san: "Nf6",
                    mover: .black,
                    annotation: "Black counterattacks your e4 pawn while preparing to castle.",
                    arrows: [ArrowSpec(from: "g8", to: "f6", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP01-9",
                    ply: 9,
                    uci: "d2d4",
                    san: "d4",
                    mover: .white,
                    annotation: "Strike the center! Now White enjoys open lines, easy castling, and brisk piece play.",
                    arrows: [ArrowSpec(from: "d2", to: "d4", style: .coachGreen)]
                ),
            ]
        ),
        ChessOpening(
            id: "OP02",
            name: "London System",
            ecoCode: "D02",
            side: .white,
            styleTag: "Solid & Reliable",
            difficulty: "Beginner",
            overview: "A rock-solid, easy-to-learn White repertoire against almost anything Black plays. White builds an unshakeable triangle of pawns (c3-d4-e3) with an active dark-squared Bishop outside the chain.",
            keyIdeas: ["Bring your c1 Bishop out to f4 BEFORE closing the diagonal with e3.", "Build the sturdy c3–d4–e3 pawn pyramid supporting your center.", "Plant a Knight on e5 later and launch a Kingside attack."],
            steps: [
                OpeningStep(
                    id: "OP02-1",
                    ply: 1,
                    uci: "d2d4",
                    san: "d4",
                    mover: .white,
                    annotation: "Stake a firm claim on the d4 square and open your dark-squared Bishop.",
                    arrows: [ArrowSpec(from: "d2", to: "d4", style: .coachGreen)]
                ),
                OpeningStep(
                    id: "OP02-2",
                    ply: 2,
                    uci: "d7d5",
                    san: "d5",
                    mover: .black,
                    annotation: "Black meets you head-on in the center.",
                    arrows: [ArrowSpec(from: "d7", to: "d5", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP02-3",
                    ply: 3,
                    uci: "c1f4",
                    san: "Bf4",
                    mover: .white,
                    annotation: "The hallmark London move! Activate your Bishop outside the pawn chain right away.",
                    arrows: [ArrowSpec(from: "c1", to: "f4", style: .coachGreen)]
                ),
                OpeningStep(
                    id: "OP02-4",
                    ply: 4,
                    uci: "g8f6",
                    san: "Nf6",
                    mover: .black,
                    annotation: "Black develops a Knight and controls the e4 square.",
                    arrows: [ArrowSpec(from: "g8", to: "f6", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP02-5",
                    ply: 5,
                    uci: "e2e3",
                    san: "e3",
                    mover: .white,
                    annotation: "Reinforce d4 and open your light-squared Bishop's diagonal.",
                    arrows: [ArrowSpec(from: "e2", to: "e3", style: .coachGreen)]
                ),
                OpeningStep(
                    id: "OP02-6",
                    ply: 6,
                    uci: "e7e6",
                    san: "e6",
                    mover: .black,
                    annotation: "Black shores up d5 and frees their dark-squared Bishop.",
                    arrows: [ArrowSpec(from: "e7", to: "e6", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP02-7",
                    ply: 7,
                    uci: "g1f3",
                    san: "Nf3",
                    mover: .white,
                    annotation: "Develop your Kingside Knight toward the strong e5 outpost.",
                    arrows: [ArrowSpec(from: "g1", to: "f3", style: .coachGreen)]
                ),
                OpeningStep(
                    id: "OP02-8",
                    ply: 8,
                    uci: "c7c5",
                    san: "c5",
                    mover: .black,
                    annotation: "Black challenges your d4 center from the side.",
                    arrows: [ArrowSpec(from: "c7", to: "c5", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP02-9",
                    ply: 9,
                    uci: "c2c3",
                    san: "c3",
                    mover: .white,
                    annotation: "Complete the classic London pyramid! Now d4 is doubly fortified and your pieces flow smoothly.",
                    arrows: [ArrowSpec(from: "c2", to: "c3", style: .coachGreen)]
                ),
            ]
        ),
        ChessOpening(
            id: "OP03",
            name: "Queen's Gambit",
            ecoCode: "D30",
            side: .white,
            styleTag: "Strategic & Dominant",
            difficulty: "Club Foundation",
            overview: "Not a true sacrifice — White offers the c4 flank pawn to deflect Black's central d5 pawn away and seize overwhelming central space.",
            keyIdeas: ["Challenge Black's d5 pawn immediately with 2. c4.", "If Black captures dxc4, White easily regains the pawn while dominating e4.", "Develop Nc3 and Bg5 to pin Black's f6 Knight and pressure d5."],
            steps: [
                OpeningStep(
                    id: "OP03-1",
                    ply: 1,
                    uci: "d2d4",
                    san: "d4",
                    mover: .white,
                    annotation: "Control the center and protect the d4 square with your Queen.",
                    arrows: [ArrowSpec(from: "d2", to: "d4", style: .coachGreen)]
                ),
                OpeningStep(
                    id: "OP03-2",
                    ply: 2,
                    uci: "d7d5",
                    san: "d5",
                    mover: .black,
                    annotation: "Black plants a central pawn on d5.",
                    arrows: [ArrowSpec(from: "d7", to: "d5", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP03-3",
                    ply: 3,
                    uci: "c2c4",
                    san: "c4",
                    mover: .white,
                    annotation: "The Queen's Gambit! Offer a flank pawn to undermine Black's central anchor.",
                    arrows: [ArrowSpec(from: "c2", to: "c4", style: .coachGreen), ArrowSpec(from: "c4", to: "d5", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP03-4",
                    ply: 4,
                    uci: "e7e6",
                    san: "e6",
                    mover: .black,
                    annotation: "Black plays the Queen's Gambit Declined, backing up d5 solidly.",
                    arrows: [ArrowSpec(from: "e7", to: "e6", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP03-5",
                    ply: 5,
                    uci: "b1c3",
                    san: "Nc3",
                    mover: .white,
                    annotation: "Develop your Knight and add a second attacker against d5.",
                    arrows: [ArrowSpec(from: "b1", to: "c3", style: .coachGreen), ArrowSpec(from: "c3", to: "d5", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP03-6",
                    ply: 6,
                    uci: "g8f6",
                    san: "Nf6",
                    mover: .black,
                    annotation: "Black develops and adds another defender to d5.",
                    arrows: [ArrowSpec(from: "g8", to: "f6", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP03-7",
                    ply: 7,
                    uci: "c1g5",
                    san: "Bg5",
                    mover: .white,
                    annotation: "Pin Black's Knight to the Queen — a classic indirect blow against d5!",
                    arrows: [ArrowSpec(from: "c1", to: "g5", style: .coachGreen), ArrowSpec(from: "g5", to: "d8", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP03-8",
                    ply: 8,
                    uci: "f8e7",
                    san: "Be7",
                    mover: .black,
                    annotation: "Black unpins calmly and prepares to castle.",
                    arrows: [ArrowSpec(from: "f8", to: "e7", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP03-9",
                    ply: 9,
                    uci: "e2e3",
                    san: "e3",
                    mover: .white,
                    annotation: "Solidify your center and free your f1 Bishop to recapture on c4.",
                    arrows: [ArrowSpec(from: "e2", to: "e3", style: .coachGreen)]
                ),
            ]
        ),
        ChessOpening(
            id: "OP04",
            name: "Ruy Lopez (Spanish)",
            ecoCode: "C78",
            side: .white,
            styleTag: "Rich & Strategic",
            difficulty: "Intermediate",
            overview: "The favorite weapon of World Champions for centuries. White's Bishop on b5 pressures the c6 Knight that defends Black's e5 center, generating lasting positional pressure.",
            keyIdeas: ["Pressure Black's c6 defender with 3. Bb5.", "Tuck the Bishop safely back to a4 and b3 after ...a6 so it keeps slicing toward f7.", "Castle early, play Re1, c3, and build a classic central push with d4."],
            steps: [
                OpeningStep(
                    id: "OP04-1",
                    ply: 1,
                    uci: "e2e4",
                    san: "e4",
                    mover: .white,
                    annotation: "Open with the King's pawn to claim central space.",
                    arrows: [ArrowSpec(from: "e2", to: "e4", style: .coachGreen)]
                ),
                OpeningStep(
                    id: "OP04-2",
                    ply: 2,
                    uci: "e7e5",
                    san: "e5",
                    mover: .black,
                    annotation: "Black establishes a symmetrical foothold on e5.",
                    arrows: [ArrowSpec(from: "e7", to: "e5", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP04-3",
                    ply: 3,
                    uci: "g1f3",
                    san: "Nf3",
                    mover: .white,
                    annotation: "Develop your Knight and attack e5.",
                    arrows: [ArrowSpec(from: "g1", to: "f3", style: .coachGreen)]
                ),
                OpeningStep(
                    id: "OP04-4",
                    ply: 4,
                    uci: "b8c6",
                    san: "Nc6",
                    mover: .black,
                    annotation: "Black defends e5 with the c6 Knight.",
                    arrows: [ArrowSpec(from: "b8", to: "c6", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP04-5",
                    ply: 5,
                    uci: "f1b5",
                    san: "Bb5",
                    mover: .white,
                    annotation: "The Ruy Lopez! Pressure the defender of e5 immediately.",
                    arrows: [ArrowSpec(from: "f1", to: "b5", style: .coachGreen), ArrowSpec(from: "b5", to: "c6", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP04-6",
                    ply: 6,
                    uci: "a7a6",
                    san: "a6",
                    mover: .black,
                    annotation: "Morphy's Defense — Black questions your Bishop right away.",
                    arrows: [ArrowSpec(from: "a7", to: "a6", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP04-7",
                    ply: 7,
                    uci: "b5a4",
                    san: "Ba4",
                    mover: .white,
                    annotation: "Preserve your valuable light-squared Bishop while maintaining pressure on the diagonal.",
                    arrows: [ArrowSpec(from: "b5", to: "a4", style: .coachGreen)]
                ),
                OpeningStep(
                    id: "OP04-8",
                    ply: 8,
                    uci: "g8f6",
                    san: "Nf6",
                    mover: .black,
                    annotation: "Black develops actively and attacks e4.",
                    arrows: [ArrowSpec(from: "g8", to: "f6", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP04-9",
                    ply: 9,
                    uci: "e1g1",
                    san: "O-O",
                    mover: .white,
                    annotation: "Castle immediately! If Black grabs Nxe4, Re1 wins back the pawn with a dangerous pin.",
                    arrows: [ArrowSpec(from: "e1", to: "g1", style: .coachGreen)]
                ),
            ]
        ),
        ChessOpening(
            id: "OP05",
            name: "Sicilian Defense",
            ecoCode: "B50",
            side: .black,
            styleTag: "Dynamic & Fighting",
            difficulty: "Intermediate",
            overview: "Black's sharpest and highest-scoring reply to 1. e4! Instead of copying White symmetrically, 1...c5 fights for d4 with a flank pawn and promises an extra central pawn plus an open c-file.",
            keyIdeas: ["Trade your flank c-pawn for White's central d-pawn to gain a central majority.", "Use the half-open c-file for your Rook and counterattack on the Queenside.", "Develop ...Nf6 and ...Nc6 to contest the central e4 and d4 squares."],
            steps: [
                OpeningStep(
                    id: "OP05-1",
                    ply: 1,
                    uci: "e2e4",
                    san: "e4",
                    mover: .white,
                    annotation: "White opens with the King's pawn.",
                    arrows: [ArrowSpec(from: "e2", to: "e4", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP05-2",
                    ply: 2,
                    uci: "c7c5",
                    san: "c5",
                    mover: .black,
                    annotation: "The Sicilian Defense! Fight asymmetrically for d4 with a wing pawn.",
                    arrows: [ArrowSpec(from: "c7", to: "c5", style: .coachGreen), ArrowSpec(from: "c5", to: "d4", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP05-3",
                    ply: 3,
                    uci: "g1f3",
                    san: "Nf3",
                    mover: .white,
                    annotation: "White develops and prepares to push d4.",
                    arrows: [ArrowSpec(from: "g1", to: "f3", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP05-4",
                    ply: 4,
                    uci: "d7d6",
                    san: "d6",
                    mover: .black,
                    annotation: "Control e5 and clear the diagonal for your light-squared Bishop.",
                    arrows: [ArrowSpec(from: "d7", to: "d6", style: .coachGreen)]
                ),
                OpeningStep(
                    id: "OP05-5",
                    ply: 5,
                    uci: "d2d4",
                    san: "d4",
                    mover: .white,
                    annotation: "White opens the center in the Open Sicilian.",
                    arrows: [ArrowSpec(from: "d2", to: "d4", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP05-6",
                    ply: 6,
                    uci: "c5d4",
                    san: "cxd4",
                    mover: .black,
                    annotation: "Trade your side pawn for White's central d-pawn — great structural bargain!",
                    arrows: [ArrowSpec(from: "c5", to: "d4", style: .coachGreen)]
                ),
                OpeningStep(
                    id: "OP05-7",
                    ply: 7,
                    uci: "f3d4",
                    san: "Nxd4",
                    mover: .white,
                    annotation: "White recaptures centrally with the Knight.",
                    arrows: [ArrowSpec(from: "f3", to: "d4", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP05-8",
                    ply: 8,
                    uci: "g8f6",
                    san: "Nf6",
                    mover: .black,
                    annotation: "Develop with tempo by attacking White's e4 pawn!",
                    arrows: [ArrowSpec(from: "g8", to: "f6", style: .coachGreen), ArrowSpec(from: "f6", to: "e4", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP05-9",
                    ply: 9,
                    uci: "b1c3",
                    san: "Nc3",
                    mover: .white,
                    annotation: "White defends e4, and Black is ready for dynamic counterplay.",
                    arrows: [ArrowSpec(from: "b1", to: "c3", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP05-10",
                    ply: 10,
                    uci: "a7a6",
                    san: "a6",
                    mover: .black,
                    annotation: "The Najdorf signature move! Stops Nb5/Bb5 and prepares ...e5 or ...b5 expansion.",
                    arrows: [ArrowSpec(from: "a7", to: "a6", style: .coachGreen)]
                ),
            ]
        ),
        ChessOpening(
            id: "OP06",
            name: "French Defense",
            ecoCode: "C11",
            side: .black,
            styleTag: "Resilient & Counterattacking",
            difficulty: "Club Foundation",
            overview: "A rock-solid fortress for Black against 1. e4. Black prepares ...d5 safely on move 2, then counterattacks the base of White's pawn chain with ...c5!",
            keyIdeas: ["Back up ...d5 with 1...e6 so you never get chased off the center.", "Keep your f7 square safely closed against White's light-squared Bishop.", "Strike White's d4 pawn chain with ...c5 later to seize the initiative."],
            steps: [
                OpeningStep(
                    id: "OP06-1",
                    ply: 1,
                    uci: "e2e4",
                    san: "e4",
                    mover: .white,
                    annotation: "White stakes out the e4 center.",
                    arrows: [ArrowSpec(from: "e2", to: "e4", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP06-2",
                    ply: 2,
                    uci: "e7e6",
                    san: "e6",
                    mover: .black,
                    annotation: "The French Defense! Quietly prepares a rock-solid ...d5 push.",
                    arrows: [ArrowSpec(from: "e7", to: "e6", style: .coachGreen)]
                ),
                OpeningStep(
                    id: "OP06-3",
                    ply: 3,
                    uci: "d2d4",
                    san: "d4",
                    mover: .white,
                    annotation: "White claims the full two-pawn center.",
                    arrows: [ArrowSpec(from: "d2", to: "d4", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP06-4",
                    ply: 4,
                    uci: "d7d5",
                    san: "d5",
                    mover: .black,
                    annotation: "Challenge White's e4 pawn right away with full pawn backing!",
                    arrows: [ArrowSpec(from: "d7", to: "d5", style: .coachGreen), ArrowSpec(from: "d5", to: "e4", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP06-5",
                    ply: 5,
                    uci: "b1c3",
                    san: "Nc3",
                    mover: .white,
                    annotation: "White defends e4 and develops a Knight.",
                    arrows: [ArrowSpec(from: "b1", to: "c3", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP06-6",
                    ply: 6,
                    uci: "g8f6",
                    san: "Nf6",
                    mover: .black,
                    annotation: "Add a second attacker against White's e4 pawn!",
                    arrows: [ArrowSpec(from: "g8", to: "f6", style: .coachGreen), ArrowSpec(from: "f6", to: "e4", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP06-7",
                    ply: 7,
                    uci: "c1g5",
                    san: "Bg5",
                    mover: .white,
                    annotation: "White pins your Knight to the Queen.",
                    arrows: [ArrowSpec(from: "c1", to: "g5", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP06-8",
                    ply: 8,
                    uci: "f8e7",
                    san: "Be7",
                    mover: .black,
                    annotation: "Calmly break the pin and prepare Kingside castling.",
                    arrows: [ArrowSpec(from: "f8", to: "e7", style: .coachGreen)]
                ),
            ]
        ),
        ChessOpening(
            id: "OP07",
            name: "Caro-Kann Defense",
            ecoCode: "B18",
            side: .black,
            styleTag: "Clean & Positional",
            difficulty: "Beginner",
            overview: "One of the cleanest, safest defenses against 1. e4. Unlike the French Defense, 1...c6 keeps your c8 Bishop completely FREE to develop actively to f5!",
            keyIdeas: ["Prepare ...d5 with 1...c6 so your c8 light-squared Bishop never gets trapped.", "Trade on e4 and bring your Bishop out to f5 BEFORE playing ...e6.", "Enjoy a sturdy pawn structure with zero structural weaknesses in endgames."],
            steps: [
                OpeningStep(
                    id: "OP07-1",
                    ply: 1,
                    uci: "e2e4",
                    san: "e4",
                    mover: .white,
                    annotation: "White claims central space with 1. e4.",
                    arrows: [ArrowSpec(from: "e2", to: "e4", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP07-2",
                    ply: 2,
                    uci: "c7c6",
                    san: "c6",
                    mover: .black,
                    annotation: "The Caro-Kann! Supports ...d5 while leaving your c8 Bishop wide open.",
                    arrows: [ArrowSpec(from: "c7", to: "c6", style: .coachGreen)]
                ),
                OpeningStep(
                    id: "OP07-3",
                    ply: 3,
                    uci: "d2d4",
                    san: "d4",
                    mover: .white,
                    annotation: "White builds a broad central pawn duo.",
                    arrows: [ArrowSpec(from: "d2", to: "d4", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP07-4",
                    ply: 4,
                    uci: "d7d5",
                    san: "d5",
                    mover: .black,
                    annotation: "Strike the center immediately with full pawn support.",
                    arrows: [ArrowSpec(from: "d7", to: "d5", style: .coachGreen), ArrowSpec(from: "d5", to: "e4", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP07-5",
                    ply: 5,
                    uci: "b1c3",
                    san: "Nc3",
                    mover: .white,
                    annotation: "White develops and protects the e4 pawn.",
                    arrows: [ArrowSpec(from: "b1", to: "c3", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP07-6",
                    ply: 6,
                    uci: "d5e4",
                    san: "dxe4",
                    mover: .black,
                    annotation: "Capture on e4 to open clean lines for your pieces.",
                    arrows: [ArrowSpec(from: "d5", to: "e4", style: .coachGreen)]
                ),
                OpeningStep(
                    id: "OP07-7",
                    ply: 7,
                    uci: "c3e4",
                    san: "Nxe4",
                    mover: .white,
                    annotation: "White recaptures with the Knight.",
                    arrows: [ArrowSpec(from: "c3", to: "e4", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP07-8",
                    ply: 8,
                    uci: "c8f5",
                    san: "Bf5",
                    mover: .black,
                    annotation: "The golden Caro-Kann move! Develop your Bishop outside the pawn chain while attacking the Knight!",
                    arrows: [ArrowSpec(from: "c8", to: "f5", style: .coachGreen), ArrowSpec(from: "f5", to: "e4", style: .tacticGold)]
                ),
            ]
        ),
        ChessOpening(
            id: "OP08",
            name: "King's Indian Defense",
            ecoCode: "E60",
            side: .black,
            styleTag: "Hypermodern & Fierce",
            difficulty: "Intermediate",
            overview: "A fierce, flexible weapon against 1. d4. Black invites White to build a big center, fianchettoes a laser-beam Bishop on g7, castles swiftly, and detonates the center with ...e5!",
            keyIdeas: ["Fianchetto your dark-squared Bishop on g7 to slice across the entire board.", "Castle Kingside by move 5 for instant King safety.", "Counterattack White's center with ...e5 or ...c5 once fully developed."],
            steps: [
                OpeningStep(
                    id: "OP08-1",
                    ply: 1,
                    uci: "d2d4",
                    san: "d4",
                    mover: .white,
                    annotation: "White opens with the Queen's pawn.",
                    arrows: [ArrowSpec(from: "d2", to: "d4", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP08-2",
                    ply: 2,
                    uci: "g8f6",
                    san: "Nf6",
                    mover: .black,
                    annotation: "Flexible development — stops e4 immediately and waits to see White's plan.",
                    arrows: [ArrowSpec(from: "g8", to: "f6", style: .coachGreen)]
                ),
                OpeningStep(
                    id: "OP08-3",
                    ply: 3,
                    uci: "c2c4",
                    san: "c4",
                    mover: .white,
                    annotation: "White expands on the Queenside.",
                    arrows: [ArrowSpec(from: "c2", to: "c4", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP08-4",
                    ply: 4,
                    uci: "g7g6",
                    san: "g6",
                    mover: .black,
                    annotation: "Prepare to fianchetto your dark-squared Bishop on the long h8–a1 diagonal!",
                    arrows: [ArrowSpec(from: "g7", to: "g6", style: .coachGreen)]
                ),
                OpeningStep(
                    id: "OP08-5",
                    ply: 5,
                    uci: "b1c3",
                    san: "Nc3",
                    mover: .white,
                    annotation: "White prepares to occupy e4.",
                    arrows: [ArrowSpec(from: "b1", to: "c3", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP08-6",
                    ply: 6,
                    uci: "f8g7",
                    san: "Bg7",
                    mover: .black,
                    annotation: "Your Dragon Bishop aims straight through the heart of White's position!",
                    arrows: [ArrowSpec(from: "f8", to: "g7", style: .coachGreen), ArrowSpec(from: "g7", to: "a1", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP08-7",
                    ply: 7,
                    uci: "e2e4",
                    san: "e4",
                    mover: .white,
                    annotation: "White builds a massive central pawn wall.",
                    arrows: [ArrowSpec(from: "e2", to: "e4", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP08-8",
                    ply: 8,
                    uci: "d7d6",
                    san: "d6",
                    mover: .black,
                    annotation: "Block e5 and prepare to strike back with ...e5!",
                    arrows: [ArrowSpec(from: "d7", to: "d6", style: .coachGreen)]
                ),
                OpeningStep(
                    id: "OP08-9",
                    ply: 9,
                    uci: "g1f3",
                    san: "Nf3",
                    mover: .white,
                    annotation: "White develops cleanly.",
                    arrows: [ArrowSpec(from: "g1", to: "f3", style: .tacticGold)]
                ),
                OpeningStep(
                    id: "OP08-10",
                    ply: 10,
                    uci: "e8g8",
                    san: "O-O",
                    mover: .black,
                    annotation: "Castle early! Your King is safe behind g6-Bg7 and you're ready to strike with ...e5.",
                    arrows: [ArrowSpec(from: "e8", to: "g8", style: .coachGreen)]
                ),
            ]
        ),
    ]
}
