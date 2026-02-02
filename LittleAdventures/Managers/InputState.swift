import SwiftUI
import CoreGraphics
import Combine

/// An observable class representing the input state of a joystick-driven movement.
/// It exposes a normalized direction vector calculated from the raw input values.
final class InputState: ObservableObject {
    /// The raw input vector from the joystick.
    @Published var rawDirection: CGVector = .zero {
        didSet { updateNormalizedDirection() }
    }
    
    /// The normalized direction vector derived from the raw input.
    @Published private(set) var normalizedDirection: CGVector = .zero
    
    /// Initializes a new InputState with default zero input.
    init() {
        self.rawDirection = .zero
        self.normalizedDirection = .zero
    }
    
    /// Resets the input state to zero vectors.
    func reset() {
        rawDirection = .zero
        normalizedDirection = .zero
    }
    
    /// Updates the normalizedDirection based on the current rawDirection.
    private func updateNormalizedDirection() {
        let length = sqrt(rawDirection.dx * rawDirection.dx + rawDirection.dy * rawDirection.dy)
        if length > 0 {
            normalizedDirection = CGVector(dx: rawDirection.dx / length, dy: rawDirection.dy / length)
        } else {
            normalizedDirection = .zero
        }
    }
}
