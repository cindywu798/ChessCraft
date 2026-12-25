import SwiftUI

@main
public struct ChessCraftApp: App {
    @StateObject private var progressStore = ProgressStore()

    public init() {}

    public var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(progressStore)
                .preferredColorScheme(.light)
        }
    }
}
