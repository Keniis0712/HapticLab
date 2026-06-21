import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            UIKitHapticsView()
                .tabItem { Label("基础", systemImage: "waveform") }
            RemoteConfigView()
                .tabItem { Label("远程配置", systemImage: "network") }
        }
    }
}
