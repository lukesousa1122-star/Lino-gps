import Foundation
import CoreLocation
import Combine

/// In-app route playback only. iOS public APIs do not let an App Store app
/// replace Core Location results delivered to other apps.
@MainActor final class SimulationService: ObservableObject {
    enum State: String { case stopped = "Stopped", running = "Running", paused = "Paused" }
    @Published private(set) var state: State = .stopped
    @Published var selected = CoordinatePoint(latitude: 52.5200, longitude: 13.4050)
    @Published var mode = "Direct"
    @Published var speed = 1.4
    @Published private(set) var playbackCoordinate: CoordinatePoint?
    private var timer: Timer?
    private var route: [CoordinatePoint] = []
    private var segment = 0
    private var progress = 0.0

    func select(_ point: CoordinatePoint) { selected = point; if state == .running { playbackCoordinate = point } }
    func start(route points: [CoordinatePoint]? = nil, from origin: CoordinatePoint? = nil) {
        stop()
        if let points {
            route = points
        } else if mode == "Walk Around" {
            route = Self.circle(around: selected, radiusMeters: 150, count: 32)
        } else if let origin, origin != selected {
            // Direct and Fly use a straight-line in-app preview. Drive requires a
            // calculated MapKit road route and is authored from the Route Editor.
            route = [origin, selected]
        } else {
            route = [selected]
        }
        guard !route.isEmpty else { return }
        segment = 0; progress = 0; playbackCoordinate = route[0]; state = .running
        guard route.count > 1 else { return }
        timer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.advance() }
        }
    }

    func nudge(eastMeters: Double, northMeters: Double) {
        let latitudeRadians = selected.latitude * .pi / 180
        let dLat = northMeters / 111_320
        let dLon = eastMeters / max(1, 111_320 * cos(latitudeRadians))
        select(CoordinatePoint(latitude: selected.latitude + dLat, longitude: selected.longitude + dLon).clamped)
    }

    private static func circle(around center: CoordinatePoint, radiusMeters: Double, count: Int) -> [CoordinatePoint] {
        let latScale = 111_320.0
        let lonScale = max(1, latScale * cos(center.latitude * .pi / 180))
        return (0...count).map { index in
            let angle = Double(index) / Double(count) * 2 * .pi
            return CoordinatePoint(
                latitude: center.latitude + cos(angle) * radiusMeters / latScale,
                longitude: center.longitude + sin(angle) * radiusMeters / lonScale
            ).clamped
        }
    }
    func pause() { guard state == .running else { return }; timer?.invalidate(); timer = nil; state = .paused }
    func resume() { guard state == .paused else { return }; state = .running; startTimer() }
    func stop() { timer?.invalidate(); timer = nil; state = .stopped; playbackCoordinate = nil; route = [] }
    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.advance() }
        }
    }
    private func advance() {
        guard state == .running, segment < route.count - 1 else { stop(); return }
        // Deterministic interpolation for a UI preview, not a Core Location override.
        progress += max(0.002, min(0.05, speed / 1500))
        let a = route[segment], b = route[segment + 1]
        playbackCoordinate = CoordinatePoint(
            latitude: a.latitude + (b.latitude - a.latitude) * progress,
            longitude: a.longitude + (b.longitude - a.longitude) * progress
        )
        if progress >= 1 { segment += 1; progress = 0 }
    }
    deinit { timer?.invalidate() }
}
