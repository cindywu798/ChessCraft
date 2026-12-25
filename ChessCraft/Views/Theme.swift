import SwiftUI

public enum AcademyTheme {
    // Warm Tactile Wood Academy Palette
    public static let parchment = Color(red: 0.965, green: 0.945, blue: 0.906)       // #F6F1E7
    public static let cardSurface = Color(red: 0.996, green: 0.990, blue: 0.976)     // #FEFDF9
    public static let cardElevated = Color(red: 0.984, green: 0.969, blue: 0.941)    // #FBF7F0
    public static let warmDivider = Color(red: 0.890, green: 0.847, blue: 0.776)     // #E3D8C6

    public static let espressoInk = Color(red: 0.141, green: 0.102, blue: 0.078)     // #241A14
    public static let umberSecondary = Color(red: 0.420, green: 0.353, blue: 0.298)  // #6B5A4C

    public static let walnutDark = Color(red: 0.239, green: 0.149, blue: 0.098)      // #3D2619
    public static let walnutMedium = Color(red: 0.380, green: 0.243, blue: 0.157)    // #613E28
    public static let brassGold = Color(red: 0.769, green: 0.584, blue: 0.251)       // #C49540
    public static let brassSoft = Color(red: 0.961, green: 0.914, blue: 0.808)       // #F5E9CE

    public static let coachEmerald = Color(red: 0.169, green: 0.478, blue: 0.345)    // #2B7A58
    public static let coachEmeraldSoft = Color(red: 0.894, green: 0.957, blue: 0.925)
    public static let dangerCrimson = Color(red: 0.788, green: 0.259, blue: 0.220)   // #C94238
    public static let dangerSoft = Color(red: 0.984, green: 0.906, blue: 0.898)
    public static let hintBlue = Color(red: 0.204, green: 0.435, blue: 0.678)        // #346FAD

    public static func arrowColor(for style: BoardArrowStyle) -> Color {
        switch style {
        case .coachGreen: return Color(red: 0.165, green: 0.569, blue: 0.388).opacity(0.84)
        case .tacticGold: return Color(red: 0.847, green: 0.596, blue: 0.165).opacity(0.84)
        case .dangerRed: return Color(red: 0.831, green: 0.259, blue: 0.220).opacity(0.82)
        case .hintBlue: return Color(red: 0.204, green: 0.486, blue: 0.780).opacity(0.84)
        }
    }

    public static func serifTitle(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }
}

public struct AcademyCardModifier: ViewModifier {
    var padding: CGFloat = 16
    var cornerRadius: CGFloat = 18

    public func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(AcademyTheme.cardSurface)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(AcademyTheme.warmDivider, lineWidth: 1)
            )
            .shadow(color: AcademyTheme.walnutDark.opacity(0.06), radius: 10, x: 0, y: 4)
    }
}

public extension View {
    func academyCard(padding: CGFloat = 16, cornerRadius: CGFloat = 18) -> some View {
        modifier(AcademyCardModifier(padding: padding, cornerRadius: cornerRadius))
    }
}

public struct CoachAvatarBadge: View {
    public var size: CGFloat = 42

    public init(size: CGFloat = 42) {
        self.size = size
    }

    public var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [AcademyTheme.walnutMedium, AcademyTheme.walnutDark],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Circle()
                .stroke(AcademyTheme.brassGold, lineWidth: 2)
            Image(systemName: "graduationcap.fill")
                .font(.system(size: size * 0.44, weight: .semibold))
                .foregroundColor(AcademyTheme.brassSoft)
        }
        .frame(width: size, height: size)
    }
}

public struct PrimaryWoodButtonStyle: ButtonStyle {
    var tint: Color = AcademyTheme.walnutDark

    public init(tint: Color = AcademyTheme.walnutDark) {
        self.tint = tint
    }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .semibold))
            .foregroundColor(.white)
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(tint.opacity(configuration.isPressed ? 0.85 : 1.0))
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeOut(duration: 0.14), value: configuration.isPressed)
    }
}

public struct SecondaryParchmentButtonStyle: ButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .semibold))
            .foregroundColor(AcademyTheme.espressoInk)
            .padding(.horizontal, 16)
            .padding(.vertical, 11)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(configuration.isPressed ? AcademyTheme.warmDivider.opacity(0.6) : AcademyTheme.cardElevated)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(AcademyTheme.warmDivider, lineWidth: 1.2)
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeOut(duration: 0.14), value: configuration.isPressed)
    }
}
