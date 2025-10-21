//
//  APIEndpoints.swift
//  AMSApp
//
//  Created by Ifat Zahid  on 26/09/25.
//
import Foundation

struct APIConfig {
    static let baseURL = "http://192.168.23.252:8087"
    // Alternative URLs to try if the above doesn't work:
    // static let baseURL = "http://192.168.23.252:8087/api"
    // static let baseURL = "https://192.168.23.252:8087"
}

enum Endpoint {
    case users
    case user(id: Int)
    case posts
    case post(id: Int)
    case login
    case refreshToken
    case reports
    case tournaments
    
    var path: String {
        switch self {
        case .users: return "/users"
        case .user(let id): return "/users/\(id)"
        case .posts: return "/posts"
        case .post(let id): return "/posts/\(id)"
        case .login: return "/api/login"
        case .refreshToken: return "/api/refresh"
        case .reports: return "/api/reports"
        case .tournaments: return "/api/athlete/tournament"
        }
    }
    
    var url: String {
        return APIConfig.baseURL + path
    }
}

enum HTTPMethod: String {
    case GET, POST, PUT, DELETE, PATCH
}

enum APIError: Error {
    case invalidURL
    case noData
    case decodingError(Error)
    case serverError(Int)
    case unknown(Error)
}
