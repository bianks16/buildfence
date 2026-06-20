import SwiftUI

// MARK: - Panels tab hub

struct PanelsHub: View {
    var body: some View {
        NavigationView {
            HubScrollContainer(title: "Panels", subtitle: "Sections, rails & height") {
                ActiveRunBanner()
                NavCard(icon: "rectangle.grid.1x2.fill", title: "Panel / Picket Count",
                        subtitle: "Even gaps across the line", tint: Theme.primary, fire: true) { PanelCountScreen() }
                NavCard(icon: "wrench.and.screwdriver.fill", title: "Rail & Fixings",
                        subtitle: "Rails, brackets, screws, caps", tint: Theme.secondary) { RailFixingsScreen() }
                NavCard(icon: "ruler.fill", title: "Height & Privacy",
                        subtitle: "Height, bottom gap, boundary notes", tint: Theme.line) { HeightPrivacyScreen() }
            }
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}
