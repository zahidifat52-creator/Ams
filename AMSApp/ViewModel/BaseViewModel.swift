//
//  BaseViewModel.swift
//  AMSApp
//
//  Created by Ifat Zahid on 26/09/25.
//

import Foundation
import UIKit

// MARK: - Base View Model
class BaseViewModel {
    
    // MARK: - Global Properties
    let apiService = APIService.shared
    let userManager = UserManager.shared
    let loadingManager = LoadingIndicatorManager.shared
    
    // MARK: - Loading State Management
    var isLoading: Bool = false {
        didSet {
            if isLoading {
                showLoading()
            } else {
                hideLoading()
            }
        }
    }
    
    // MARK: - Loading Indicator Methods
    
    /// Show loading indicator with optional message
    func showLoading(message: String? = nil) {
        DispatchQueue.main.async { [weak self] in
            self?.loadingManager.show(message: message)
        }
    }
    
    /// Hide loading indicator
    func hideLoading() {
        DispatchQueue.main.async { [weak self] in
            self?.loadingManager.hide()
        }
    }
    
    // MARK: - Global Error Handling
    func getErrorMessage(for error: APIError) -> String {
        switch error {
        case .invalidURL:
            return "Invalid server URL. Please check your connection."
        case .noData:
            return "No data received from server."
        case .decodingError:
            return "Error processing server response."
        case .serverError(let statusCode):
            return "Server error (Code: \(statusCode)). Please try again later."
        case .unknown(let error):
            return "Network error: \(error.localizedDescription)"
        }
    }
    
    // MARK: - Global Session Check
    func isUserLoggedIn() -> Bool {
        return userManager.isLoggedIn
    }
    
    // MARK: - Global Logout
    func logout() {
        userManager.logout()
    }
}
