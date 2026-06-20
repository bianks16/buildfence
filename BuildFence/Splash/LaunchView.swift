import SwiftUI

// MARK: - Splash: "Walk the line, set it straight."
// 3 simultaneous animated layers: bg gradient shift, the fence line drawing with
// posts driving in + concrete flash, and the logo/title spring entrance.
// Driven by a single coordinator Timer; all loop state reset in onDisappear.

struct LaunchView: View {
    var onFinished: () -> Void

    @State private var isVisible = true
    @State private var phase = 0

    // Layer 1 — background
    @State private var bgShift = false
    // Layer 2 — midground line + posts
    @State private var lineProgress: CGFloat = 0
    @State private var concreteFlash = false
    // Layer 3 — foreground logo
    @State private var logoIn = false
    @State private var exiting = false

    @State private var timer: Timer? = nil

    var body: some View {
        ZStack {
            // Layer 1: shifting dark-navy gradient
            LinearGradient(
                colors: [Color(UIColor(rgb: 0x14253A)), Color(UIColor(rgb: 0x091322))],
                startPoint: bgShift ? .topLeading : .bottomTrailing,
                endPoint: bgShift ? .bottomTrailing : .topLeading
            )
            .ignoresSafeArea()

            // Subtle drifting glow
            Circle()
                .fill(Theme.primary.opacity(0.16))
                .frame(width: 320, height: 320)
                .blur(radius: 60)
                .offset(x: bgShift ? -90 : 90, y: bgShift ? -140 : -90)

            VStack(spacing: 26) {
                Spacer()

                // Layer 2: the line being walked with posts driving in
                ZStack {
                    FenceLineView(postCount: 7, showConcrete: true, animatedFraction: lineProgress)
                        .frame(height: 130)
                        .padding(.horizontal, 28)
                    if concreteFlash {
                        // brief yellow flash along the base
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Theme.concrete.opacity(0.0))
                    }
                }
                .frame(height: 130)

                // Layer 3: logo + title
                VStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Theme.primaryGradient)
                            .frame(width: 92, height: 92)
                            .shadow(color: Theme.primary.opacity(0.5), radius: 18, y: 8)
                        Image(systemName: "ruler.fill")
                            .font(.system(size: 42, weight: .bold))
                            .foregroundColor(Color(UIColor(rgb: 0x0E1B2C)))
                            .rotationEffect(.degrees(-12))
                    }
                    .scaleEffect(exiting ? 1.6 : (logoIn ? 1.0 : 0.5))
                    .opacity(exiting ? 0 : (logoIn ? 1 : 0))

                    Text("Build Fence")
                        .font(.system(size: 30, weight: .heavy))
                        .foregroundColor(.white)
                        .opacity(logoIn ? 1 : 0)
                        .offset(y: logoIn ? 0 : 14)

                    Text("Walk the line, set it straight.")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Theme.textSecondary)
                        .opacity(logoIn ? 1 : 0)
                }
                .opacity(exiting ? 0 : 1)

                Spacer()
            }
        }
        .opacity(exiting ? 0 : 1)
        .onAppear { start() }
        .onDisappear { stop() }
    }

    // MARK: Coordinator

    private func start() {
        isVisible = true
        // Layer 1 loop
        withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
            bgShift = true
        }
        // Single coordinator timer advancing staged phases every 0.2s.
        timer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { _ in
            guard isVisible else { return }
            advance()
        }
    }

    private func advance() {
        phase += 1
        switch phase {
        case 3: // ~0.6s — line draws + posts drive in
            withAnimation(.easeInOut(duration: 0.9)) { lineProgress = 1.0 }
        case 6: // ~1.2s — concrete flash
            withAnimation(.easeIn(duration: 0.2)) { concreteFlash = true }
        case 7: // ~1.4s — logo spring entrance
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) { logoIn = true }
        case 11: // ~2.2s — begin designed exit
            withAnimation(.easeIn(duration: 0.35)) { exiting = true }
        case 13: // ~2.6s — hand off to main
            stop()
            onFinished()
        default:
            break
        }
    }

    private func stop() {
        isVisible = false
        timer?.invalidate()
        timer = nil
        // Reset loop state so nothing leaks into the main app.
        bgShift = false
        lineProgress = 0
        concreteFlash = false
        logoIn = false
    }
}
