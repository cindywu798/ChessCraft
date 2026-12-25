import XCTest
@testable import ChessCraft

final class ChessEngineTests: XCTestCase {
    func testStartingPositionHasTwentyLegalMoves() {
        let pos = ChessPosition.starting()
        XCTAssertEqual(pos.legalMoves().count, 20)
        XCTAssertEqual(pos.toFEN(), ChessPosition.startingFEN)
    }

    func testFoolsMateCheckmateDetection() {
        var pos = ChessPosition.starting()
        let line = ["f2f3", "e7e5", "g2g4", "d8h4"]
        for uci in line {
            guard let move = pos.move(fromUCI: uci) else {
                XCTFail("Expected legal move \(uci)")
                return
            }
            pos = pos.applying(move)
        }
        XCTAssertEqual(pos.gameStatus(), .checkmate(winner: .black))
    }

    func testCastlingAndEnPassantRules() {
        let castlePos = ChessPosition(fen: "r1bqk2r/pppp1ppp/2n2n2/2b1p3/2B1P3/5N2/PPPP1PPP/RNBQK2R w KQkq - 4 4")!
        let castleMove = castlePos.move(fromUCI: "e1g1")
        XCTAssertNotNil(castleMove)
        XCTAssertEqual(castlePos.san(for: castleMove!), "O-O")

        let epPos = ChessPosition(fen: "rnbqkbnr/ppp1p1pp/8/3pPp2/8/8/PPPP1PPP/RNBQKBNR w KQkq f6 0 3")!
        let epMove = epPos.move(fromUCI: "e5f6")
        XCTAssertNotNil(epMove)
        XCTAssertTrue(epMove!.isEnPassant)
        let afterEP = epPos.applying(epMove!)
        XCTAssertNil(afterEP.piece(at: Square(algebraic: "f5")!))
    }

    func testAllCurriculumLessonsPuzzlesAndOpeningsAreLegal() {
        XCTAssertEqual(LessonCatalog.allLessons.count, 30)
        for lesson in LessonCatalog.allLessons {
            for step in lesson.steps {
                guard let pos = ChessPosition(fen: step.fen) else {
                    XCTFail("Invalid FEN in lesson \(step.id)")
                    continue
                }
                for uci in step.expectedMoves {
                    XCTAssertNotNil(pos.move(fromUCI: uci), "Illegal move \(uci) in \(step.id)")
                }
            }
        }

        XCTAssertEqual(PuzzleCatalog.allPuzzles.count, 36)
        for puzzle in PuzzleCatalog.allPuzzles {
            guard var pos = ChessPosition(fen: puzzle.fen) else {
                XCTFail("Invalid FEN in puzzle \(puzzle.id)")
                continue
            }
            for uci in puzzle.solutionLine {
                guard let m = pos.move(fromUCI: uci) else {
                    XCTFail("Illegal puzzle move \(uci) in \(puzzle.id)")
                    break
                }
                pos = pos.applying(m)
            }
            if puzzle.category == .mateIn1 || puzzle.category == .mateIn2 {
                XCTAssertEqual(pos.gameStatus(), .checkmate(winner: puzzle.orientation), "\(puzzle.id) must end in checkmate")
            }
        }

        XCTAssertEqual(OpeningCatalog.allOpenings.count, 8)
        for opening in OpeningCatalog.allOpenings {
            var pos = ChessPosition.starting()
            for step in opening.steps {
                guard let m = pos.move(fromUCI: step.uci) else {
                    XCTFail("Illegal opening move \(step.uci) in \(opening.id)")
                    break
                }
                XCTAssertEqual(pos.san(for: m), step.san)
                pos = pos.applying(m)
            }
        }
    }

    func testAIFindsMateInOne() {
        let matePos = ChessPosition(fen: "6k1/5ppp/8/8/8/8/5PPP/R5K1 w - - 0 1")!
        let best = ChessAI.bestMove(for: matePos, profile: .arthur)
        XCTAssertEqual(best?.uci, "a1a8")
    }
}
