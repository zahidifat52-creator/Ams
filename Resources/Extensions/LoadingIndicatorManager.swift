//
//  LoadingIndicatorManager.swift
//  AMSApp
//
//  Created by Assistant on 08/10/25.
//

import UIKit

// MARK: - Loading Indicator Manager
class LoadingIndicatorManager {
    
    // MARK: - Singleton
    static let shared = LoadingIndicatorManager()
    
    private init() {}
    
    // MARK: - Properties
    private var loadingView: UIView?
    private var activityIndicator: UIActivityIndicatorView?
    private var loadingLabel: UILabel?
    private var containerView: UIView?
    private var isShowing = false
    
    // MARK: - Configuration
    var indicatorColor: UIColor = AppTheme.loadingIndicatorColor
    var overlayColor: UIColor = AppTheme.loadingOverlayColor
    var loadingText: String = "Loading..."
    var indicatorStyle: UIActivityIndicatorView.Style = .large
    
    // MARK: - Show Loading Indicator
    
    /// Show loading indicator on the key window
    func show(message: String? = nil) {
        DispatchQueue.main.async { [weak self] in
            self?.showOnMainThread(message: message)
        }
    }
    
    /// Show loading indicator on a specific view
    func show(on view: UIView, message: String? = nil) {
        DispatchQueue.main.async { [weak self] in
            self?.showOnMainThread(on: view, message: message)
        }
    }
    
    private func showOnMainThread(on targetView: UIView? = nil, message: String? = nil) {
        // If already showing, don't create another one
        if isShowing { return }
        
        guard let window = targetView ?? UIApplication.shared.windows.first(where: { $0.isKeyWindow }) else {
            return
        }
        
        isShowing = true
        
        // Create overlay view
        loadingView = UIView(frame: window.bounds)
        loadingView?.backgroundColor = overlayColor
        loadingView?.tag = 999999 // Unique tag for identification
        
        // Create container for indicator and text
        containerView = UIView()
        containerView?.backgroundColor = .white
        containerView?.layer.cornerRadius = 12
        containerView?.layer.shadowColor = UIColor.black.cgColor
        containerView?.layer.shadowOpacity = 0.2
        containerView?.layer.shadowOffset = CGSize(width: 0, height: 2)
        containerView?.layer.shadowRadius = 8
        containerView?.translatesAutoresizingMaskIntoConstraints = false
        
        // Create activity indicator
        activityIndicator = UIActivityIndicatorView(style: indicatorStyle)
        activityIndicator?.color = indicatorColor
        activityIndicator?.translatesAutoresizingMaskIntoConstraints = false
        activityIndicator?.startAnimating()
        
        // Create loading label
        loadingLabel = UILabel()
        loadingLabel?.text = message ?? loadingText
        loadingLabel?.textColor = AppTheme.textPrimaryColor
        loadingLabel?.font = AppTheme.font(size: 14, weight: .medium)
        loadingLabel?.textAlignment = .center
        loadingLabel?.numberOfLines = 0
        loadingLabel?.translatesAutoresizingMaskIntoConstraints = false
        
        // Add subviews
        guard let loadingView = loadingView,
              let containerView = containerView,
              let activityIndicator = activityIndicator,
              let loadingLabel = loadingLabel else { return }
        
        containerView.addSubview(activityIndicator)
        containerView.addSubview(loadingLabel)
        loadingView.addSubview(containerView)
        window.addSubview(loadingView)
        
        // Setup constraints
        NSLayoutConstraint.activate([
            // Container constraints
            containerView.centerXAnchor.constraint(equalTo: loadingView.centerXAnchor),
            containerView.centerYAnchor.constraint(equalTo: loadingView.centerYAnchor),
            containerView.widthAnchor.constraint(greaterThanOrEqualToConstant: 120),
            containerView.heightAnchor.constraint(greaterThanOrEqualToConstant: 100),
            
            // Activity indicator constraints
            activityIndicator.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 20),
            activityIndicator.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            
            // Loading label constraints
            loadingLabel.topAnchor.constraint(equalTo: activityIndicator.bottomAnchor, constant: 16),
            loadingLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            loadingLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            loadingLabel.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -20)
        ])
        
        // Animate appearance
        loadingView.alpha = 0
        UIView.animate(withDuration: 0.2) {
            loadingView.alpha = 1
        }
    }
    
    // MARK: - Hide Loading Indicator
    
    /// Hide the loading indicator
    func hide() {
        DispatchQueue.main.async { [weak self] in
            self?.hideOnMainThread()
        }
    }
    
    private func hideOnMainThread() {
        guard let loadingView = loadingView, isShowing else { return }
        
        UIView.animate(withDuration: 0.2, animations: {
            loadingView.alpha = 0
        }) { [weak self] _ in
            self?.activityIndicator?.stopAnimating()
            self?.activityIndicator?.removeFromSuperview()
            self?.loadingLabel?.removeFromSuperview()
            self?.containerView?.removeFromSuperview()
            loadingView.removeFromSuperview()
            
            self?.activityIndicator = nil
            self?.loadingLabel = nil
            self?.containerView = nil
            self?.loadingView = nil
            self?.isShowing = false
        }
    }
    
    // MARK: - Simple Spinner (No Background Overlay)
    
    /// Show a simple spinner without overlay (useful for inline loading)
    func showSimpleSpinner(on view: UIView, tag: Int = 888888) -> UIActivityIndicatorView {
        let spinner = UIActivityIndicatorView(style: indicatorStyle)
        spinner.color = indicatorColor
        spinner.tag = tag
        spinner.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(spinner)
        
        NSLayoutConstraint.activate([
            spinner.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            spinner.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
        
        spinner.startAnimating()
        return spinner
    }
    
    /// Hide simple spinner
    func hideSimpleSpinner(from view: UIView, tag: Int = 888888) {
        if let spinner = view.viewWithTag(tag) as? UIActivityIndicatorView {
            spinner.stopAnimating()
            spinner.removeFromSuperview()
        }
    }
}

// MARK: - UIViewController Extension for Easy Loading Management
extension UIViewController {
    
    /// Show loading indicator on this view controller
    func showLoading(message: String? = nil) {
        LoadingIndicatorManager.shared.show(on: self.view, message: message)
    }
    
    /// Hide loading indicator from this view controller
    func hideLoading() {
        LoadingIndicatorManager.shared.hide()
    }
    
    /// Show global loading (covers entire screen)
    func showGlobalLoading(message: String? = nil) {
        LoadingIndicatorManager.shared.show(message: message)
    }
}

// MARK: - UIView Extension for Inline Spinners
extension UIView {
    
    /// Show spinner on this view
    func showSpinner(tag: Int = 888888) -> UIActivityIndicatorView {
        return LoadingIndicatorManager.shared.showSimpleSpinner(on: self, tag: tag)
    }
    
    /// Hide spinner from this view
    func hideSpinner(tag: Int = 888888) {
        LoadingIndicatorManager.shared.hideSimpleSpinner(from: self, tag: tag)
    }
}



