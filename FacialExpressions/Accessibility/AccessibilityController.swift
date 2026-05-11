//
//  AccessibilityController.swift
//  FacialExpressions
//
//  Hands-free device control for motor-impaired users.
//  Maps facial expressions to UIAccessibility actions.
//
//  Mapping:
//    Smile         -> select / activate (like tap)
//    Left wink     -> move focus left / previous element
//    Right wink    -> move focus right / next element
//    Tongue out    -> scroll down
//    Angry brow    -> scroll up
//

import Foundation
import ARKit
import UIKit

enum AccessibilityFaceAction {
    case activate
    case focusPrevious
    case focusNext
    case scrollDown
    case scrollUp
    case none
}

protocol AccessibilityControllerDelegate: AnyObject {
    func accessibilityController(didDetect action: AccessibilityFaceAction)
}

class AccessibilityController {

    weak var delegate: AccessibilityControllerDelegate?

    var isEnabled: Bool = true

    // Minimum time between any two actions to avoid accidental re-trigger.
    var cooldown: TimeInterval = 0.5
    private var lastActionTime: Date = .distantPast

    // Thresholds — can be customised per user.
    var smileThreshold:      CGFloat = 0.5
    var blinkThreshold:      CGFloat = 0.6
    var tongueOutThreshold:  CGFloat = 0.2
    var angryThreshold:      CGFloat = 0.6

    func analyze(faceAnchor: ARFaceAnchor) {
        guard isEnabled, Date().timeIntervalSince(lastActionTime) >= cooldown else { return }

        let eyeBlinkLeft  = faceAnchor.blendShapes[.eyeBlinkLeft]  as? CGFloat ?? 0
        let eyeBlinkRight = faceAnchor.blendShapes[.eyeBlinkRight] as? CGFloat ?? 0
        let mouthSmileLeft  = faceAnchor.blendShapes[.mouthSmileLeft]  as? CGFloat ?? 0
        let mouthSmileRight = faceAnchor.blendShapes[.mouthSmileRight] as? CGFloat ?? 0
        let tongueOut   = faceAnchor.blendShapes[.tongueOut]   as? CGFloat ?? 0
        let browDownLeft  = faceAnchor.blendShapes[.browDownLeft]  as? CGFloat ?? 0
        let browDownRight = faceAnchor.blendShapes[.browDownRight] as? CGFloat ?? 0

        let smile = (mouthSmileLeft + mouthSmileRight) / 2.0
        let angry = (browDownLeft + browDownRight) / 2.0
        let leftWink  = eyeBlinkLeft > blinkThreshold  && eyeBlinkRight < 0.3
        let rightWink = eyeBlinkRight > blinkThreshold && eyeBlinkLeft  < 0.3

        let action: AccessibilityFaceAction
        switch true {
        case leftWink:
            action = .focusPrevious
        case rightWink:
            action = .focusNext
        case smile > smileThreshold:
            action = .activate
        case tongueOut > tongueOutThreshold:
            action = .scrollDown
        case angry > angryThreshold:
            action = .scrollUp
        default:
            action = .none
        }

        guard action != .none else { return }

        lastActionTime = Date()
        DispatchQueue.main.async { [weak self] in
            self?.delegate?.accessibilityController(didDetect: action)
        }
    }
}
