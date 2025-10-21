//
//  APIModel.swift
//  AMSApp
//
//  Created by Ifat Zahid on 26/09/25.
//

import Foundation

// MARK: - Example Models for API
struct User: Codable {
    let id: Int
    let name: String
    let username: String
    let email: String
    let phone: String?
    let website: String?
}

struct Post: Codable {
    let id: Int
    let userId: Int
    let title: String
    let body: String
}
