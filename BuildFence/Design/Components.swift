import SwiftUI

// MARK: - Reusable styled components for Build Fence (iOS 14 safe)

// Tap-scale interaction used on all custom buttons.
struct ScaleButtonStyle: ButtonStyle {
    var scale: CGFloat = 0.96
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

// MARK: Buttons

struct PrimaryButton: View {
    let title: String
    var icon: String? = nil
    var enabled: Bool = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon = icon { Image(systemName: icon) }
                Text(title).fontWeight(.bold)
            }
            .font(.system(size: 16, weight: .bold))
            .foregroundColor(Color(UIColor(rgb: 0x0E1B2C)))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Theme.primaryGradient)
            )
            .shadow(color: Theme.primary.opacity(0.35), radius: 12, x: 0, y: 6)
            .opacity(enabled ? 1 : 0.5)
        }
        .buttonStyle(ScaleButtonStyle())
        .disabled(!enabled)
    }
}

struct SecondaryButton: View {
    let title: String
    var icon: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon = icon { Image(systemName: icon) }
                Text(title).fontWeight(.semibold)
            }
            .font(.system(size: 15, weight: .semibold))
            .foregroundColor(Color(UIColor(rgb: 0x0E1B2C)))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .background(
                RoundedRectangle(cornerRadius: 13)
                    .fill(Theme.secondary)
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

struct GhostButton: View {
    let title: String
    var icon: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 7) {
                if let icon = icon { Image(systemName: icon) }
                Text(title)
            }
            .font(.system(size: 14, weight: .semibold))
            .foregroundColor(Theme.line)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Theme.line.opacity(0.55), lineWidth: 1.4)
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

struct DangerButton: View {
    let title: String
    var icon: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon = icon { Image(systemName: icon) }
                Text(title).fontWeight(.semibold)
            }
            .font(.system(size: 15, weight: .semibold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .background(RoundedRectangle(cornerRadius: 13).fill(Theme.defect))
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: Card container

struct FenceCard<Content: View>: View {
    var padding: CGFloat = 16
    var tint: Color? = nil
    let content: Content
    init(padding: CGFloat = 16, tint: Color? = nil, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.tint = tint
        self.content = content()
    }
    var body: some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(tint ?? Theme.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Theme.cardBorder.opacity(0.6), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.18), radius: 10, x: 0, y: 5)
    }
}

// MARK: Section header on the dark background

struct SectionHeader: View {
    let title: String
    var subtitle: String? = nil
    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.system(size: 22, weight: .heavy))
                .foregroundColor(Theme.titleOnBg)
            if let subtitle = subtitle {
                Text(subtitle)
                    .font(.system(size: 13))
                    .foregroundColor(Theme.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: Labeled text field

struct LabeledField: View {
    let label: String
    @Binding var text: String
    var placeholder: String = ""
    var keyboard: UIKeyboardType = .default

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(Theme.textSecondary)
            TextField(placeholder, text: $text)
                .keyboardType(keyboard)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Theme.textPrimary)
                .padding(.horizontal, 12)
                .padding(.vertical, 11)
                .background(RoundedRectangle(cornerRadius: 11).fill(Theme.bgSoft))
                .overlay(RoundedRectangle(cornerRadius: 11).stroke(Theme.cardBorder.opacity(0.5), lineWidth: 1))
        }
    }
}

// Numeric field bound to a Double through a String proxy.
struct NumberField: View {
    let label: String
    @Binding var value: Double
    var suffix: String = ""

    @State private var proxy: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(Theme.textSecondary)
            HStack(spacing: 6) {
                TextField("0", text: $proxy)
                    .keyboardType(.decimalPad)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Theme.textPrimary)
                    .onChange(of: proxy) { newValue in
                        let cleaned = newValue.replacingOccurrences(of: ",", with: ".")
                        if let v = Double(cleaned) { value = v }
                        else if cleaned.isEmpty { value = 0 }
                    }
                if !suffix.isEmpty {
                    Text(suffix)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Theme.textMuted)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 11)
            .background(RoundedRectangle(cornerRadius: 11).fill(Theme.bgSoft))
            .overlay(RoundedRectangle(cornerRadius: 11).stroke(Theme.cardBorder.opacity(0.5), lineWidth: 1))
        }
        .onAppear { proxy = NumberFormatterHelper.trim(value) }
    }
}

enum NumberFormatterHelper {
    static func trim(_ v: Double) -> String {
        if v == v.rounded() { return String(Int(v)) }
        return String(format: "%.2f", v)
    }
}

// MARK: Selectable chips row

struct ChipRow<T: Hashable>: View {
    let options: [T]
    let title: (T) -> String
    @Binding var selection: T
    var icon: ((T) -> String)? = nil

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 9) {
                ForEach(options, id: \.self) { opt in
                    let selected = opt == selection
                    Button(action: {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) { selection = opt }
                    }) {
                        HStack(spacing: 6) {
                            if let icon = icon { Image(systemName: icon(opt)).font(.system(size: 12)) }
                            Text(title(opt)).font(.system(size: 14, weight: .semibold))
                        }
                        .foregroundColor(selected ? Color(UIColor(rgb: 0x0E1B2C)) : Theme.textSecondary)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(selected ? Theme.primary : Theme.bgSoft)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(selected ? Color.clear : Theme.cardBorder.opacity(0.5), lineWidth: 1)
                        )
                    }
                    .buttonStyle(ScaleButtonStyle(scale: 0.93))
                }
            }
            .padding(.vertical, 2)
        }
    }
}

// MARK: Stat pill

struct StatPill: View {
    let value: String
    let label: String
    var tint: Color = Theme.primary
    var body: some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.system(size: 20, weight: .heavy))
                .foregroundColor(tint)
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(RoundedRectangle(cornerRadius: 13).fill(Theme.cardAlt))
    }
}

// MARK: Readiness / progress bar

struct ReadinessBar: View {
    var value: Double           // 0…1
    var tint: Color = Theme.ok
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Theme.bgSoft)
                Capsule()
                    .fill(tint)
                    .frame(width: max(6, geo.size.width * CGFloat(min(1, max(0, value)))))
            }
        }
        .frame(height: 12)
    }
}

// MARK: Status badge

struct StatusBadge: View {
    let text: String
    let tint: Color
    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .bold))
            .foregroundColor(tint)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Capsule().fill(tint.opacity(0.16)))
    }
}

// MARK: Confirmation toast modifier

struct ToastModifier: ViewModifier {
    @Binding var message: String?
    func body(content: Content) -> some View {
        ZStack {
            content
            if let message = message {
                VStack {
                    Spacer()
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill").foregroundColor(Theme.ok)
                        Text(message).font(.system(size: 14, weight: .semibold)).foregroundColor(.white)
                    }
                    .padding(.horizontal, 18).padding(.vertical, 12)
                    .background(Capsule().fill(Color(UIColor(rgb: 0x18293F))))
                    .shadow(color: Color.black.opacity(0.4), radius: 10, y: 4)
                    .padding(.bottom, 40)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
    }
}

extension View {
    func toast(_ message: Binding<String?>) -> some View {
        modifier(ToastModifier(message: message))
    }

    // Convenience: show a toast string for ~1.6s.
    func flashToast(_ binding: Binding<String?>, _ text: String) {
        binding.wrappedValue = text
    }
}
