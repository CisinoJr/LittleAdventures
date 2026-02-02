import SwiftUI
import CoreGraphics

/// A joystick control view that outputs a normalized 2D direction vector via a binding.
/// The joystick consists of a circular base and a draggable knob constrained to a unit circle.
/// The output vector has components in [-1, 1], with positive y pointing upwards.
public struct JoystickView: View {
    /// Binding to the joystick's direction vector in the range [-1, 1].
    @Binding var direction: CGVector
    
    /// Size of the joystick view (width and height).
    private let size: CGFloat = 150
    
    /// Size of the knob circle.
    private let knobSize: CGFloat = 50
    
    /// Current drag offset of the knob relative to center in points.
    @State private var dragOffset: CGSize = .zero
    
    public init(direction: Binding<CGVector>) {
        self._direction = direction
    }
    
    public var body: some View {
        GeometryReader { geo in
            let radius = (min(geo.size.width, geo.size.height) - knobSize) / 2
            let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
            
            ZStack {
                // Circular base
                Circle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: radius * 2 + knobSize, height: radius * 2 + knobSize)
                
                // Draggable knob
                Circle()
                    .fill(Color.red)
                    .frame(width: knobSize, height: knobSize)
                    .offset(dragOffset)
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                // Calculate vector from center to drag location
                                let translation = value.translation
                                let dx = translation.width
                                let dy = translation.height
                                
                                // Clamp the knob's position to within the radius
                                let distance = sqrt(dx*dx + dy*dy)
                                let clampedDistance = min(distance, radius)
                                
                                let angle = atan2(dy, dx)
                                
                                // Calculate new offset clamped to radius
                                let clampedX = clampedDistance * cos(angle)
                                let clampedY = clampedDistance * sin(angle)
                                
                                dragOffset = CGSize(width: clampedX, height: clampedY)
                                
                                // Normalize the vector to [-1,1], y positive upwards (flip y)
                                let normalizedDx = clampedX / radius
                                let normalizedDy = -clampedY / radius
                                
                                direction = CGVector(dx: normalizedDx, dy: normalizedDy)
                            }
                            .onEnded { _ in
                                // Reset knob to center on release
                                withAnimation(.easeOut(duration: 0.2)) {
                                    dragOffset = .zero
                                    direction = .zero
                                }
                            }
                    )
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .frame(width: size, height: size)
    }
}
