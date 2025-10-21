# Before & After Comparison

## 🔴 BEFORE: API Methods in APIService

### APIService.swift (OLD)
```swift
final class APIService {
    static let shared = APIService()
    
    // ❌ Specific API methods mixed with generic ones
    
    func login(username: String, password: String, 
               completion: @escaping (Result<LoginResponse, APIError>) -> Void) {
        let request = LoginRequest(username: username, password: password)
        request<LoginResponse>(endpoint: .login, method: .POST, body: request, completion: completion)
    }
    
    func getUsers(completion: @escaping (Result<[User], APIError>) -> Void) {
        request<[User]>(endpoint: .users, completion: completion)
    }
    
    func getTournaments(completion: @escaping (Result<TournamentResponse, APIError>) -> Void) {
        authenticatedRequest<TournamentResponse>(
            endpoint: .tournaments,
            method: .POST,
            completion: completion
        )
    }
    
    // ... more specific methods
}
```

### HomeViewController.swift (OLD)
```swift
class HomeViewController: UIViewController {
    private var tournaments: [Tournament] = []
    
    private func loadTournaments() {
        // ❌ Direct API call from View Controller
        APIService.shared.getTournaments { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let response):
                    if response.status {
                        self?.tournaments = response.data
                        self?.competitionCollectionView.reloadData()
                    }
                case .failure(let error):
                    self?.handleError(error)
                }
            }
        }
    }
}
```

### LoginViewController.swift (OLD - Hypothetical)
```swift
class LoginViewController: UIViewController {
    func loginButtonTapped() {
        // ❌ Direct API call from View Controller
        APIService.shared.login(username: username, password: password) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let response):
                    // Handle success
                case .failure(let error):
                    // Handle error
                }
            }
        }
    }
}
```

---

## 🟢 AFTER: API Methods in ViewModels

### APIService.swift (NEW)
```swift
final class APIService {
    static let shared = APIService()
    
    // ✅ ONLY generic request methods
    
    func request<T: Decodable>(
        endpoint: Endpoint,
        method: HTTPMethod = .GET,
        body: Encodable? = nil,
        headers: [String: String] = ["Content-Type": "application/json"],
        completion: @escaping (Result<T, APIError>) -> Void
    ) {
        // Generic networking logic
    }
    
    func authenticatedRequest<T: Decodable>(
        endpoint: Endpoint,
        method: HTTPMethod = .GET,
        body: Encodable? = nil,
        completion: @escaping (Result<T, APIError>) -> Void
    ) {
        // Generic authenticated networking logic with auto token refresh
    }
    
    // ✅ No specific API methods!
}
```

### LoginViewModel.swift (NEW)
```swift
class LoginViewModel: BaseViewModel {
    var onLoginSuccess: (() -> Void)?
    var onLoginError: ((String) -> Void)?
    
    // ✅ API call logic in ViewModel
    func login(username: String, password: String) {
        let loginRequest = LoginRequest(username: username, password: password)
        
        apiService.request(
            endpoint: .login,
            method: .POST,
            body: loginRequest
        ) { [weak self] (result: Result<LoginResponse, APIError>) in
            DispatchQueue.main.async {
                self?.handleLoginResult(result)
            }
        }
    }
    
    private func handleLoginResult(_ result: Result<LoginResponse, APIError>) {
        switch result {
        case .success(let response):
            if response.isSuccess {
                if let userData = response.data {
                    UserDataManager.shared.saveUserSession(userData: userData)
                    onLoginSuccess?()
                }
            } else {
                onLoginError?(response.errorMessage)
            }
        case .failure(let error):
            onLoginError?(getErrorMessage(for: error))
        }
    }
}
```

### TournamentsViewModel.swift (NEW)
```swift
class TournamentsViewModel: BaseViewModel {
    private(set) var tournaments: [Tournament] = []
    var onTournamentsLoaded: (([Tournament]) -> Void)?
    var onError: ((String) -> Void)?
    
    // ✅ API call logic in ViewModel
    func fetchTournaments() {
        apiService.authenticatedRequest(
            endpoint: .tournaments,
            method: .POST
        ) { [weak self] (result: Result<TournamentResponse, APIError>) in
            DispatchQueue.main.async {
                self?.handleTournamentsResult(result)
            }
        }
    }
    
    private func handleTournamentsResult(_ result: Result<TournamentResponse, APIError>) {
        switch result {
        case .success(let response):
            if response.status && response.code == 200 {
                self.tournaments = response.data
                onTournamentsLoaded?(response.data)
            } else {
                let errorMsg = response.errors.first?.value ?? "Failed to load"
                onError?(errorMsg)
            }
        case .failure(let error):
            onError?(getErrorMessage(for: error))
        }
    }
}
```

### HomeViewController.swift (NEW)
```swift
class HomeViewController: UIViewController {
    private var tournaments: [Tournament] = []
    // ✅ ViewModel handles API logic
    private let tournamentsViewModel = TournamentsViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTournamentsViewModel()
        loadTournaments()
    }
    
    private func setupTournamentsViewModel() {
        // ✅ Clean callback-based architecture
        tournamentsViewModel.onTournamentsLoaded = { [weak self] tournaments in
            self?.tournaments = tournaments
            self?.competitionCollectionView.reloadData()
        }
        
        tournamentsViewModel.onError = { [weak self] errorMessage in
            self?.showEmptyTournaments()
        }
    }
    
    private func loadTournaments() {
        // ✅ Simple, clean call
        tournamentsViewModel.fetchTournaments()
    }
}
```

### LoginViewController.swift (NEW - Hypothetical)
```swift
class LoginViewController: UIViewController {
    // ✅ ViewModel handles API logic
    private let viewModel = LoginViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupViewModel()
    }
    
    private func setupViewModel() {
        // ✅ Clean callback-based architecture
        viewModel.onLoginSuccess = { [weak self] in
            self?.navigateToHome()
        }
        
        viewModel.onLoginError = { [weak self] error in
            self?.showError(error)
        }
    }
    
    func loginButtonTapped() {
        // ✅ Simple, clean call
        viewModel.login(username: usernameField.text, password: passwordField.text)
    }
}
```

---

## 📊 Side-by-Side Comparison

| Aspect | BEFORE ❌ | AFTER ✅ |
|--------|----------|----------|
| **APIService Role** | Networking + Business Logic | Networking Only |
| **API Methods** | `login()`, `getUsers()`, etc. | `request()`, `authenticatedRequest()` |
| **ViewModels** | None or minimal | Full business logic layer |
| **View Controllers** | Call APIService directly | Call ViewModels only |
| **Code Reusability** | Low (duplicate logic) | High (generic methods) |
| **Testability** | Difficult to test | Easy to test each layer |
| **Separation of Concerns** | Mixed | Clear separation |
| **Maintainability** | Hard (changes affect multiple files) | Easy (changes in one ViewModel) |

---

## 🎯 Architecture Comparison

### BEFORE ❌
```
┌─────────────────┐
│ View Controller │
│                 │
│  - UI Logic     │
│  - API Calls ✗  │
│  - Error Handle │
└────────┬────────┘
         │
         │ Direct calls to specific methods
         ↓
┌─────────────────┐
│   APIService    │
│                 │
│  - login()      │
│  - getUsers()   │
│  - getPosts()   │
│  - getTournaments() │
│  - request()    │
└────────┬────────┘
         │
         ↓
     Network
```

### AFTER ✅
```
┌─────────────────┐
│ View Controller │
│                 │
│  - UI Logic     │
│  - Callbacks    │
└────────┬────────┘
         │
         │ viewModel.fetchData()
         ↓
┌─────────────────┐
│   ViewModel     │
│                 │
│  - API Calls ✓  │
│  - Business Logic │
│  - Data Processing │
└────────┬────────┘
         │
         │ apiService.request()
         ↓
┌─────────────────┐
│   APIService    │
│                 │
│  - request()    │
│  - authenticatedRequest() │
└────────┬────────┘
         │
         ↓
     Network
```

---

## 💡 Benefits Summary

### BEFORE Problems ❌
1. ❌ Business logic scattered in APIService
2. ❌ View Controllers tightly coupled to API methods
3. ❌ Hard to test individual components
4. ❌ Duplicate error handling code
5. ❌ APIService becomes bloated over time
6. ❌ Changes to API affect multiple files

### AFTER Benefits ✅
1. ✅ Clean separation of concerns (Networking, Business Logic, UI)
2. ✅ ViewModels are independently testable
3. ✅ Generic APIService works for any endpoint
4. ✅ Centralized error handling in BaseViewModel
5. ✅ Easy to add new features (just add ViewModel)
6. ✅ Changes isolated to relevant ViewModel
7. ✅ Reusable patterns across the app
8. ✅ Better code organization and maintainability

---

## 🔄 Migration Example

### Migrating a Feature

#### BEFORE ❌
```swift
// In APIService.swift
func getReports(completion: @escaping (Result<[Report], APIError>) -> Void) {
    authenticatedRequest<[Report]>(endpoint: .reports, completion: completion)
}

// In ReportsViewController.swift
APIService.shared.getReports { result in
    switch result {
    case .success(let reports):
        // Update UI
    case .failure(let error):
        // Show error
    }
}
```

#### AFTER ✅
```swift
// Create ReportsViewModel.swift
class ReportsViewModel: BaseViewModel {
    var onReportsLoaded: (([Report]) -> Void)?
    
    func fetchReports() {
        apiService.authenticatedRequest(
            endpoint: .reports,
            method: .GET
        ) { [weak self] (result: Result<[Report], APIError>) in
            DispatchQueue.main.async {
                switch result {
                case .success(let reports):
                    self?.onReportsLoaded?(reports)
                case .failure(let error):
                    self?.onError?(self?.getErrorMessage(for: error))
                }
            }
        }
    }
}

// In ReportsViewController.swift
let viewModel = ReportsViewModel()
viewModel.onReportsLoaded = { reports in /* Update UI */ }
viewModel.fetchReports()
```

---

## 📈 Lines of Code Comparison

### APIService
- **Before:** ~200 lines (generic + specific methods)
- **After:** ~140 lines (generic methods only)
- **Reduction:** -30% ✅

### ViewControllers
- **Before:** ~150 lines (UI + API + error handling)
- **After:** ~100 lines (UI + callbacks only)
- **Reduction:** -33% ✅

### New ViewModels
- **Added:** ~80 lines each (business logic)
- **Benefit:** Reusable, testable, maintainable ✅

---

**Bottom Line:** The new architecture is cleaner, more maintainable, and follows SOLID principles better than before! 🎉



