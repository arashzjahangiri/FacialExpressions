//
//  AccessibilityOverlayView.swift
//  FacialExpressions
//
//  HUD showing the current face-to-action mapping and last triggered action.
//

import UIKit

class AccessibilityOverlayView: UIView {

    private let statusLabel: UILabel = {
        let label = UILabel()
        label.font = .boldSystemFont(ofSize: 22)
        label.textColor = .white
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let legendLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 13)
        label.textColor = UIColor.white.withAlphaComponent(0.7)
        label.textAlignment = .left
        label.numberOfLines = 0
        label.text = """
        😁 Smile        → Activate / Select
        😉 Left wink    → Previous element
        😉 Right wink   → Next element
        😛 Tongue out   → Scroll down
        😠 Angry brow   → Scroll up
        """
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.75)
        view.layer.cornerRadius = 12
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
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
        addSubview(containerView)
        containerView.addSubview(statusLabel)
        containerView.addSubview(legendLabel)

        NSLayoutConstraint.activate([
            containerView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            containerView.topAnchor.constraint(equalTo: topAnchor),
            containerView.bottomAnchor.constraint(equalTo: bottomAnchor),

            statusLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            statusLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
            statusLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -12),

            legendLabel.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 8),
            legendLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
            legendLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -12),
            legendLabel.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -12)
        ])
    }

    func show(action: AccessibilityFaceAction) {
        let text: String
        switch action {
        case .activate:       text = "ACTIVATE"
        case .focusPrevious:  text = "PREVIOUS"
        case .focusNext:      text = "NEXT"
        case .scrollDown:     text = "SCROLL DOWN"
        case .scrollUp:       text = "SCROLL UP"
        case .none:           text = ""
        }
        statusLabel.text = text
        UIView.animate(withDuration: 0.1) { self.containerView.alpha = 1.0 }
        UIView.animate(withDuration: 0.4, delay: 0.6) { self.containerView.alpha = 0.85 }
    }
}
