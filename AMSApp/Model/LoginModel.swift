//
//  LoginModel.swift
//  AMSApp
//
//  Created by Ifat Zahid on 26/09/25.
//

import Foundation

// MARK: - Login Request Model
struct LoginRequest: Codable {
    let username: String
    let password: String
}

// MARK: - Login Response Model
struct LoginResponse: Codable {
    let data: UserData?
    let errors: [String: [String]]
    let code: Int
    
    var isSuccess: Bool {
        return code == 200 && data != nil
    }
    
    var errorMessage: String {
        if let firstError = errors.first?.value.first {
            return firstError
        }
        return "An error occurred. Please try again."
    }
}

// MARK: - User Data Model
struct UserData: Codable {
    let name: String
    let dob: String
    let picture: String?
    let sports: String?
    let user_id: Int
    let token: String
    let token_type: String
    let expires_in: Int
}

// MARK: - Refresh Token Models
struct RefreshTokenRequest: Codable {
    // No body needed for refresh token API
}

struct RefreshTokenResponse: Codable {
    let status: Bool
    let message: String
    let data: RefreshTokenData?
    let errors: [String: [String]]
    let code: Int
    
    var isSuccess: Bool {
        return code == 200 && data != nil
    }
    
    var errorMessage: String {
        if let firstError = errors.first?.value.first {
            return firstError
        }
        return "Token refresh failed. Please login again."
    }
}

struct RefreshTokenData: Codable {
    let token: String
    let token_type: String
    let expires_in: Int
}
