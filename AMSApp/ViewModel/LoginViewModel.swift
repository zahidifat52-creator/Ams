//
//  LoginViewModel.swift
//  AMSApp
//
//  Created by Ifat Zahid on 26/09/25.
//

import Foundation

// MARK: - Login View Model
class LoginViewModel: BaseViewModel {
    
    // MARK: - Callbacks for View
    var onLoadingStateChanged: ((Bool) -> Void)?
    var onLoginSuccess: (() -> Void)?
    var onLoginError: ((String) -> Void)?
    
    // MARK: - Public Methods
    func login(username: String, password: String) {
        guard !username.isEmpty && !password.isEmpty else {
            onLoginError?("Please enter NSRS ID and Password")
            return
        }
        
        print("Attempting login with username: \(username)")
        onLoadingStateChanged?(true)
        showLoading(message: "Logging in...")
        
        let loginRequest = LoginRequest(username: username, password: password)
        
        apiService.request(
            endpoint: .login,
            method: .POST,
            body: loginRequest
        ) { [weak self] (result: Result<LoginResponse, APIError>) in
            DispatchQueue.main.async {
                self?.handleLoginResult(result)
            }
        }
    }
    
    func refreshToken(completion: @escaping (Bool) -> Void) {
        print("🔄 Refreshing token via LoginViewModel...")
        
        // Delegate to UserDataManager which handles Bearer token properly
        UserDataManager.shared.refreshTokenFromAPI { success in
            DispatchQueue.main.async {
                completion(success)
            }
        }
    }
    
    func checkExistingSession() -> Bool {
        return UserDataManager.shared.isLoggedIn
    }
    
    // MARK: - Private Methods
    private func handleLoginResult(_ result: Result<LoginResponse, APIError>) {
        hideLoading()
        onLoadingStateChanged?(false)
        
        switch result {
        case .success(let response):
            if response.isSuccess {
                if let userData = response.data {
                    // Save user session using singleton
                    UserDataManager.shared.saveUserSession(userData: userData)
                    onLoginSuccess?()
                } else {
                    onLoginError?("Login successful but no user data received")
                }
            } else {
                onLoginError?(response.errorMessage)
            }
            
        case .failure(let error):
            onLoginError?(getErrorMessage(for: error))
        }
    }
}
