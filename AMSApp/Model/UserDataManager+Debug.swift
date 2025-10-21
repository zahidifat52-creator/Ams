//
//  UserDataManager+Debug.swift
//  AMSApp
//
//  Created by Ifat Zahid on 26/09/25.
//

import Foundation

// MARK: - Debug Extension for UserDataManager
extension UserDataManager {
    
    /// Quick check to verify if token is saved - Call this anywhere in your code
    func quickTokenCheck() {
        print("\n🔍 Quick Token Check:")
        print("   Logged In: \(isLoggedIn ? "YES ✅" : "NO ❌")")
        print("   Token Exists: \(authToken != nil ? "YES ✅" : "NO ❌")")
        print("   Token Valid: \(isTokenValid ? "YES ✅" : "NO ❌")")
        print("   User: \(userName ?? "None")")
        print("   User ID: \(userID?.description ?? "None")")
        
        if let token = authToken {
            print("   Token Preview: \(token.prefix(25))...")
        }
        print("")
    }
    
    /// Detailed token information
    func detailedTokenInfo() {
        print("\n📋 Detailed Token Information:")
        print("─────────────────────────────────────")
        
        guard let userData = userData else {
            print("❌ No user data available")
            return
        }
        
        print("👤 User Information:")
        print("   Name: \(userData.name)")
        print("   ID: \(userData.user_id)")
        print("   DOB: \(userData.dob)")
        print("   Picture: \(userData.picture ?? "Not set")")
        print("   Sports: \(userData.sports ?? "Not set")")
        
        print("\n🔐 Token Information:")
        print("   Token: \(userData.token)")
        print("   Type: \(userData.token_type)")
        print("   Expires In: \(userData.expires_in) seconds")
        
        if let expiryTime = tokenExpiryTime {
            let formatter = DateFormatter()
            formatter.dateStyle = .short
            formatter.timeStyle = .medium
            print("   Expiry Time: \(formatter.string(from: expiryTime))")
            
            let remainingTime = expiryTime.timeIntervalSinceNow
            if remainingTime > 0 {
                let minutes = Int(remainingTime / 60)
                let seconds = Int(remainingTime.truncatingRemainder(dividingBy: 60))
                print("   Time Remaining: \(minutes)m \(seconds)s")
            } else {
                print("   ⚠️ Token EXPIRED")
            }
        }
        
        print("─────────────────────────────────────\n")
    }
    
    /// Check if token exists in UserDefaults (raw check)
    func checkTokenInStorage() -> Bool {
        let hasData = UserDefaults.standard.data(forKey: "user_data") != nil
        print("💾 UserDefaults Check: Token \(hasData ? "EXISTS ✅" : "NOT FOUND ❌")")
        return hasData
    }
}

