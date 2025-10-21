//
//  FloatingButtonManager.swift
//  AMSApp
//
//  Created by Assistant on 16/10/25.
//

import UIKit

final class FloatingButtonManager {
    static let shared = FloatingButtonManager()

    private var floatingButton: UIButton?
    private weak var hostTabBarController: UITabBarController?
    private var legacyTapAction: (() -> Void)?

    private init() {}

    func attach(to tabBarController: UITabBarController,
                image: UIImage? = nil,
                backgroundColor: UIColor = UIColor.systemBlue,
                gradientColors: [UIColor] = [UIColor(red: 79/255, green: 156/255, blue: 255/255, alpha: 1),
                                             UIColor(red: 65/255, green: 228/255, blue: 235/255, alpha: 1)],
                size: CGFloat = 64,
                action: (() -> Void)? = nil) {
        removeButton()
        hostTabBarController = tabBarController

        let button = UIButton(type: .custom)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.backgroundColor = backgroundColor
        button.setImage(image ?? UIImage(systemName: "plus"), for: .normal)
        button.tintColor = .white
        button.layer.cornerRadius = size/2
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOpacity = 0.2
        button.layer.shadowOffset = CGSize(width: 0, height: 4)
        button.layer.shadowRadius = 8

        // Store action using closure wrapper
        let closure = UIAction { _ in action?() }
        if #available(iOS 14.0, *) {
            button.addAction(closure, for: .touchUpInside)
        } else {
            legacyTapAction = action
            button.addTarget(self, action: #selector(handleLegacyTap), for: .touchUpInside)
        }

        guard let containerView = tabBarController.view else { return }
        containerView.addSubview(button)

        // Layout: centered and overlapping the tab bar without relying on its height
        let overlapOffset: CGFloat = 12
        NSLayoutConstraint.activate([
            button.widthAnchor.constraint(equalToConstant: size),
            button.heightAnchor.constraint(equalTo: button.widthAnchor),
            button.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            button.bottomAnchor.constraint(equalTo: tabBarController.tabBar.topAnchor, constant: overlapOffset)
        ])
        containerView.bringSubviewToFront(button)

        // Apply gradient background to match design
        containerView.layoutIfNeeded()
        // Remove any existing gradient to avoid duplicates/crashes
        button.layer.sublayers?
            .filter { $0.name == "fabGradientLayer" }
            .forEach { $0.removeFromSuperlayer() }

        let gradientLayer = CAGradientLayer()
        gradientLayer.name = "fabGradientLayer"
        gradientLayer.colors = gradientColors.map { $0.cgColor }
        gradientLayer.startPoint = CGPoint(x: 0.0, y: 0.0)
        gradientLayer.endPoint = CGPoint(x: 1.0, y: 1.0)
        gradientLayer.cornerRadius = size/2

        // Ensure correct sizing after Auto Layout has applied frames
        gradientLayer.frame = button.bounds
        button.layer.insertSublayer(gradientLayer, at: 0)

        // Make room in tab bar by increasing top inset of the middle item if exists
        if let items = tabBarController.tabBar.items, !items.isEmpty {
            let middleIndex = items.count / 2
            if middleIndex < items.count {
                items[middleIndex].titlePositionAdjustment = UIOffset(horizontal: 0, vertical: 6)
                items[middleIndex].imageInsets = UIEdgeInsets(top: 6, left: 0, bottom: -6, right: 0)
            }
        }

        floatingButton = button
    }

    func removeButton() {
        floatingButton?.removeFromSuperview()
        floatingButton = nil
    }

    @objc private func handleLegacyTap() {
        legacyTapAction?()
    }
}


