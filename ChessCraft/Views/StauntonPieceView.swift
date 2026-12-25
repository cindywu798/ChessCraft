import SwiftUI

/// Bespoke Staunton-inspired pure vector chess pieces rendered via SwiftUI Canvas.
/// Crisp at every iPad Retina resolution with zero emoji/font inconsistencies.
public struct StauntonPieceView: View {
    public let piece: Piece

    public init(piece: Piece) {
        self.piece = piece
    }

    public var body: some View {
        Canvas { context, size in
            let s = min(size.width, size.height)
            let ox = (size.width - s) / 2
            let oy = (size.height - s) / 2
            let transform = CGAffineTransform(translationX: ox, y: oy).scaledBy(x: s / 100.0, y: s / 100.0)

            let isWhite = piece.color == .white

            let fillGrad = GraphicsContext.Shading.linearGradient(
                Gradient(colors: isWhite
                    ? [Color(red: 1.0, green: 0.992, blue: 0.968), Color(red: 0.918, green: 0.862, blue: 0.768)]
                    : [Color(red: 0.285, green: 0.212, blue: 0.172), Color(red: 0.105, green: 0.074, blue: 0.058)]
                ),
                startPoint: CGPoint(x: ox + s * 0.22, y: oy + s * 0.12),
                endPoint: CGPoint(x: ox + s * 0.82, y: oy + s * 0.92)
            )

            let strokeColor = isWhite
                ? Color(red: 0.225, green: 0.145, blue: 0.095)
                : Color(red: 0.075, green: 0.050, blue: 0.036)

            let detailStroke = isWhite
                ? Color(red: 0.28, green: 0.18, blue: 0.12).opacity(0.85)
                : Color(red: 0.87, green: 0.78, blue: 0.64).opacity(0.72)

            let outlineWidth = max(1.3, s * 0.034)
            let detailWidth = max(1.0, s * 0.022)

            // Subtle grounded oval shadow
            let shadowRect = CGRect(x: 18, y: 84, width: 64, height: 10).applying(transform)
            context.fill(Path(ellipseIn: shadowRect), with: .color(.black.opacity(0.20)))

            let mainPath = pieceSilhouette(piece.type).applying(transform)
            context.fill(mainPath, with: fillGrad)
            context.stroke(mainPath, with: .color(strokeColor), style: StrokeStyle(lineWidth: outlineWidth, lineCap: .round, lineJoin: .round))

            // Specular highlight strip on black pieces so silhouettes shine clearly on dark wood
            if !isWhite {
                context.stroke(
                    mainPath,
                    with: .color(Color(red: 0.93, green: 0.86, blue: 0.74).opacity(0.28)),
                    style: StrokeStyle(lineWidth: max(0.8, s * 0.014), lineCap: .round, lineJoin: .round)
                )
            }

            let details = pieceDetails(piece.type).applying(transform)
            context.stroke(details, with: .color(detailStroke), style: StrokeStyle(lineWidth: detailWidth, lineCap: .round, lineJoin: .round))

            // Small decorative orbs on Queen crown or Bishop finial
            if piece.type == .queen {
                let tips: [CGPoint] = [
                    CGPoint(x: 16, y: 27), CGPoint(x: 32, y: 20), CGPoint(x: 50, y: 17),
                    CGPoint(x: 68, y: 20), CGPoint(x: 84, y: 27)
                ]
                for pt in tips {
                    let orb = Path(ellipseIn: CGRect(x: pt.x - 4.2, y: pt.y - 4.2, width: 8.4, height: 8.4)).applying(transform)
                    context.fill(orb, with: fillGrad)
                    context.stroke(orb, with: .color(strokeColor), lineWidth: outlineWidth * 0.82)
                }
            } else if piece.type == .knight {
                // Crisp carved eye & nostril detail
                let eye = Path(ellipseIn: CGRect(x: 36, y: 31, width: 4.6, height: 4.6)).applying(transform)
                context.fill(eye, with: .color(detailStroke))
            }
        }
        .accessibilityLabel("\(piece.color.displayName) \(piece.type.displayName)")
    }

    private func pieceSilhouette(_ type: PieceType) -> Path {
        var p = Path()
        switch type {
        case .pawn:
            // Head
            p.addEllipse(in: CGRect(x: 35, y: 16, width: 30, height: 30))
            // Collar & flared body
            p.move(to: CGPoint(x: 37, y: 44))
            p.addCurve(to: CGPoint(x: 24, y: 76), control1: CGPoint(x: 36, y: 56), control2: CGPoint(x: 28, y: 66))
            p.addLine(to: CGPoint(x: 20, y: 80))
            p.addLine(to: CGPoint(x: 20, y: 88))
            p.addLine(to: CGPoint(x: 80, y: 88))
            p.addLine(to: CGPoint(x: 80, y: 80))
            p.addLine(to: CGPoint(x: 76, y: 76))
            p.addCurve(to: CGPoint(x: 63, y: 44), control1: CGPoint(x: 72, y: 66), control2: CGPoint(x: 64, y: 56))
            p.closeSubpath()

        case .rook:
            // Battlements
            p.move(to: CGPoint(x: 22, y: 16))
            p.addLine(to: CGPoint(x: 33, y: 16))
            p.addLine(to: CGPoint(x: 33, y: 26))
            p.addLine(to: CGPoint(x: 44, y: 26))
            p.addLine(to: CGPoint(x: 44, y: 16))
            p.addLine(to: CGPoint(x: 56, y: 16))
            p.addLine(to: CGPoint(x: 56, y: 26))
            p.addLine(to: CGPoint(x: 67, y: 26))
            p.addLine(to: CGPoint(x: 67, y: 16))
            p.addLine(to: CGPoint(x: 78, y: 16))
            p.addLine(to: CGPoint(x: 78, y: 34))
            p.addLine(to: CGPoint(x: 70, y: 40))
            p.addLine(to: CGPoint(x: 73, y: 74))
            p.addLine(to: CGPoint(x: 82, y: 80))
            p.addLine(to: CGPoint(x: 82, y: 88))
            p.addLine(to: CGPoint(x: 18, y: 88))
            p.addLine(to: CGPoint(x: 18, y: 80))
            p.addLine(to: CGPoint(x: 27, y: 74))
            p.addLine(to: CGPoint(x: 30, y: 40))
            p.addLine(to: CGPoint(x: 22, y: 34))
            p.closeSubpath()

        case .knight:
            p.move(to: CGPoint(x: 22, y: 88))
            p.addLine(to: CGPoint(x: 80, y: 88))
            p.addLine(to: CGPoint(x: 80, y: 80))
            p.addLine(to: CGPoint(x: 74, y: 74))
            // Sweeping arched mane & neck
            p.addCurve(to: CGPoint(x: 75, y: 34), control1: CGPoint(x: 78, y: 58), control2: CGPoint(x: 80, y: 46))
            p.addCurve(to: CGPoint(x: 54, y: 15), control1: CGPoint(x: 70, y: 20), control2: CGPoint(x: 62, y: 16))
            // Ear
            p.addLine(to: CGPoint(x: 49, y: 10))
            p.addLine(to: CGPoint(x: 45, y: 18))
            // Forehead down to snout
            p.addCurve(to: CGPoint(x: 20, y: 44), control1: CGPoint(x: 34, y: 22), control2: CGPoint(x: 26, y: 34))
            p.addCurve(to: CGPoint(x: 27, y: 54), control1: CGPoint(x: 18, y: 50), control2: CGPoint(x: 21, y: 54))
            // Jawline & chest
            p.addLine(to: CGPoint(x: 43, y: 47))
            p.addCurve(to: CGPoint(x: 26, y: 74), control1: CGPoint(x: 45, y: 58), control2: CGPoint(x: 32, y: 64))
            p.addLine(to: CGPoint(x: 22, y: 80))
            p.closeSubpath()

        case .bishop:
            // Top finial orb
            p.addEllipse(in: CGRect(x: 44, y: 10, width: 12, height: 12))
            // Mitre dome
            p.move(to: CGPoint(x: 50, y: 21))
            p.addCurve(to: CGPoint(x: 70, y: 48), control1: CGPoint(x: 67, y: 25), control2: CGPoint(x: 74, y: 38))
            p.addCurve(to: CGPoint(x: 66, y: 68), control1: CGPoint(x: 68, y: 56), control2: CGPoint(x: 65, y: 62))
            p.addLine(to: CGPoint(x: 78, y: 78))
            p.addLine(to: CGPoint(x: 78, y: 88))
            p.addLine(to: CGPoint(x: 22, y: 88))
            p.addLine(to: CGPoint(x: 22, y: 78))
            p.addLine(to: CGPoint(x: 34, y: 68))
            p.addCurve(to: CGPoint(x: 30, y: 48), control1: CGPoint(x: 35, y: 62), control2: CGPoint(x: 32, y: 56))
            p.addCurve(to: CGPoint(x: 50, y: 21), control1: CGPoint(x: 26, y: 38), control2: CGPoint(x: 33, y: 25))
            p.closeSubpath()

        case .queen:
            p.move(to: CGPoint(x: 20, y: 88))
            p.addLine(to: CGPoint(x: 80, y: 88))
            p.addLine(to: CGPoint(x: 80, y: 79))
            p.addLine(to: CGPoint(x: 73, y: 71))
            p.addLine(to: CGPoint(x: 84, y: 30))
            p.addLine(to: CGPoint(x: 67, y: 50))
            p.addLine(to: CGPoint(x: 68, y: 23))
            p.addLine(to: CGPoint(x: 55, y: 47))
            p.addLine(to: CGPoint(x: 50, y: 20))
            p.addLine(to: CGPoint(x: 45, y: 47))
            p.addLine(to: CGPoint(x: 32, y: 23))
            p.addLine(to: CGPoint(x: 33, y: 50))
            p.addLine(to: CGPoint(x: 16, y: 30))
            p.addLine(to: CGPoint(x: 27, y: 71))
            p.addLine(to: CGPoint(x: 20, y: 79))
            p.closeSubpath()

        case .king:
            // Cross finial
            p.addRoundedRect(in: CGRect(x: 46.5, y: 8, width: 7, height: 22), cornerSize: CGSize(width: 2, height: 2))
            p.addRoundedRect(in: CGRect(x: 39, y: 13.5, width: 22, height: 6.5), cornerSize: CGSize(width: 2, height: 2))
            // Royal lobed crown body
            p.move(to: CGPoint(x: 50, y: 32))
            p.addCurve(to: CGPoint(x: 80, y: 44), control1: CGPoint(x: 60, y: 26), control2: CGPoint(x: 80, y: 29))
            p.addCurve(to: CGPoint(x: 72, y: 72), control1: CGPoint(x: 80, y: 58), control2: CGPoint(x: 74, y: 66))
            p.addLine(to: CGPoint(x: 80, y: 79))
            p.addLine(to: CGPoint(x: 80, y: 88))
            p.addLine(to: CGPoint(x: 20, y: 88))
            p.addLine(to: CGPoint(x: 20, y: 79))
            p.addLine(to: CGPoint(x: 28, y: 72))
            p.addCurve(to: CGPoint(x: 20, y: 44), control1: CGPoint(x: 26, y: 66), control2: CGPoint(x: 20, y: 58))
            p.addCurve(to: CGPoint(x: 50, y: 32), control1: CGPoint(x: 20, y: 29), control2: CGPoint(x: 40, y: 26))
            p.closeSubpath()
        }
        return p
    }

    private func pieceDetails(_ type: PieceType) -> Path {
        var d = Path()
        switch type {
        case .pawn:
            d.move(to: CGPoint(x: 33, y: 47))
            d.addLine(to: CGPoint(x: 67, y: 47))
            d.move(to: CGPoint(x: 24, y: 78))
            d.addLine(to: CGPoint(x: 76, y: 78))

        case .rook:
            d.move(to: CGPoint(x: 30, y: 39))
            d.addLine(to: CGPoint(x: 70, y: 39))
            d.move(to: CGPoint(x: 27, y: 74))
            d.addLine(to: CGPoint(x: 73, y: 74))
            d.move(to: CGPoint(x: 21, y: 81))
            d.addLine(to: CGPoint(x: 79, y: 81))

        case .knight:
            // Flowing mane accent & base ring
            d.move(to: CGPoint(x: 57, y: 24))
            d.addCurve(to: CGPoint(x: 65, y: 68), control1: CGPoint(x: 70, y: 35), control2: CGPoint(x: 70, y: 52))
            d.move(to: CGPoint(x: 25, y: 79))
            d.addLine(to: CGPoint(x: 76, y: 79))

        case .bishop:
            // Classic diagonal mitre slash & collar
            d.move(to: CGPoint(x: 44, y: 44))
            d.addLine(to: CGPoint(x: 58, y: 32))
            d.move(to: CGPoint(x: 35, y: 67))
            d.addLine(to: CGPoint(x: 65, y: 67))
            d.move(to: CGPoint(x: 25, y: 79))
            d.addLine(to: CGPoint(x: 75, y: 79))

        case .queen:
            d.move(to: CGPoint(x: 29, y: 71))
            d.addCurve(to: CGPoint(x: 71, y: 71), control1: CGPoint(x: 42, y: 67), control2: CGPoint(x: 58, y: 67))
            d.move(to: CGPoint(x: 23, y: 79))
            d.addLine(to: CGPoint(x: 77, y: 79))

        case .king:
            // Central seam & crown band
            d.move(to: CGPoint(x: 50, y: 33))
            d.addLine(to: CGPoint(x: 50, y: 66))
            d.move(to: CGPoint(x: 29, y: 71))
            d.addCurve(to: CGPoint(x: 71, y: 71), control1: CGPoint(x: 42, y: 66), control2: CGPoint(x: 58, y: 66))
            d.move(to: CGPoint(x: 23, y: 79))
            d.addLine(to: CGPoint(x: 77, y: 79))
        }
        return d
    }
}
