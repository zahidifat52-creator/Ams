# Quick Reference: New ViewModel Architecture

## 🎯 Quick Start

### Basic Pattern
```swift
// 1. Create ViewModel
let viewModel = SomeViewModel()

// 2. Setup Callbacks
viewModel.onDataLoaded = { data in
    // Update your UI here
}

viewModel.onError = { error in
    // Show error message
}

// 3. Fetch Data
viewModel.fetchData()
```

## 📋 Available ViewModels

### LoginViewModel
```swift
let vm = LoginViewModel()
vm.onLoginSuccess = { /* Go to home */ }
vm.onLoginError = { error in /* Show error */ }
vm.login(username: "user", password: "pass")
```

### UsersViewModel
```swift
let vm = UsersViewModel()
vm.onUsersLoaded = { users in /* Update UI */ }
vm.fetchUsers()  // or vm.fetchUser(id: 1)
```

### PostsViewModel
```swift
let vm = PostsViewModel()
vm.onPostsLoaded = { posts in /* Update UI */ }
vm.fetchPosts()  // or vm.fetchPost(id: 1)
```

### TournamentsViewModel
```swift
let vm = TournamentsViewModel()
vm.onTournamentsLoaded = { tournaments in /* Update UI */ }
vm.fetchTournaments()  // Requires authentication
```

## 🔧 Common Callbacks

All ViewModels support:
- `onLoadingStateChanged: ((Bool) -> Void)?` - Track loading state
- `onError: ((String) -> Void)?` - Handle errors
- Specific data callbacks (e.g., `onUsersLoaded`, `onPostsLoaded`)

## 🆕 Creating New ViewModel

```swift
class MyViewModel: BaseViewModel {
    // 1. Define callbacks
    var onDataLoaded: (([MyModel]) -> Void)?
    var onError: ((String) -> Void)?
    
    // 2. Create fetch method
    func fetchData() {
        apiService.request(
            endpoint: .myEndpoint,
            method: .GET
        ) { [weak self] (result: Result<[MyModel], APIError>) in
            DispatchQueue.main.async {
                switch result {
                case .success(let data):
                    self?.onDataLoaded?(data)
                case .failure(let error):
                    self?.onError?(self?.getErrorMessage(for: error))
                }
            }
        }
    }
}
```

## 🚫 What NOT to Do

❌ Don't call API methods directly from View Controllers:
```swift
// WRONG
APIService.shared.getUsers { ... }
```

✅ Always use ViewModels:
```swift
// CORRECT
let viewModel = UsersViewModel()
viewModel.fetchUsers()
```

## 🔑 Key Points

1. **APIService** = Only generic `request()` and `authenticatedRequest()`
2. **ViewModels** = All API calls + business logic
3. **View Controllers** = Only UI updates
4. **Models** = Data structures

## 📊 Architecture Flow

```
User Action
    ↓
View Controller calls ViewModel method
    ↓
ViewModel calls APIService.request()
    ↓
APIService makes network call
    ↓
Response comes back
    ↓
ViewModel processes response
    ↓
ViewModel triggers callback
    ↓
View Controller updates UI
```

## 🔐 Authentication

### Check Login Status
```swift
if UserDataManager.shared.isLoggedIn {
    // User is logged in
}
```

### Get Auth Token
```swift
let token = UserDataManager.shared.authToken
```

### Logout
```swift
UserDataManager.shared.logout()
```

### Manual Token Refresh
```swift
UserDataManager.shared.refreshTokenFromAPI { success in
    if success {
        // Token refreshed
    }
}
```

## 📝 Adding New Endpoint

### Step 1: Add to APIEndpoints.swift
```swift
enum Endpoint {
    case myNewEndpoint
    
    var path: String {
        case .myNewEndpoint: return "/api/my-endpoint"
    }
}
```

### Step 2: Create Models
```swift
struct MyRequest: Codable {
    let field: String
}

struct MyResponse: Codable {
    let data: [MyModel]
}
```

### Step 3: Add to ViewModel
```swift
func fetchMyData() {
    apiService.request(
        endpoint: .myNewEndpoint,
        method: .POST,
        body: MyRequest(field: "value")
    ) { [weak self] (result: Result<MyResponse, APIError>) in
        // Handle result
    }
}
```

## 🎨 Common Patterns

### Pattern 1: Simple GET Request
```swift
func fetchData() {
    apiService.request(endpoint: .users, method: .GET) { result in
        // Handle result
    }
}
```

### Pattern 2: POST with Body
```swift
func submitData(name: String) {
    let request = MyRequest(name: name)
    apiService.request(
        endpoint: .submit,
        method: .POST,
        body: request
    ) { result in
        // Handle result
    }
}
```

### Pattern 3: Authenticated Request
```swift
func fetchSecureData() {
    apiService.authenticatedRequest(
        endpoint: .secureData,
        method: .GET
    ) { result in
        // Handle result
        // Token will auto-refresh if expired
    }
}
```

## 🐛 Error Handling

ViewModels inherit error handling from BaseViewModel:
```swift
func getErrorMessage(for error: APIError) -> String {
    // Converts APIError to user-friendly message
}
```

Errors are automatically handled:
- `.invalidURL` → "Invalid server URL"
- `.noData` → "No data received"
- `.decodingError` → "Error processing response"
- `.serverError(401)` → Automatic token refresh
- `.serverError(code)` → "Server error (Code: X)"
- `.unknown(error)` → Network error message

## 📚 More Information

See `AMSApp/ViewModel/README.md` for complete documentation.

---
Last Updated: October 8, 2025



