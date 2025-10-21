//
//  UsersViewModel.swift
//  AMSApp
//
//  Created by Ifat Zahid on 08/10/25.
//

import Foundation

// MARK: - Users View Model
class UsersViewModel: BaseViewModel {
    
    // MARK: - Properties
    private(set) var users: [User] = []
    
    // MARK: - Callbacks for View
    var onLoadingStateChanged: ((Bool) -> Void)?
    var onUsersLoaded: (([User]) -> Void)?
    var onUserLoaded: ((User) -> Void)?
    var onError: ((String) -> Void)?
    
    // MARK: - Public Methods
    
    /// Fetch all users
    func fetchUsers() {
        print("📥 Fetching users...")
        onLoadingStateChanged?(true)
        showLoading(message: "Loading users...")
        
        apiService.request(
            endpoint: .users,
            method: .GET
        ) { [weak self] (result: Result<[User], APIError>) in
            DispatchQueue.main.async {
                self?.handleUsersResult(result)
            }
        }
    }
    
    /// Fetch a specific user by ID
    func fetchUser(id: Int) {
        print("📥 Fetching user with ID: \(id)")
        onLoadingStateChanged?(true)
        showLoading(message: "Loading user...")
        
        apiService.request(
            endpoint: .user(id: id),
            method: .GET
        ) { [weak self] (result: Result<User, APIError>) in
            DispatchQueue.main.async {
                self?.handleUserResult(result)
            }
        }
    }
    
    // MARK: - Private Methods
    
    private func handleUsersResult(_ result: Result<[User], APIError>) {
        hideLoading()
        onLoadingStateChanged?(false)
        
        switch result {
        case .success(let users):
            self.users = users
            print("✅ Successfully loaded \(users.count) users")
            onUsersLoaded?(users)
            
        case .failure(let error):
            print("❌ Failed to load users: \(error)")
            onError?(getErrorMessage(for: error))
        }
    }
    
    private func handleUserResult(_ result: Result<User, APIError>) {
        hideLoading()
        onLoadingStateChanged?(false)
        
        switch result {
        case .success(let user):
            print("✅ Successfully loaded user: \(user.name)")
            onUserLoaded?(user)
            
        case .failure(let error):
            print("❌ Failed to load user: \(error)")
            onError?(getErrorMessage(for: error))
        }
    }
}

