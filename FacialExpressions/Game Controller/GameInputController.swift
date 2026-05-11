//
//  GameInputController.swift
//  FacialExpressions
//
//  Maps facial expressions to game input actions.
//  Wink left = shoot, wink right = aim, smile = jump, angry = special ability.
//

import Foundation
import ARKit

enum GameAction {
    case shoot
    case aim
    case jump
    case special
    case idle
}

protocol GameInputDelegate: AnyObject {
    func gameInput(didTrigger action: GameAction)
}

class GameInputController {

    weak var delegate: GameInputDelegate?

    private var lastAction: GameAction = .idle
    private var actionCooldown: TimeInterval = 0.3
    private var lastActionTime: Date = .distantPast

    func analyze(faceAnchor: ARFaceAnchor) {
        guard Date().timeIntervalSince(lastActionTime) >= actionCooldown else { return }

        let eyeBlinkLeft  = faceAnchor.blendShapes[.eyeBlinkLeft]  as? CGFloat ?? 0
        let eyeBlinkRight = faceAnchor.blendShapes[.eyeBlinkRight] as? CGFloat ?? 0
        let mouthSmileLeft  = faceAnchor.blendShapes[.mouthSmileLeft]  as? CGFloat ?? 0
        let mouthSmileRight = faceAnchor.blendShapes[.mouthSmileRight] as? CGFloat ?? 0
        let browDownLeft  = faceAnchor.blendShapes[.browDownLeft]  as? CGFloat ?? 0
        let browDownRight = faceAnchor.blendShapes[.browDownRight] as? CGFloat ?? 0

        let smile = (mouthSmileLeft + mouthSmileRight) / 2.0
        let angry = (browDownLeft + browDownRight) / 2.0

        let action: GameAction
        if eyeBlinkLeft > 0.6 && eyeBlinkRight < 0.3 {
            action = .shoot
        } else if eyeBlinkRight > 0.6 && eyeBlinkLeft < 0.3 {
            action = .aim
        } else if smile > 0.5 {
            action = .jump
        } else if angry > 0.6 {
            action = .special
        } else {
            action = .idle
        }

        if action != .idle && action != lastAction {
            lastAction = action
            lastActionTime = Date()
            DispatchQueue.main.async { [weak self] in
                self?.delegate?.gameInput(didTrigger: action)
            }
        } else if action == .idle {
            lastAction = .idle
        }
    }
}
