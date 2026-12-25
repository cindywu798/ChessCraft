import SwiftUI

public struct ChessBoardView: View {
    public let position: ChessPosition
    public let orientation: PieceColor
    public let theme: BoardWoodTheme
    public let showCoordinates: Bool
    public let showLegalMoves: Bool
    public let isInteractive: Bool
    public let allowedMoverColor: PieceColor?
    public let lastMove: ChessMove?
    public let arrows: [BoardArrow]
    public let highlights: [SquareHighlight]
    public let threatSquares: Set<Square>
    public let onMoveSelected: (ChessMove) -> Void

    @State private var selectedSquare: Square?
    @State private var pendingPromotionMoves: [ChessMove] = []
    @State private var dragStartSquare: Square?
    @State private var dragCurrentLocation: CGPoint?

    public init(
        position: ChessPosition,
        orientation: PieceColor = .white,
        theme: BoardWoodTheme = .walnutMaple,
        showCoordinates: Bool = true,
        showLegalMoves: Bool = true,
        isInteractive: Bool = true,
        allowedMoverColor: PieceColor? = nil,
        lastMove: ChessMove? = nil,
        arrows: [BoardArrow] = [],
        highlights: [SquareHighlight] = [],
        threatSquares: Set<Square> = [],
        onMoveSelected: @escaping (ChessMove) -> Void
    ) {
        self.position = position
        self.orientation = orientation
        self.theme = theme
        self.showCoordinates = showCoordinates
        self.showLegalMoves = showLegalMoves
        self.isInteractive = isInteractive
        self.allowedMoverColor = allowedMoverColor
        self.lastMove = lastMove
        self.arrows = arrows
        self.highlights = highlights
        self.threatSquares = threatSquares
        self.onMoveSelected = onMoveSelected
    }

    private var legalMovesFromSelected: [ChessMove] {
        guard let sel = selectedSquare else { return [] }
        return position.legalMoves(from: sel)
    }

    private var checkedKingSquare: Square? {
        if position.isInCheck(position.activeColor) {
            return position.kingSquare(for: position.activeColor)
        }
        return nil
    }

    public var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let framePadding = max(8, side * 0.022)
            let innerSide = side - framePadding * 2
            let sqSize = innerSide / 8.0

            ZStack {
                // Beveled wooden frame
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [theme.frameColor.opacity(0.95), theme.frameColor],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(theme.brassTrim.opacity(0.45), lineWidth: 1.5)
                    )
                    .shadow(color: Color.black.opacity(0.22), radius: 14, x: 0, y: 8)

                // Inner 8x8 Grid + Overlays
                ZStack {
                    boardSquaresLayer(sqSize: sqSize)
                    piecesLayer(sqSize: sqSize)
                    arrowsLayer(sqSize: sqSize)

                    // Floating dragged piece
                    if let dragSq = dragStartSquare,
                       let dragPt = dragCurrentLocation,
                       let draggedPiece = position.piece(at: dragSq) {
                        StauntonPieceView(piece: draggedPiece)
                            .frame(width: sqSize * 1.08, height: sqSize * 1.08)
                            .position(dragPt)
                            .shadow(color: .black.opacity(0.32), radius: 8, x: 0, y: 6)
                            .allowsHitTesting(false)
                    }

                    // Pawn Promotion Picker Overlay
                    if !pendingPromotionMoves.isEmpty {
                        promotionOverlay(sqSize: sqSize)
                    }
                }
                .frame(width: innerSide, height: innerSide)
                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .stroke(theme.brassTrim.opacity(0.65), lineWidth: 1.2)
                )
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            guard isInteractive, pendingPromotionMoves.isEmpty else { return }
                            let dist = hypot(value.translation.width, value.translation.height)
                            if dragStartSquare == nil && dist > 6 {
                                if let sq = square(at: value.startLocation, sqSize: sqSize),
                                   canSelectPiece(at: sq) {
                                    selectedSquare = sq
                                    dragStartSquare = sq
                                }
                            }
                            if dragStartSquare != nil {
                                dragCurrentLocation = value.location
                            }
                        }
                        .onEnded { value in
                            guard isInteractive, pendingPromotionMoves.isEmpty else { return }
                            let dist = hypot(value.translation.width, value.translation.height)
                            if let startSq = dragStartSquare {
                                defer {
                                    dragStartSquare = nil
                                    dragCurrentLocation = nil
                                }
                                if let destSq = square(at: value.location, sqSize: sqSize), destSq != startSq {
                                    attemptMove(from: startSq, to: destSq)
                                }
                            } else if dist <= 10 {
                                if let tapped = square(at: value.location, sqSize: sqSize) {
                                    handleTap(on: tapped)
                                }
                            }
                        }
                )
            }
            .frame(width: side, height: side)
            .position(x: geo.size.width / 2, y: geo.size.height / 2)
        }
        .aspectRatio(1, contentMode: .fit)
        .onChange(of: position) { _ in
            selectedSquare = nil
            pendingPromotionMoves = []
            dragStartSquare = nil
            dragCurrentLocation = nil
        }
    }

    // MARK: - Board Rendering Layers

    @ViewBuilder
    private func boardSquaresLayer(sqSize: CGFloat) -> some View {
        let legalTargets = Set(legalMovesFromSelected.map(\.to))
        let highlightMap = Dictionary(highlights.map { ($0.square, $0.style) }, uniquingKeysWith: { first, _ in first })

        VStack(spacing: 0) {
            ForEach(0..<8, id: \.self) { row in
                HStack(spacing: 0) {
                    ForEach(0..<8, id: \.self) { col in
                        let sq = squareForDisplay(row: row, col: col)
                        let baseColor = sq.isLightSquare ? theme.lightSquare : theme.darkSquare
                        let isSelected = selectedSquare == sq
                        let isLastMove = lastMove?.from == sq || lastMove?.to == sq
                        let isCheckedKing = checkedKingSquare == sq
                        let isLegalDest = showLegalMoves && legalTargets.contains(sq)
                        let hasPiece = position.piece(at: sq) != nil
                        let customHighlight = highlightMap[sq]
                        let isThreat = threatSquares.contains(sq)

                        ZStack {
                            baseColor

                            if isLastMove {
                                Color(red: 0.90, green: 0.72, blue: 0.24).opacity(0.36)
                            }

                            if let hl = customHighlight {
                                highlightOverlay(hl)
                            }

                            if isSelected {
                                Color(red: 0.94, green: 0.76, blue: 0.28).opacity(0.55)
                            }

                            if isCheckedKing {
                                RadialGradient(
                                    colors: [
                                        AcademyTheme.dangerCrimson.opacity(0.92),
                                        AcademyTheme.dangerCrimson.opacity(0.42),
                                        Color.clear
                                    ],
                                    center: .center,
                                    startRadius: 2,
                                    endRadius: sqSize * 0.56
                                )
                            }

                            if isThreat {
                                RoundedRectangle(cornerRadius: 3)
                                    .stroke(AcademyTheme.dangerCrimson.opacity(0.75), style: StrokeStyle(lineWidth: 2.5, dash: [5, 4]))
                                    .padding(3)
                            }

                            if isLegalDest {
                                if hasPiece {
                                    Circle()
                                        .stroke(Color.black.opacity(0.26), lineWidth: max(3.5, sqSize * 0.085))
                                        .padding(sqSize * 0.08)
                                } else {
                                    Circle()
                                        .fill(Color.black.opacity(0.22))
                                        .frame(width: sqSize * 0.29, height: sqSize * 0.29)
                                }
                            }

                            // Coordinates on left & bottom edges
                            if showCoordinates {
                                if col == 0 {
                                    Text(sq.rankNumber)
                                        .font(.system(size: max(9, sqSize * 0.165), weight: .bold, design: .rounded))
                                        .foregroundColor(sq.isLightSquare ? theme.darkSquare : theme.lightSquare)
                                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                                        .padding(.leading, 3)
                                        .padding(.top, 2)
                                }
                                if row == 7 {
                                    Text(sq.fileLetter)
                                        .font(.system(size: max(9, sqSize * 0.165), weight: .bold, design: .rounded))
                                        .foregroundColor(sq.isLightSquare ? theme.darkSquare : theme.lightSquare)
                                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                                        .padding(.trailing, 3)
                                        .padding(.bottom, 1)
                                }
                            }
                        }
                        .frame(width: sqSize, height: sqSize)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func highlightOverlay(_ style: SquareHighlightStyle) -> some View {
        switch style {
        case .target:
            ZStack {
                AcademyTheme.coachEmerald.opacity(0.25)
                RoundedRectangle(cornerRadius: 4)
                    .stroke(AcademyTheme.coachEmerald.opacity(0.75), lineWidth: 2.5)
                    .padding(3)
            }
        case .focus:
            AcademyTheme.brassGold.opacity(0.32)
        case .threat:
            AcademyTheme.dangerCrimson.opacity(0.30)
        case .safe:
            AcademyTheme.hintBlue.opacity(0.28)
        }
    }

    @ViewBuilder
    private func piecesLayer(sqSize: CGFloat) -> some View {
        ZStack {
            ForEach(0..<64, id: \.self) { idx in
                let sq = Square(index: idx)
                if let piece = position.board[idx], dragStartSquare != sq {
                    let pt = centerPoint(for: sq, sqSize: sqSize)
                    let isSelected = selectedSquare == sq
                    StauntonPieceView(piece: piece)
                        .frame(width: sqSize * 0.88, height: sqSize * 0.88)
                        .scaleEffect(isSelected ? 1.09 : 1.0)
                        .offset(y: isSelected ? -3 : 0)
                        .position(pt)
                        .animation(.spring(response: 0.24, dampingFraction: 0.78), value: isSelected)
                        .allowsHitTesting(false)
                }
            }
        }
    }

    private func arrowsLayer(sqSize: CGFloat) -> some View {
        Canvas { context, _ in
            for arrow in arrows {
                let start = centerPoint(for: arrow.from, sqSize: sqSize)
                let end = centerPoint(for: arrow.to, sqSize: sqSize)
                let dx = end.x - start.x
                let dy = end.y - start.y
                let length = hypot(dx, dy)
                guard length > 4 else { continue }

                let ux = dx / length
                let uy = dy / length
                let px = -uy
                let py = ux

                let headLen = min(sqSize * 0.44, length * 0.42)
                let headHalfW = sqSize * 0.22
                let shaftHalfW = sqSize * 0.088

                let sPt = CGPoint(x: start.x + ux * sqSize * 0.18, y: start.y + uy * sqSize * 0.18)
                let basePt = CGPoint(x: end.x - ux * headLen, y: end.y - uy * headLen)
                let tipPt = CGPoint(x: end.x - ux * sqSize * 0.08, y: end.y - uy * sqSize * 0.08)

                var path = Path()
                path.move(to: CGPoint(x: sPt.x + px * shaftHalfW, y: sPt.y + py * shaftHalfW))
                path.addLine(to: CGPoint(x: basePt.x + px * shaftHalfW, y: basePt.y + py * shaftHalfW))
                path.addLine(to: CGPoint(x: basePt.x + px * headHalfW, y: basePt.y + py * headHalfW))
                path.addLine(to: tipPt)
                path.addLine(to: CGPoint(x: basePt.x - px * headHalfW, y: basePt.y - py * headHalfW))
                path.addLine(to: CGPoint(x: basePt.x - px * shaftHalfW, y: basePt.y - py * shaftHalfW))
                path.addLine(to: CGPoint(x: sPt.x - px * shaftHalfW, y: sPt.y - py * shaftHalfW))
                path.closeSubpath()

                context.fill(path, with: .color(AcademyTheme.arrowColor(for: arrow.style)))
            }
        }
        .allowsHitTesting(false)
    }

    private func promotionOverlay(sqSize: CGFloat) -> some View {
        let color = position.activeColor
        return ZStack {
            Color.black.opacity(0.45)
                .onTapGesture {
                    pendingPromotionMoves = []
                    selectedSquare = nil
                }

            VStack(spacing: 12) {
                Text("Promote Pawn")
                    .font(AcademyTheme.serifTitle(18))
                    .foregroundColor(AcademyTheme.espressoInk)

                HStack(spacing: 12) {
                    ForEach(PieceType.promotionChoices, id: \.self) { choice in
                        if let move = pendingPromotionMoves.first(where: { $0.promotion == choice }) {
                            Button {
                                pendingPromotionMoves = []
                                selectedSquare = nil
                                onMoveSelected(move)
                            } label: {
                                VStack(spacing: 4) {
                                    StauntonPieceView(piece: Piece(color: color, type: choice))
                                        .frame(width: max(44, sqSize * 0.78), height: max(44, sqSize * 0.78))
                                    Text(choice.displayName)
                                        .font(.caption.weight(.semibold))
                                        .foregroundColor(AcademyTheme.espressoInk)
                                }
                                .padding(10)
                                .background(AcademyTheme.cardElevated)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .stroke(AcademyTheme.warmDivider, lineWidth: 1)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(20)
            .background(AcademyTheme.cardSurface)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .shadow(color: .black.opacity(0.28), radius: 16, x: 0, y: 8)
        }
    }

    // MARK: - Interaction Helpers

    private func canSelectPiece(at sq: Square) -> Bool {
        guard let piece = position.piece(at: sq), piece.color == position.activeColor else {
            return false
        }
        if let allowed = allowedMoverColor, allowed != piece.color {
            return false
        }
        return true
    }

    private func handleTap(on sq: Square) {
        if let sel = selectedSquare {
            if sel == sq {
                selectedSquare = nil
                return
            }
            let matching = position.legalMoves(from: sel).filter { $0.to == sq }
            if !matching.isEmpty {
                resolveMoveMatches(matching)
                return
            }
        }

        if canSelectPiece(at: sq) {
            selectedSquare = sq
        } else {
            selectedSquare = nil
        }
    }

    private func attemptMove(from: Square, to: Square) {
        let matching = position.legalMoves(from: from).filter { $0.to == to }
        if !matching.isEmpty {
            resolveMoveMatches(matching)
        } else {
            selectedSquare = nil
        }
    }

    private func resolveMoveMatches(_ matching: [ChessMove]) {
        if matching.count > 1 && matching.allSatisfy({ $0.promotion != nil }) {
            pendingPromotionMoves = matching
        } else if let move = matching.first {
            selectedSquare = nil
            onMoveSelected(move)
        }
    }

    private func squareForDisplay(row: Int, col: Int) -> Square {
        if orientation == .white {
            return Square(index: (7 - row) * 8 + col)
        } else {
            return Square(index: row * 8 + (7 - col))
        }
    }

    private func square(at point: CGPoint, sqSize: CGFloat) -> Square? {
        let col = Int(floor(point.x / sqSize))
        let row = Int(floor(point.y / sqSize))
        guard (0...7).contains(col), (0...7).contains(row) else { return nil }
        return squareForDisplay(row: row, col: col)
    }

    private func centerPoint(for sq: Square, sqSize: CGFloat) -> CGPoint {
        let col = orientation == .white ? sq.file : (7 - sq.file)
        let row = orientation == .white ? (7 - sq.rank) : sq.rank
        return CGPoint(
            x: (CGFloat(col) + 0.5) * sqSize,
            y: (CGFloat(row) + 0.5) * sqSize
        )
    }
}

public struct EvaluationBarView: View {
    public let centipawns: Int // + favors White, - favors Black
    public let orientation: PieceColor

    public init(centipawns: Int, orientation: PieceColor = .white) {
        self.centipawns = centipawns
        self.orientation = orientation
    }

    private var whiteShare: CGFloat {
        let clamped = max(-900.0, min(900.0, Double(centipawns)))
        let sigmoid = 1.0 / (1.0 + exp(-clamped / 260.0))
        return CGFloat(max(0.06, min(0.94, sigmoid)))
    }

    private var labelText: String {
        if abs(centipawns) >= 50_000 {
            return "M"
        }
        let pawns = Double(centipawns) / 100.0
        if abs(pawns) < 0.15 { return "0.0" }
        return String(format: "%+.1f", pawns)
    }

    public var body: some View {
        GeometryReader { geo in
            let h = geo.size.height
            let whiteHeight = h * whiteShare
            let blackHeight = h - whiteHeight

            ZStack {
                VStack(spacing: 0) {
                    if orientation == .white {
                        Color(red: 0.22, green: 0.17, blue: 0.14)
                            .frame(height: blackHeight)
                        Color(red: 0.98, green: 0.96, blue: 0.92)
                            .frame(height: whiteHeight)
                    } else {
                        Color(red: 0.98, green: 0.96, blue: 0.92)
                            .frame(height: whiteHeight)
                        Color(red: 0.22, green: 0.17, blue: 0.14)
                            .frame(height: blackHeight)
                    }
                }
                .animation(.easeInOut(duration: 0.32), value: whiteShare)

                VStack {
                    if (orientation == .white && centipawns < 0) || (orientation == .black && centipawns >= 0) {
                        Text(labelText)
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .foregroundColor(orientation == .white ? .white : AcademyTheme.espressoInk)
                            .padding(.top, 5)
                        Spacer()
                    } else {
                        Spacer()
                        Text(labelText)
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .foregroundColor(orientation == .white ? AcademyTheme.espressoInk : .white)
                            .padding(.bottom, 5)
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(AcademyTheme.warmDivider, lineWidth: 1)
            )
        }
        .frame(width: 26)
    }
}
