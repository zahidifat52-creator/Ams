//
//  UserModel.swift
//  AMSApp
//
//  Created by Ifat Zahid on 26/09/25.
//

import Foundation

// MARK: - User Session Model
struct UserSession: Codable {
    let user: UserData
    let loginTime: Date
    
    var isTokenValid: Bool {
        let tokenExpiryTime = loginTime.addingTimeInterval(TimeInterval(user.expires_in))
        return Date() < tokenExpiryTime
    }
}

// MARK: - User Manager for Session Management
class UserManager {
    static let shared = UserManager()
    private init() {}
    
    private let userDefaults = UserDefaults.standard
    private let userSessionKey = "user_session"
    
    var currentUser: UserSession? {
        get {
            guard let data = userDefaults.data(forKey: userSessionKey),
                  let session = try? JSONDecoder().decode(UserSession.self, from: data),
                  session.isTokenValid else {
                return nil
            }
            return session
        }
        set {
            if let session = newValue {
                if let data = try? JSONEncoder().encode(session) {
                    userDefaults.set(data, forKey: userSessionKey)
                }
            } else {
                userDefaults.removeObject(forKey: userSessionKey)
            }
        }
    }
    
    var isLoggedIn: Bool {
        return currentUser != nil
    }
    
    // MARK: - User Data Access
    func getUserData() -> UserData? {
        return currentUser?.user
    }
    
    func getAuthToken() -> String? {
        return currentUser?.user.token
    }
    
    func getBearerToken() -> String? {
        guard let token = currentUser?.user.token else { return nil }
        return "\(currentUser?.user.token_type.capitalized ?? "Bearer") \(token)"
    }
    
    func getUserName() -> String? {
        return currentUser?.user.name
    }
    
    func getUserID() -> Int? {
        return currentUser?.user.user_id
    }
    
    func getUserPicture() -> String? {
        return currentUser?.user.picture
    }
    
    func getUserDOB() -> String? {
        return currentUser?.user.dob
    }
    
    func getUserSports() -> String? {
        return currentUser?.user.sports
    }
    
    // MARK: - Session Management
    func logout() {
        currentUser = nil
        print("User logged out - Session cleared")
    }
    
    func saveUserSession(userData: UserData) {
        let userSession = UserSession(user: userData, loginTime: Date())
        currentUser = userSession
        print("User session saved successfully")
    }
}
