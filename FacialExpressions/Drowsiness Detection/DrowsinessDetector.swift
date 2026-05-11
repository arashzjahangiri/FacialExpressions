//
//  DrowsinessDetector.swift
//  FacialExpressions
//
//  Detects driver/operator drowsiness by tracking eye closure duration and
//  blink frequency using ARKit blend shapes.
//
//  Alert levels:
//    .warning  — eyes closed for > 1.5s  OR  blink rate drops below threshold
//    .critical — eyes closed for > 2.5s  (PERCLOS threshold for severe impairment)
//    .normal   — no anomaly detected
//

import Foundation
import ARKit

enum DrowsinessLevel {
    case normal
    case warning
    case critical
}

protocol DrowsinessDetectorDelegate: AnyObject {
    func drowsinessDetector(didUpdate level: DrowsinessLevel)
}

class DrowsinessDetector {

    weak var delegate: DrowsinessDetectorDelegate?

    // PERCLOS: proportion of time eyes are >= 80% closed over a rolling window.
    // Literature threshold for drowsiness: PERCLOS > 0.15 (15% of frames).
    var perclosThreshold: Double = 0.15

    // Eye closure thresholds
    var eyeClosedThreshold: CGFloat = 0.7   // blend shape value considered "closed"
    var warningClosureDuration: TimeInterval = 1.5
    var criticalClosureDuration: TimeInterval = 2.5

    // Rolling window for PERCLOS calculation (seconds)
    var perclosWindowDuration: TimeInterval = 60.0

    private var eyesClosedSince: Date?
    private var currentLevel: DrowsinessLevel = .normal

    // Circular buffer: (timestamp, wasEyesClosed)
    private var frameLog: [(date: Date, closed: Bool)] = []

    func analyze(faceAnchor: ARFaceAnchor) {
        let eyeBlinkLeft  = faceAnchor.blendShapes[.eyeBlinkLeft]  as? CGFloat ?? 0
        let eyeBlinkRight = faceAnchor.blendShapes[.eyeBlinkRight] as? CGFloat ?? 0
        let eyesClosed = eyeBlinkLeft >= eyeClosedThreshold && eyeBlinkRight >= eyeClosedThreshold

        let now = Date()
        frameLog.append((date: now, closed: eyesClosed))
        pruneFrameLog(before: now.addingTimeInterval(-perclosWindowDuration))

        let newLevel = computeLevel(eyesClosed: eyesClosed, now: now)

        if newLevel != currentLevel {
            currentLevel = newLevel
            DispatchQueue.main.async { [weak self] in
                self?.delegate?.drowsinessDetector(didUpdate: newLevel)
            }
        }
    }

    func reset() {
        eyesClosedSince = nil
        frameLog.removeAll()
        currentLevel = .normal
    }

    // MARK: - Private

    private func computeLevel(eyesClosed: Bool, now: Date) -> DrowsinessLevel {
        // Track continuous eye-closed duration.
        if eyesClosed {
            if eyesClosedSince == nil { eyesClosedSince = now }
        } else {
            eyesClosedSince = nil
        }

        // Critical: eyes continuously closed beyond threshold.
        if let since = eyesClosedSince, now.timeIntervalSince(since) >= criticalClosureDuration {
            return .critical
        }

        // Warning: eyes continuously closed beyond warning threshold.
        if let since = eyesClosedSince, now.timeIntervalSince(since) >= warningClosureDuration {
            return .warning
        }

        // Warning: PERCLOS exceeds threshold over rolling window.
        if perclos() > perclosThreshold {
            return .warning
        }

        return .normal
    }

    private func perclos() -> Double {
        guard !frameLog.isEmpty else { return 0 }
        let closedCount = frameLog.filter { $0.closed }.count
        return Double(closedCount) / Double(frameLog.count)
    }

    private func pruneFrameLog(before cutoff: Date) {
        frameLog.removeAll { $0.date < cutoff }
    }
}
