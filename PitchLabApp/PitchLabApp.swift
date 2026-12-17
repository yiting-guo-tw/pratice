import SwiftUI

@main
struct PitchLabApp: App {
    @State private var selectedTab: Int = 0

    var body: some Scene {
        WindowGroup {
            ContentView(selectedTab: $selectedTab)
                .onOpenURL { url in
                    if url.scheme == "pitchwidget", url.host == "tuner" {
                        selectedTab = 1
                    }
                }
        }
    }
}
