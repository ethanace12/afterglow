import SwiftUI

@main
struct AfterglowApp: App {
    @State private var collection = CoverCollection()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(collection)
                .preferredColorScheme(.light)
                .tint(Palette.ink)
        }
    }
}
