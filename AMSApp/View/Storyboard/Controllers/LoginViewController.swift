//
//  LoginViewController.swift
//  AMSApp
//
//  Created by Ifat Zahid  on 25/09/25.
//

import UIKit

class LoginViewController: UIViewController {
    
    //MARK: IBOutlets
    @IBOutlet weak var nsrsIdTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var loginButton: UIButton!
    
    //MARK: Properties
    private var viewModel = LoginViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupViewModel()
    }
    
    private func setupUI() {
        // Initial UI setup
        loginButton.isEnabled = true
        
        // Add tap gesture to dismiss keyboard
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tapGesture)
        
        // Set text field delegates
        nsrsIdTextField.delegate = self
        passwordTextField.delegate = self
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    private func setupViewModel() {
        // Setup ViewModel callbacks
        viewModel.onLoadingStateChanged = { [weak self] isLoading in
            self?.setLoadingState(isLoading)
        }
        
        viewModel.onLoginSuccess = { [weak self] in
            self?.verifyTokenSaved()
            self?.navigateToMainApp()
        }
        
        viewModel.onLoginError = { [weak self] errorMessage in
            self?.showAlert(message: errorMessage)
        }
        
        // Check if user is already logged in
        if viewModel.checkExistingSession() {
            navigateToMainApp()
        }
    }
    
    //MARK: IBActions
    
    @IBAction func loginButtonTapped(_ sender: UIButton) {
        // Dismiss keyboard first
        dismissKeyboard()
        
        let username = nsrsIdTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let password = passwordTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        
        // Call ViewModel login method
        viewModel.login(username: username, password: password)
    }
    
    
    
    @IBAction func forgotPasswordTapped(_ sender: UIButton) {
        if let otpVC = storyboard?.instantiateViewController(identifier: "OtpViewController") {
                    navigationController?.pushViewController(otpVC, animated: true)
                }
    }
    
    
    //MARK: Helper Methods
    
    private func setLoadingState(_ isLoading: Bool) {
        loginButton.isEnabled = !isLoading
        loginButton.setTitle(isLoading ? "Logging in..." : "LOG IN", for: .normal)
        nsrsIdTextField.isEnabled = !isLoading
        passwordTextField.isEnabled = !isLoading
    }
    
    private func navigateToMainApp() {
        if let tabBarVC = storyboard?.instantiateViewController(identifier: "TabBarController") as? UITabBarController {
            tabBarVC.modalPresentationStyle = .fullScreen
            // Attach floating action button after the tab bar controller is presented
            present(tabBarVC, animated: true) { [weak tabBarVC] in
                guard let tabBarVC = tabBarVC else { return }
                FloatingButtonManager.shared.attach(to: tabBarVC, image: UIImage(systemName: "plus"), backgroundColor: .clear, size: 64) {
                    // Open My Sessions screen
                    let storyboard = UIStoryboard(name: "Main", bundle: nil)
                    if let mySessionsVC = storyboard.instantiateViewController(withIdentifier: "MySessionsViewController") as? MySessionsViewController {
                        if let nav = tabBarVC.selectedViewController as? UINavigationController {
                            nav.pushViewController(mySessionsVC, animated: true)
                        } else if let nav = tabBarVC.viewControllers?.compactMap({ $0 as? UINavigationController }).first {
                            nav.pushViewController(mySessionsVC, animated: true)
                            tabBarVC.selectedViewController = nav
                        } else {
                            tabBarVC.present(mySessionsVC, animated: true)
                        }
                    } else {
                        let alert = UIAlertController(title: "Error", message: "Unable to open My Sessions screen.", preferredStyle: .alert)
                        alert.addAction(UIAlertAction(title: "OK", style: .default))
                        tabBarVC.present(alert, animated: true)
                    }
                }
            }
        }
    }
    
    private func showAlert(message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    // MARK: - Token Verification
    private func verifyTokenSaved() {
        print("\n========== TOKEN VERIFICATION ==========")
        
        // Check if user is logged in
        if UserDataManager.shared.isLoggedIn {
            print("User is logged in")
        } else {
            print("User is NOT logged in")
            return
        }
        
        // Check if token exists
        if let token = UserDataManager.shared.authToken {
            print("Token saved successfully")
            print("Token: \(token.prefix(30))...")
            print("Token length: \(token.count) characters")
        } else {
            print("Token is NOT saved")
        }
        
        // Check bearer token format
        if let bearerToken = UserDataManager.shared.bearerToken {
            print("Bearer Token: \(bearerToken.prefix(40))...")
        } else {
            print("Bearer Token is NOT available")
        }
        
        // Check user data
        if let userName = UserDataManager.shared.userName {
            print("User Name: \(userName)")
        }
        
        if let userID = UserDataManager.shared.userID {
            print("User ID: \(userID)")
        }
        
        // Check token validity
        if UserDataManager.shared.isTokenValid {
            print("Token is VALID")
        } else {
            print("Token is EXPIRED")
        }
        
        // Check token expiry time
        if let expiryTime = UserDataManager.shared.tokenExpiryTime {
            let timeInterval = expiryTime.timeIntervalSinceNow
            let minutes = Int(timeInterval / 60)
            print("Token expires in: \(minutes) minutes")
        }
        
        print("========================================\n")
    }
}

// MARK: - UITextFieldDelegate
extension LoginViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == nsrsIdTextField {
            // Move to password field when ID field return is pressed
            passwordTextField.becomeFirstResponder()
        } else if textField == passwordTextField {
            // Dismiss keyboard and attempt login when password field return is pressed
            textField.resignFirstResponder()
            let username = nsrsIdTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            let password = passwordTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            
            if !username.isEmpty && !password.isEmpty {
                viewModel.login(username: username, password: password)
            }
        }
        return true
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        // Dismiss keyboard when user finishes editing
        textField.resignFirstResponder()
    }
}
