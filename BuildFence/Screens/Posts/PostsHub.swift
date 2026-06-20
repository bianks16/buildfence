import SwiftUI

// MARK: - Posts tab hub

struct PostsHub: View {
    var body: some View {
        NavigationView {
            HubScrollContainer(title: "Posts", subtitle: "Spacing, special posts, slope & footings") {
                ActiveRunBanner()
                NavCard(icon: "chart.bar.fill", title: "Post Spacing",
                        subtitle: "Even split with no short last bay", tint: Theme.primary, fire: true) { PostSpacingScreen() }
                NavCard(icon: "arrow.up.left.and.arrow.down.right", title: "Corner & End Posts",
                        subtitle: "Reinforced corner / end / gate posts", tint: Theme.secondary) { CornerEndPostsScreen() }
                NavCard(icon: "line.diagonal", title: "Slope Handling",
                        subtitle: "Stepped or raked on a slope", tint: Theme.attention, fire: true) { SlopeHandlingScreen() }
                NavCard(icon: "cylinder.fill", title: "Post Hole & Concrete",
                        subtitle: "Depth, diameter & concrete per hole", tint: Theme.line, fire: true) { PostHoleConcreteScreen() }
            }
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}
