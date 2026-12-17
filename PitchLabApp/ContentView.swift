import SwiftUI

struct ContentView: View {
    @Binding var selectedTab: Int

    var body: some View {
        TabView(selection: $selectedTab) {
            PracticeView()
                .tabItem {
                    Label("即時練耳", systemImage: "headphones")
                }
                .tag(0)

            TunerView()
                .tabItem {
                    Label("唱音準", systemImage: "mic.fill")
                }
                .tag(1)

            TheoryReferenceView()
                .tabItem {
                    Label("樂理百科", systemImage: "book.closed.fill")
                }
                .tag(2)
        }
        .tint(.indigo)
    }
}
