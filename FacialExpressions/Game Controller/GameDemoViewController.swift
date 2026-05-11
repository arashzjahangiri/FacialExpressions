//
//  GameDemoViewController.swift
//  FacialExpressions
//
//  Demo screen showing real-time face-to-game-input mapping.
//

import UIKit
import ARKit

class GameDemoViewController: UIViewController {

    private let sceneView = ARSCNView()
    private let gameController = GameInputController()

    private let actionLabel: UILabel = {
        let label = UILabel()
        label.font = .boldSystemFont(ofSize: 48)
        label.textAlignment = .center
        label.textColor = .white
        label.text = "Make a face!"
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let mappingLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16)
        label.textAlignment = .center
        label.textColor = .lightGray
        label.numberOfLines = 0
        label.text = "😉 Left wink = SHOOT\n😉 Right wink = AIM\n😁 Smile = JUMP\n😠 Angry = SPECIAL"
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        gameController.delegate = self
        setupAR()
        setupUI()
    }

    private func setupAR() {
        sceneView.frame = .zero
        sceneView.alpha = 0
        view.addSubview(sceneView)
        let config = ARFaceTrackingConfiguration()
        sceneView.session.run(config)
        sceneView.delegate = self
    }

    private func setupUI() {
        view.addSubview(actionLabel)
        view.addSubview(mappingLabel)

        NSLayoutConstraint.activate([
            actionLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            actionLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),

            mappingLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            mappingLabel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24)
        ])
    }

    private func flash(color: UIColor) {
        UIView.animate(withDuration: 0.1, animations: {
            self.view.backgroundColor = color
        }) { _ in
            UIView.animate(withDuration: 0.2) {
                self.view.backgroundColor = .black
            }
        }
    }
}

extension GameDemoViewController: ARSCNViewDelegate {
    func renderer(_ renderer: SCNSceneRenderer, didUpdate node: SCNNode, for anchor: ARAnchor) {
        guard let faceAnchor = anchor as? ARFaceAnchor else { return }
        gameController.analyze(faceAnchor: faceAnchor)
    }
}

extension GameDemoViewController: GameInputDelegate {
    func gameInput(didTrigger action: GameAction) {
        switch action {
        case .shoot:
            actionLabel.text = "SHOOT 🔫"
            flash(color: UIColor.red.withAlphaComponent(0.4))
        case .aim:
            actionLabel.text = "AIM 🎯"
            flash(color: UIColor.yellow.withAlphaComponent(0.3))
        case .jump:
            actionLabel.text = "JUMP 🦘"
            flash(color: UIColor.green.withAlphaComponent(0.3))
        case .special:
            actionLabel.text = "SPECIAL ⚡️"
            flash(color: UIColor.purple.withAlphaComponent(0.4))
        case .idle:
            break
        }
    }
}
