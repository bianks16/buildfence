import SwiftUI

// MARK: - Custom 5-tab shell

enum MainTab: Int, CaseIterable {
    case runs, posts, panels, gates, reports
    var title: String {
        switch self {
        case .runs: return "Runs"
        case .posts: return "Posts"
        case .panels: return "Panels"
        case .gates: return "Gates"
        case .reports: return "Reports"
        }
    }
    var icon: String {
        switch self {
        case .runs: return "map.fill"
        case .posts: return "chart.bar.fill"
        case .panels: return "rectangle.grid.1x2.fill"
        case .gates: return "key.fill"
        case .reports: return "doc.text.fill"
        }
    }
}

struct MainTabView: View {
    @EnvironmentObject var runStore: RunStore
    @State private var tab: MainTab = .runs

    var body: some View {
        ZStack(alignment: .bottom) {
            Theme.bg.ignoresSafeArea()

            Group {
                switch tab {
                case .runs:    RunsHub()
                case .posts:   PostsHub()
                case .panels:  PanelsHub()
                case .gates:   GatesHub()
                case .reports: ReportsHub()
                }
            }
            .padding(.bottom, 6)

            customTabBar
        }
    }

    private var customTabBar: some View {
        HStack(spacing: 0) {
            ForEach(MainTab.allCases, id: \.self) { item in
                let selected = tab == item
                Button(action: {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) { tab = item }
                }) {
                    VStack(spacing: 4) {
                        Image(systemName: item.icon)
                            .font(.system(size: 18, weight: .semibold))
                        Text(item.title)
                            .font(.system(size: 10, weight: .semibold))
                    }
                    .foregroundColor(selected ? Theme.primary : Theme.textMuted)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .background(
                        Group {
                            if selected {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Theme.primary.opacity(0.14))
                                    .padding(.horizontal, 6)
                            }
                        }
                    )
                }
                .buttonStyle(ScaleButtonStyle(scale: 0.9))
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 8)
        .padding(.bottom, 24)
        .background(
            Color(UIColor(rgb: 0x0B1726)).opacity(0.98)
                .overlay(Rectangle().fill(Theme.divider).frame(height: 1), alignment: .top)
                .ignoresSafeArea(edges: .bottom)
        )
    }
}

// MARK: - Reusable hub building blocks

struct HubScrollContainer<Content: View>: View {
    let title: String
    var subtitle: String? = nil
    let content: Content
    init(title: String, subtitle: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title; self.subtitle = subtitle; self.content = content()
    }
    var body: some View {
        ZStack {
            Theme.bgGradient.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    SectionHeader(title: title, subtitle: subtitle)
                        .padding(.top, 8)
                    content
                    Color.clear.frame(height: 90)   // clear the tab bar
                }
                .padding(.horizontal, 18)
            }
        }
    }
}

// A navigation card that links to a calculator/screen.
struct NavCard<Destination: View>: View {
    let icon: String
    let title: String
    let subtitle: String
    var tint: Color = Theme.primary
    var fire: Bool = false
    let destination: Destination

    init(icon: String, title: String, subtitle: String, tint: Color = Theme.primary, fire: Bool = false,
         @ViewBuilder destination: () -> Destination) {
        self.icon = icon; self.title = title; self.subtitle = subtitle
        self.tint = tint; self.fire = fire; self.destination = destination()
    }

    var body: some View {
        NavigationLink(destination: destination) {
            FenceCard {
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12).fill(tint.opacity(0.16)).frame(width: 46, height: 46)
                        Image(systemName: icon).font(.system(size: 20, weight: .semibold)).foregroundColor(tint)
                    }
                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: 6) {
                            Text(title).font(.system(size: 16, weight: .bold)).foregroundColor(Theme.textPrimary)
                            if fire { Text("🔥").font(.system(size: 12)) }
                        }
                        Text(subtitle).font(.system(size: 12)).foregroundColor(Theme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer()
                    Image(systemName: "chevron.right").font(.system(size: 13, weight: .bold)).foregroundColor(Theme.textMuted)
                }
            }
        }
        .buttonStyle(ScaleButtonStyle(scale: 0.98))
    }
}

// Active-run banner + picker shown atop calculator hubs.
struct ActiveRunBanner: View {
    @EnvironmentObject var runStore: RunStore
    var body: some View {
        if let run = runStore.activeRun {
            FenceCard(tint: Theme.cardAlt) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("ACTIVE RUN").font(.system(size: 10, weight: .heavy)).foregroundColor(Theme.textMuted)
                        Text(run.title).font(.system(size: 16, weight: .bold)).foregroundColor(Theme.textPrimary)
                    }
                    Spacer()
                    if runStore.runs.count > 1 {
                        Menu {
                            ForEach(runStore.runs) { r in
                                Button(action: { runStore.setActive(r) }) {
                                    Label(r.title, systemImage: r.id == run.id ? "checkmark" : "")
                                }
                            }
                        } label: {
                            HStack(spacing: 5) {
                                Text("Switch").font(.system(size: 13, weight: .semibold))
                                Image(systemName: "chevron.up.chevron.down").font(.system(size: 11))
                            }
                            .foregroundColor(Theme.line)
                            .padding(.horizontal, 12).padding(.vertical, 7)
                            .background(Capsule().fill(Theme.line.opacity(0.14)))
                        }
                    }
                }
            }
        } else {
            FenceCard {
                HStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle.fill").foregroundColor(Theme.attention)
                    Text("No active run. Create one in the Runs tab to use these tools.")
                        .font(.system(size: 13, weight: .medium)).foregroundColor(Theme.textSecondary)
                }
            }
        }
    }
}
