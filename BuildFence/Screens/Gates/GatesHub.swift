import SwiftUI

// MARK: - Gates tab hub

struct GatesHub: View {
    var body: some View {
        NavigationView {
            HubScrollContainer(title: "Gates", subtitle: "Openings, swing & hardware") {
                ActiveRunBanner()
                NavCard(icon: "key.fill", title: "Gate Planner",
                        subtitle: "Width, swing & hardware kit", tint: Theme.gate, fire: true) { GatePlannerScreen() }
            }
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}
