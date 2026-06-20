import SwiftUI

// MARK: - Reports tab hub

struct ReportsHub: View {
    var body: some View {
        NavigationView {
            HubScrollContainer(title: "Reports", subtitle: "Materials, cost, export & reminders") {
                ActiveRunBanner()
                NavCard(icon: "shippingbox.fill", title: "Material List",
                        subtitle: "Full bill of materials with reserve", tint: Theme.secondary) { MaterialListScreen() }
                NavCard(icon: "dollarsign.circle.fill", title: "Cost Estimate",
                        subtitle: "Posts, panels, concrete & gates", tint: Theme.ok) { CostEstimateScreen() }
                NavCard(icon: "doc.text.fill", title: "Reports & Export",
                        subtitle: "Build a clean PDF report", tint: Theme.line) { ReportsExportScreen() }
                NavCard(icon: "bell.fill", title: "Reminders Center",
                        subtitle: "Local nudges for each build step", tint: Theme.primary) { RemindersScreen() }
                NavCard(icon: "gearshape.fill", title: "Settings",
                        subtitle: "Theme, units, currency & data", tint: Theme.textSecondary) { SettingsView() }
            }
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}
