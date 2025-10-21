//
//  LogoutHelper.swift
//  AMSApp
//
//  Created by Ifat Zahid on 26/09/25.
//

import UIKit

class LogoutHelper {
    static func logout(from viewController: UIViewController) {
        let alert = UIAlertController(
            title: "Logout",
            message: "Are you sure you want to logout?",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Logout", style: .destructive) { _ in
            performLogout(from: viewController)
        })
        
        viewController.present(alert, animated: true)
    }
    
    private static func performLogout(from viewController: UIViewController) {
        // Clear user session
        UserManager.shared.logout()
        
        // Navigate back to login screen
        if let loginVC = viewController.storyboard?.instantiateViewController(identifier: "LoginViewController") {
            loginVC.modalPresentationStyle = .fullScreen
            viewController.present(loginVC, animated: true)
        }
    }
}





