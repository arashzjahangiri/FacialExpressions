//
//  DrowsinessAlertView.swift
//  FacialExpressions
//
//  Full-screen banner alert for drowsiness warnings.
//  Normal -> hidden, Warning -> yellow banner, Critical -> red banner + haptic.
//

import UIKit

class DrowsinessAlertView: UIView {

    private let messageLabel: UILabel = {
        let label = UILabel()
        label.font = .boldSystemFont(ofSize: 20)
        label.textColor = .black
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let iconLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 40)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }

    private func setupView() {
        layer.cornerRadius = 12
        clipsToBounds = true
        isHidden = true
        translatesAutoresizingMaskIntoConstraints = false

        addSubview(iconLabel)
        addSubview(messageLabel)

        NSLayoutConstraint.activate([
            iconLabel.topAnchor.constraint(equalTo: topAnchor, constant: 12),
            iconLabel.centerXAnchor.constraint(equalTo: centerXAnchor),

            messageLabel.topAnchor.constraint(equalTo: iconLabel.bottomAnchor, constant: 4),
            messageLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            messageLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
            messageLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -12)
        ])
    }

    func update(for level: DrowsinessLevel) {
        switch level {
        case .normal:
            hide()
        case .warning:
            show(
                icon: "⚠️",
                message: "Drowsiness detected\nPlease take a break",
                color: UIColor.systemYellow
            )
        case .critical:
            show(
                icon: "🚨",
                message: "CRITICAL: Eyes closed\nStop safely now!",
                color: UIColor.systemRed
            )
            triggerHaptic()
        }
    }

    private func show(icon: String, message: String, color: UIColor) {
        iconLabel.text = icon
        messageLabel.text = message
        backgroundColor = color
        isHidden = false
        alpha = 0
        UIView.animate(withDuration: 0.3) { self.alpha = 1 }
    }

    private func hide() {
        UIView.animate(withDuration: 0.3, animations: { self.alpha = 0 }) { _ in
            self.isHidden = true
        }
    }

    private func triggerHaptic() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.error)
    }
}
