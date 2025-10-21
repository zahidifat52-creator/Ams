//
//  PostsViewModel.swift
//  AMSApp
//
//  Created by Ifat Zahid on 08/10/25.
//

import Foundation

// MARK: - Posts View Model
class PostsViewModel: BaseViewModel {
    
    // MARK: - Properties
    private(set) var posts: [Post] = []
    
    // MARK: - Callbacks for View
    var onLoadingStateChanged: ((Bool) -> Void)?
    var onPostsLoaded: (([Post]) -> Void)?
    var onPostLoaded: ((Post) -> Void)?
    var onError: ((String) -> Void)?
    
    // MARK: - Public Methods
    
    /// Fetch all posts
    func fetchPosts() {
        print("📥 Fetching posts...")
        onLoadingStateChanged?(true)
        showLoading(message: "Loading posts...")
        
        apiService.request(
            endpoint: .posts,
            method: .GET
        ) { [weak self] (result: Result<[Post], APIError>) in
            DispatchQueue.main.async {
                self?.handlePostsResult(result)
            }
        }
    }
    
    /// Fetch a specific post by ID
    func fetchPost(id: Int) {
        print("📥 Fetching post with ID: \(id)")
        onLoadingStateChanged?(true)
        showLoading(message: "Loading post...")
        
        apiService.request(
            endpoint: .post(id: id),
            method: .GET
        ) { [weak self] (result: Result<Post, APIError>) in
            DispatchQueue.main.async {
                self?.handlePostResult(result)
            }
        }
    }
    
    // MARK: - Private Methods
    
    private func handlePostsResult(_ result: Result<[Post], APIError>) {
        hideLoading()
        onLoadingStateChanged?(false)
        
        switch result {
        case .success(let posts):
            self.posts = posts
            print("✅ Successfully loaded \(posts.count) posts")
            onPostsLoaded?(posts)
            
        case .failure(let error):
            print("❌ Failed to load posts: \(error)")
            onError?(getErrorMessage(for: error))
        }
    }
    
    private func handlePostResult(_ result: Result<Post, APIError>) {
        hideLoading()
        onLoadingStateChanged?(false)
        
        switch result {
        case .success(let post):
            print("✅ Successfully loaded post: \(post.title)")
            onPostLoaded?(post)
            
        case .failure(let error):
            print("❌ Failed to load post: \(error)")
            onError?(getErrorMessage(for: error))
        }
    }
}

