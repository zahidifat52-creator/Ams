# ViewModel Architecture Documentation

## Overview

The application now follows a clean MVVM architecture where **ViewModels handle all API calling logic**, while the **APIService class only provides generic request methods**.

## Architecture Changes

### APIService (Generic Layer)
The `APIService` class now only contains:
- ✅ `request<T>()` - Generic method for making any API call
- ✅ `authenticatedRequest<T>()` - Generic method for authenticated API calls
- ✅ Token refresh logic with automatic retry
- ❌ **No specific API methods** (e.g., no `login()`, `getUsers()`, etc.)

### ViewModels (Business Logic Layer)
All API calls are now handled in their respective ViewModels:

1. **LoginViewModel** - Handles authentication
2. **UsersViewModel** - Handles user-related API calls
3. **PostsViewModel** - Handles post-related API calls  
4. **TournamentsViewModel** - Handles tournament-related API calls
5. **ExampleViewModel** - Example/template for other ViewModels

## Usage Examples

### 1. LoginViewModel

```swift
let viewModel = LoginViewModel()

// Setup callbacks
viewModel.onLoadingStateChanged = { isLoading in
    // Show/hide loading indicator
}

viewModel.onLoginSuccess = {
    // Navigate to home screen
}

viewModel.onLoginError = { errorMessage in
    // Show error alert
}

// Perform login
viewModel.login(username: "user@example.com", password: "password")

// Check existing session
if viewModel.checkExistingSession() {
    // User is already logged in
}
```

### 2. UsersViewModel

```swift
let viewModel = UsersViewModel()

// Setup callbacks
viewModel.onLoadingStateChanged = { isLoading in
    // Show/hide loading indicator
}

viewModel.onUsersLoaded = { users in
    // Update UI with users list
    print("Loaded \(users.count) users")
}

viewModel.onUserLoaded = { user in
    // Update UI with single user details
    print("User: \(user.name)")
}

viewModel.onError = { errorMessage in
    // Show error alert
}

// Fetch all users
viewModel.fetchUsers()

// Fetch specific user
viewModel.fetchUser(id: 1)

// Access loaded users
let allUsers = viewModel.users
```

### 3. PostsViewModel

```swift
let viewModel = PostsViewModel()

// Setup callbacks
viewModel.onLoadingStateChanged = { isLoading in
    // Show/hide loading indicator
}

viewModel.onPostsLoaded = { posts in
    // Update UI with posts list
    print("Loaded \(posts.count) posts")
}

viewModel.onPostLoaded = { post in
    // Update UI with single post details
    print("Post: \(post.title)")
}

viewModel.onError = { errorMessage in
    // Show error alert
}

// Fetch all posts
viewModel.fetchPosts()

// Fetch specific post
viewModel.fetchPost(id: 1)

// Access loaded posts
let allPosts = viewModel.posts
```

### 4. TournamentsViewModel

```swift
let viewModel = TournamentsViewModel()

// Setup callbacks
viewModel.onLoadingStateChanged = { isLoading in
    // Show/hide loading indicator
}

viewModel.onTournamentsLoaded = { tournaments in
    // Update UI with tournaments list
    print("Loaded \(tournaments.count) tournaments")
    for tournament in tournaments {
        print("- \(tournament.eventName) (\(tournament.formattedDateRange))")
        print("  Days left: \(tournament.daysLeft)")
    }
}

viewModel.onError = { errorMessage in
    // Show error alert
}

// Fetch tournaments (requires authentication)
viewModel.fetchTournaments()

// Access loaded tournaments
let allTournaments = viewModel.tournaments
```

### 5. Creating Custom ViewModels

To create a new ViewModel for your API endpoint:

```swift
import Foundation

class MyCustomViewModel: BaseViewModel {
    
    // MARK: - Properties
    private(set) var data: [MyModel] = []
    
    // MARK: - Callbacks
    var onLoadingStateChanged: ((Bool) -> Void)?
    var onDataLoaded: (([MyModel]) -> Void)?
    var onError: ((String) -> Void)?
    
    // MARK: - API Methods
    func fetchData() {
        print("📥 Fetching data...")
        onLoadingStateChanged?(true)
        
        // For non-authenticated requests
        apiService.request(
            endpoint: .myEndpoint,
            method: .GET
        ) { [weak self] (result: Result<[MyModel], APIError>) in
            DispatchQueue.main.async {
                self?.handleResult(result)
            }
        }
        
        // OR for authenticated requests
        apiService.authenticatedRequest(
            endpoint: .myEndpoint,
            method: .GET
        ) { [weak self] (result: Result<[MyModel], APIError>) in
            DispatchQueue.main.async {
                self?.handleResult(result)
            }
        }
    }
    
    // MARK: - Result Handling
    private func handleResult(_ result: Result<[MyModel], APIError>) {
        onLoadingStateChanged?(false)
        
        switch result {
        case .success(let data):
            self.data = data
            print("✅ Successfully loaded \(data.count) items")
            onDataLoaded?(data)
            
        case .failure(let error):
            print("❌ Failed to load data: \(error)")
            onError?(getErrorMessage(for: error))
        }
    }
}
```

## Benefits of This Architecture

1. **Separation of Concerns**
   - APIService: Network layer (how to make requests)
   - ViewModels: Business logic (what requests to make, how to handle responses)
   - Views/Controllers: UI layer (display data)

2. **Testability**
   - ViewModels can be tested independently
   - Easy to mock APIService for unit tests

3. **Reusability**
   - Generic APIService can be reused for any endpoint
   - ViewModels encapsulate specific business logic

4. **Maintainability**
   - All logic for a feature is in one ViewModel
   - Changes to API handling don't affect multiple files

5. **Type Safety**
   - Strongly typed responses with Codable models
   - Compile-time checking of request/response types

## Authentication & Token Management

The architecture includes automatic token refresh:

```swift
// Token is automatically refreshed when:
// 1. API returns 401 (Unauthorized)
// 2. 3 minutes before token expires (proactive refresh)

// Manual token refresh (if needed)
UserDataManager.shared.refreshTokenFromAPI { success in
    if success {
        print("Token refreshed successfully")
    } else {
        print("Token refresh failed - please login again")
    }
}

// Check if user is logged in
if UserDataManager.shared.isLoggedIn {
    // User has valid session
}

// Get current auth token
if let token = UserDataManager.shared.authToken {
    print("Auth token: \(token)")
}

// Logout
UserDataManager.shared.logout()
```

## Error Handling

All ViewModels inherit from `BaseViewModel` which provides:

```swift
// Centralized error message handling
func getErrorMessage(for error: APIError) -> String {
    switch error {
    case .invalidURL:
        return "Invalid server URL. Please check your connection."
    case .noData:
        return "No data received from server."
    case .decodingError:
        return "Error processing server response."
    case .serverError(let statusCode):
        return "Server error (Code: \(statusCode)). Please try again later."
    case .unknown(let error):
        return "Network error: \(error.localizedDescription)"
    }
}
```

## Adding New Endpoints

1. Add endpoint to `APIEndpoints.swift`:
```swift
enum Endpoint {
    // ... existing cases
    case myNewEndpoint
    
    var path: String {
        switch self {
        // ... existing cases
        case .myNewEndpoint: return "/api/my-endpoint"
        }
    }
}
```

2. Create request/response models in `Model/`:
```swift
struct MyRequest: Codable {
    let field1: String
    let field2: Int
}

struct MyResponse: Codable {
    let data: [MyModel]
    let status: Bool
    let message: String
}
```

3. Create or use existing ViewModel:
```swift
func fetchMyData() {
    apiService.request(
        endpoint: .myNewEndpoint,
        method: .POST,
        body: MyRequest(field1: "value", field2: 123)
    ) { [weak self] (result: Result<MyResponse, APIError>) in
        // Handle result
    }
}
```

## Migration Guide

If you have old code using the previous architecture:

### Old Way ❌
```swift
APIService.shared.getUsers { result in
    // Handle result
}
```

### New Way ✅
```swift
let viewModel = UsersViewModel()
viewModel.onUsersLoaded = { users in
    // Handle users
}
viewModel.fetchUsers()
```

---

**Last Updated:** October 8, 2025  
**Version:** 1.0



