import Foundation
import CoreMotion
import Combine

// MARK: - Lightweight gyroscope/attitude provider for parallax effects

final class MotionManager: ObservableObject {
    private let manager = CMMotionManager()
    @Published var roll: Double = 0      // radians, left/right tilt
    @Published var pitch: Double = 0     // radians, forward/back tilt

    func start() {
        guard manager.isDeviceMotionAvailable else { return }
        manager.deviceMotionUpdateInterval = 1.0 / 30.0
        manager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
            guard let self = self, let m = motion else { return }
            // Damp the values a touch so the parallax feels smooth.
            self.roll = m.attitude.roll
            self.pitch = m.attitude.pitch
        }
    }

    func stop() {
        manager.stopDeviceMotionUpdates()
        roll = 0
        pitch = 0
    }
}
