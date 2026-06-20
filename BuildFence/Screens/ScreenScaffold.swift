import SwiftUI

// MARK: - Resolve the active run into an editable binding, or show an empty state

struct RunGate<Content: View>: View {
    @EnvironmentObject var runStore: RunStore
    let content: (Binding<FenceRun>) -> Content

    init(content: @escaping (Binding<FenceRun>) -> Content) {
        self.content = content
    }

    var body: some View {
        if let id = (runStore.activeRunID ?? runStore.runs.first?.id),
           let binding = runStore.binding(for: id) {
            content(binding)
        } else {
            EmptyRunState()
        }
    }
}

struct EmptyRunState: View {
    var body: some View {
        ZStack {
            Theme.bgGradient.ignoresSafeArea()
            VStack(spacing: 14) {
                Image(systemName: "ruler.fill")
                    .font(.system(size: 44, weight: .bold))
                    .foregroundColor(Theme.primary.opacity(0.7))
                Text("No active run yet")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Theme.titleOnBg)
                Text("Open the Runs tab and create a run to start planning.")
                    .font(.system(size: 14))
                    .foregroundColor(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
        }
    }
}

// MARK: - Standard calculator screen container (dark bg, scroll, toast)

struct CalcContainer<Content: View>: View {
    let title: String
    @Binding var toast: String?
    let content: Content

    init(_ title: String, toast: Binding<String?>, @ViewBuilder content: () -> Content) {
        self.title = title
        self._toast = toast
        self.content = content()
    }

    var body: some View {
        ZStack {
            Theme.bgGradient.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    content
                    Color.clear.frame(height: 30)
                }
                .padding(.horizontal, 18)
                .padding(.top, 6)
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toast($toast)
        .onChange(of: toast) { value in
            guard value != nil else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
                withAnimation { toast = nil }
            }
        }
    }
}

// A small section title used inside calculator screens.
struct CalcSection<Content: View>: View {
    let title: String
    var icon: String? = nil
    let content: Content
    init(_ title: String, icon: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title; self.icon = icon; self.content = content()
    }
    var body: some View {
        FenceCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 7) {
                    if let icon = icon {
                        Image(systemName: icon).font(.system(size: 14, weight: .bold)).foregroundColor(Theme.primary)
                    }
                    Text(title).font(.system(size: 15, weight: .bold)).foregroundColor(Theme.textPrimary)
                }
                content
            }
        }
    }
}

// Result chip row helper
struct ResultRow: View {
    let label: String
    let value: String
    var tint: Color = Theme.textPrimary
    var body: some View {
        HStack {
            Text(label).font(.system(size: 14)).foregroundColor(Theme.textSecondary)
            Spacer()
            Text(value).font(.system(size: 15, weight: .bold)).foregroundColor(tint)
        }
    }
}

// Picker row (segmented-like) for enums
struct EnumPicker<T: Hashable>: View {
    let label: String
    let options: [T]
    let title: (T) -> String
    @Binding var selection: T
    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(label).font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.textSecondary)
            ChipRow(options: options, title: title, selection: $selection)
        }
    }
}
