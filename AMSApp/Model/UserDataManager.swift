//
//  UserDataManager.swift
//  AMSApp
//
//  Created by Ifat Zahid on 26/09/25.
//

import Foundation

// MARK: - User Data Manager Singleton
class UserDataManager {
    
    // MARK: - Singleton Instance
    static let shared = UserDataManager()
    
    // MARK: - Private Initializer
    private init() {}
    
    // MARK: - User Data Properties
    private var _userData: UserData?
    private var _loginTime: Date?
    private var refreshTimer: Timer?
    
    // MARK: - UserDefaults Keys
    private let userDataKey = "user_data"
    private let loginTimeKey = "login_time"
    private let tokenKey = "auth_token"
    private let tokenTypeKey = "token_type"
    private let tokenExpiryKey = "token_expiry"
    
    // MARK: - Computed Properties
    var userData: UserData? {
        get {
            if _userData == nil {
                loadUserDataFromStorage()
            }
            return _userData
        }
        set {
            _userData = newValue
            saveUserDataToStorage()
        }
    }
    
    var isLoggedIn: Bool {
        return userData != nil && isTokenValid
    }
    
    var isTokenValid: Bool {
        guard let loginTime = _loginTime,
              let userData = _userData else { return false }
        
        let tokenExpiryTime = loginTime.addingTimeInterval(TimeInterval(userData.expires_in))
        return Date() < tokenExpiryTime
    }
    
    // MARK: - Token Management
    var authToken: String? {
        return userData?.token
    }
    
    var bearerToken: String? {
        guard let token = authToken,
              let tokenType = userData?.token_type else { return nil }
        return "\(tokenType.capitalized) \(token)"
    }
    
    var tokenExpiryTime: Date? {
        guard let loginTime = _loginTime,
              let userData = _userData else { return nil }
        return loginTime.addingTimeInterval(TimeInterval(userData.expires_in))
    }
    
    // MARK: - User Information Access
    var userName: String? {
        return userData?.name
    }
    
    var userID: Int? {
        return userData?.user_id
    }
    
    var userPicture: String? {
        return userData?.picture
    }
    
    var userDOB: String? {
        return userData?.dob
    }
    
    var userSports: String? {
        return userData?.sports
    }
    
    var tokenType: String? {
        return userData?.token_type
    }
    
    var tokenExpiresIn: Int? {
        return userData?.expires_in
    }
    
    // MARK: - Session Management
    func saveUserSession(userData: UserData) {
        self.userData = userData
        self._loginTime = Date()
        saveLoginTimeToStorage()
        scheduleProactiveRefresh()
        
        print("User session saved successfully")
        print("User: \(userData.name)")
        print("User ID: \(userData.user_id)")
        print("Token: \(userData.token.prefix(20))...")
        print("oken expires in: \(userData.expires_in) seconds")
    }
    
    func logout() {
        invalidateProactiveRefresh()
        clearAllData()
        print("User logged out - All data cleared")
    }
    
    func refreshToken(newToken: String, expiresIn: Int) {
        updateToken(token: newToken, tokenType: nil, expiresIn: expiresIn)
    }
    
    func updateToken(token: String, tokenType: String?, expiresIn: Int) {
        guard let currentUserData = userData else { return }
        
        // Create new UserData with updated token
        let updatedUserData = UserData(
            name: currentUserData.name,
            dob: currentUserData.dob,
            picture: currentUserData.picture,
            sports: currentUserData.sports,
            user_id: currentUserData.user_id,
            token: token,
            token_type: tokenType ?? currentUserData.token_type,
            expires_in: expiresIn
        )
        
        // Persist and reschedule proactive refresh using new expiry
        saveUserSession(userData: updatedUserData)
        // Update login time to now so expiry math is based on refresh time
        self._loginTime = Date()
        saveLoginTimeToStorage()
        scheduleProactiveRefresh()
        print("Token refreshed successfully")
    }
    
    // MARK: - Refresh Token API Call
    func refreshTokenFromAPI(completion: @escaping (Bool) -> Void) {
        print("🔄 Refreshing token from API...")
        
        // Prepare headers with current Bearer token
        var headers = ["Content-Type": "application/json"]
        if let token = authToken, let tokenType = tokenType {
            headers["Authorization"] = "\(tokenType) \(token)"
            print("📤 Using current token for refresh: \(tokenType) \(token.prefix(20))...")
        } else {
            print("⚠️ No current token available for refresh")
        }
        
        APIService.shared.request(
            endpoint: .refreshToken,
            method: .POST,
            body: nil as RefreshTokenRequest?,
            headers: headers
        ) { [weak self] (result: Result<RefreshTokenResponse, APIError>) in
            switch result {
            case .success(let response):
                if response.isSuccess, let tokenData = response.data {
                    // Save the new token from refresh response
                    self?.updateToken(
                        token: tokenData.token,
                        tokenType: tokenData.token_type,
                        expiresIn: tokenData.expires_in
                    )
                    print("✅ Token refreshed from API successfully")
                    print("✅ New Token: \(tokenData.token.prefix(20))...")
                    print("✅ Token Type: \(tokenData.token_type)")
                    print("✅ Expires in: \(tokenData.expires_in) seconds")
                    completion(true)
                } else {
                    print("❌ Token refresh failed: \(response.errorMessage)")
                    completion(false)
                }
                
            case .failure(let error):
                print("❌ Token refresh API call failed: \(error)")
                completion(false)
            }
        }
    }
    
    // MARK: - Data Validation
    func validateSession() -> Bool {
        guard isLoggedIn else {
            print("Session invalid - User not logged in or token expired")
            return false
        }
        
        print("Session valid - User: \(userName ?? "Unknown")")
        return true
    }
    
    // MARK: - Debug Information
    func printUserInfo() {
        guard let userData = userData else {
            print("No user data available")
            return
        }
        
        print("User Data Manager Info:")
        print("Name: \(userData.name)")
        print("ID: \(userData.user_id)")
        print("DOB: \(userData.dob)")
        print("Picture: \(userData.picture ?? "No picture")")
        print("Sports: \(userData.sports ?? "No sports")")
        print("Token: \(userData.token.prefix(20))...")
        print("Token Type: \(userData.token_type)")
        print("Expires In: \(userData.expires_in) seconds")
        print("Login Time: \(_loginTime?.description ?? "Unknown")")
        print("Is Valid: \(isTokenValid)")
    }
    
    // MARK: - Private Storage Methods
    private func saveUserDataToStorage() {
        guard let userData = _userData else { return }
        
        do {
            let data = try JSONEncoder().encode(userData)
            UserDefaults.standard.set(data, forKey: userDataKey)
        } catch {
            print("Failed to save user data: \(error)")
        }
    }
    
    private func loadUserDataFromStorage() {
        guard let data = UserDefaults.standard.data(forKey: userDataKey) else { return }
        
        do {
            _userData = try JSONDecoder().decode(UserData.self, from: data)
        } catch {
            print("Failed to load user data: \(error)")
            _userData = nil
        }
    }
    
    private func saveLoginTimeToStorage() {
        guard let loginTime = _loginTime else { return }
        UserDefaults.standard.set(loginTime, forKey: loginTimeKey)
    }
    
    private func loadLoginTimeFromStorage() {
        _loginTime = UserDefaults.standard.object(forKey: loginTimeKey) as? Date
    }
    
    private func clearAllData() {
        _userData = nil
        _loginTime = nil
        
        UserDefaults.standard.removeObject(forKey: userDataKey)
        UserDefaults.standard.removeObject(forKey: loginTimeKey)
        UserDefaults.standard.removeObject(forKey: tokenKey)
        UserDefaults.standard.removeObject(forKey: tokenTypeKey)
        UserDefaults.standard.removeObject(forKey: tokenExpiryKey)
    }
    
    // MARK: - Initialization
    private func initializeFromStorage() {
        loadUserDataFromStorage()
        loadLoginTimeFromStorage()
        // Schedule proactive refresh if session is valid
        scheduleProactiveRefresh()
    }
    
    // MARK: - Public Initialization
    func initialize() {
        initializeFromStorage()
    }

    // MARK: - Proactive Refresh Scheduling (T-3 minutes)
    private func scheduleProactiveRefresh() {
        invalidateProactiveRefresh()
        guard let expiry = tokenExpiryTime else { return }
        let refreshLeadSeconds: TimeInterval = 3 * 60 // 3 minutes before expiry
        let fireDate = expiry.addingTimeInterval(-refreshLeadSeconds)
        let intervalUntilFire = fireDate.timeIntervalSinceNow
        
        if intervalUntilFire <= 0 {
            // Already within 3 minutes of expiry (or past) -> refresh immediately
            refreshTokenFromAPI { _ in }
            return
        }
        
        refreshTimer = Timer.scheduledTimer(withTimeInterval: intervalUntilFire, repeats: false) { [weak self] _ in
            self?.refreshTokenFromAPI { success in
                if !success {
                    // If refresh failed, you could optionally try again closer to expiry
                }
            }
        }
        refreshTimer?.tolerance = 5 // seconds tolerance to save power
        RunLoop.main.add(refreshTimer!, forMode: .common)
        
        let minutes = Int(intervalUntilFire / 60)
        let seconds = Int(intervalUntilFire.truncatingRemainder(dividingBy: 60))
        print("Scheduled token refresh in: \(minutes)m \(seconds)s (3m before expiry)")
    }

    private func invalidateProactiveRefresh() {
        refreshTimer?.invalidate()
        refreshTimer = nil
    }
}
