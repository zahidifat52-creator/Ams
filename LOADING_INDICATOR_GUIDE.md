# Loading Indicator Guide

## Overview
The app now has a comprehensive loading indicator system with the app's theme color (cyan/turquoise) that automatically shows during all API calls.

---

## 🎨 Theme Color

**Primary Color (Loading Indicator):** 
- RGB: `(0, 255, 229)` 
- Hex: `#00FFE5`
- UIColor: `UIColor(red: 0, green: 1, blue: 0.898, alpha: 1)`

This cyan/turquoise color is used throughout the app for progress indicators and is now the default color for loading spinners.

---

## 📦 Components Created

### 1. AppTheme.swift
Centralized theme management for colors and styles.

**Features:**
- ✅ Primary, secondary, and accent colors
- ✅ Status colors (success, warning, error)
- ✅ Loading indicator colors
- ✅ Hex color support
- ✅ Font management

**Usage:**
```swift
// Access theme colors
let primary = AppTheme.primaryColor
let loading = AppTheme.loadingIndicatorColor
let success = AppTheme.successColor

// Create color from hex
let color = UIColor(hex: "#00FFE5")

// Get hex from color
let hexString = color.hexString
```

---

### 2. LoadingIndicatorManager.swift
Singleton manager for showing/hiding loading indicators.

**Features:**
- ✅ Full-screen overlay with activity indicator
- ✅ Customizable messages
- ✅ Theme color integration
- ✅ Simple inline spinners
- ✅ Auto-dismiss on API completion
- ✅ Thread-safe (always runs on main thread)

**Usage:**
```swift
// Show loading
LoadingIndicatorManager.shared.show(message: "Loading...")

// Hide loading
LoadingIndicatorManager.shared.hide()

// Show on specific view
LoadingIndicatorManager.shared.show(on: someView, message: "Please wait...")

// Simple spinner (no overlay)
let spinner = LoadingIndicatorManager.shared.showSimpleSpinner(on: view)
LoadingIndicatorManager.shared.hideSimpleSpinner(from: view)
```

---

### 3. BaseViewModel Integration
All ViewModels inherit loading management from `BaseViewModel`.

**Features:**
- ✅ `showLoading(message:)` method
- ✅ `hideLoading()` method
- ✅ `isLoading` property (auto show/hide)
- ✅ Automatic in all API calls

**Usage in ViewModels:**
```swift
class MyViewModel: BaseViewModel {
    func fetchData() {
        showLoading(message: "Loading data...")
        
        apiService.request(...) { result in
            self.hideLoading()
            // Handle result
        }
    }
}
```

---

## 🚀 Automatic Loading in API Calls

### Login
```swift
let viewModel = LoginViewModel()
viewModel.login(username: "user", password: "pass")
// ✅ Shows: "Logging in..."
// ✅ Hides automatically on success/error
```

### Fetch Tournaments
```swift
let viewModel = TournamentsViewModel()
viewModel.fetchTournaments()
// ✅ Shows: "Loading tournaments..."
// ✅ Hides automatically when data loads
```

### Fetch Users
```swift
let viewModel = UsersViewModel()
viewModel.fetchUsers()
// ✅ Shows: "Loading users..."
// ✅ Hides automatically when data loads
```

### Fetch Posts
```swift
let viewModel = PostsViewModel()
viewModel.fetchPosts()
// ✅ Shows: "Loading posts..."
// ✅ Hides automatically when data loads
```

---

## 📱 UIViewController Extensions

View controllers have convenient methods for loading management:

```swift
class MyViewController: UIViewController {
    
    func loadData() {
        // Show loading on this view controller
        showLoading(message: "Loading...")
        
        // Fetch data...
        
        // Hide when done
        hideLoading()
    }
    
    func showGlobal() {
        // Show loading that covers entire app
        showGlobalLoading(message: "Processing...")
    }
}
```

**Methods Available:**
- `showLoading(message:)` - Show on current view controller
- `hideLoading()` - Hide from current view controller
- `showGlobalLoading(message:)` - Show on key window (covers entire app)

---

## 🎯 UIView Extensions

Views can show inline spinners:

```swift
// Show spinner on a view
let spinner = myView.showSpinner()

// Hide spinner from a view
myView.hideSpinner()

// Custom tag for multiple spinners
let customSpinner = myView.showSpinner(tag: 12345)
myView.hideSpinner(tag: 12345)
```

---

## 💡 Usage Examples

### Example 1: Basic ViewModel API Call
```swift
class ProductsViewModel: BaseViewModel {
    
    func fetchProducts() {
        showLoading(message: "Loading products...")
        
        apiService.authenticatedRequest(
            endpoint: .products,
            method: .GET
        ) { [weak self] result in
            self?.hideLoading()
            
            switch result {
            case .success(let products):
                // Update UI
            case .failure(let error):
                // Show error
            }
        }
    }
}
```

### Example 2: View Controller with Loading
```swift
class ProductsViewController: UIViewController {
    
    let viewModel = ProductsViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        loadProducts()
    }
    
    func loadProducts() {
        // Loading is automatically shown by ViewModel!
        viewModel.fetchProducts()
    }
}
```

### Example 3: Manual Loading Control
```swift
class CustomViewController: UIViewController {
    
    @IBAction func buttonTapped() {
        showLoading(message: "Processing...")
        
        // Do some work
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            self.hideLoading()
        }
    }
}
```

### Example 4: Inline Spinner
```swift
class TableViewController: UIViewController {
    
    @IBOutlet weak var containerView: UIView!
    
    func loadMore() {
        // Show spinner in container
        let spinner = containerView.showSpinner()
        
        // Fetch more data
        apiService.request(...) { result in
            // Hide spinner
            self.containerView.hideSpinner()
        }
    }
}
```

---

## 🎨 Customization

### Change Loading Indicator Color
```swift
// Globally
LoadingIndicatorManager.shared.indicatorColor = .red

// Or use theme color (default)
LoadingIndicatorManager.shared.indicatorColor = AppTheme.primaryColor
```

### Change Overlay Color
```swift
LoadingIndicatorManager.shared.overlayColor = UIColor.black.withAlphaComponent(0.5)
```

### Change Default Message
```swift
LoadingIndicatorManager.shared.loadingText = "Please wait..."
```

### Change Indicator Style
```swift
// Large (default)
LoadingIndicatorManager.shared.indicatorStyle = .large

// Medium
LoadingIndicatorManager.shared.indicatorStyle = .medium
```

---

## 🎯 Visual Appearance

### Full-Screen Loading Indicator
```
┌─────────────────────────────────────┐
│                                     │
│         Semi-transparent            │
│            Overlay                  │
│                                     │
│       ┌──────────────┐             │
│       │              │             │
│       │   ◌◌◌◌◌◌◌   │  ← Cyan spinner
│       │              │             │
│       │  Loading...  │  ← Message  │
│       │              │             │
│       └──────────────┘             │
│          White card                 │
│         with shadow                 │
│                                     │
└─────────────────────────────────────┘
```

**Design Features:**
- ✅ Semi-transparent black overlay (30% opacity)
- ✅ White rounded card (12pt corners)
- ✅ Shadow for depth (2pt offset, 8pt radius)
- ✅ Cyan/turquoise spinner (theme color)
- ✅ Custom message below spinner
- ✅ Smooth fade in/out animations

---

## 🔄 Loading Flow with ViewModels

```
User Action (e.g., Tap button)
        ↓
ViewModel.fetchData() called
        ↓
showLoading("Loading...")  ← Automatic
        ↓
┌─────────────────────────┐
│  Loading Indicator      │
│  Shows on Screen        │
│  (Cyan spinner)         │
└─────────────────────────┘
        ↓
API Call in Progress
        ↓
API Response Received
        ↓
hideLoading()  ← Automatic
        ↓
┌─────────────────────────┐
│  Loading Indicator      │
│  Fades Out              │
└─────────────────────────┘
        ↓
UI Updated with Data
```

---

## ✅ All ViewModels Updated

All existing ViewModels now show loading indicators automatically:

### ✅ LoginViewModel
- Login: "Logging in..."
- Shows during authentication
- Hides on success/error

### ✅ TournamentsViewModel
- Fetch tournaments: "Loading tournaments..."
- Shows during API call
- Hides when data loads

### ✅ UsersViewModel
- Fetch users: "Loading users..."
- Fetch user: "Loading user..."
- Shows during API calls
- Hides when data loads

### ✅ PostsViewModel
- Fetch posts: "Loading posts..."
- Fetch post: "Loading post..."
- Shows during API calls
- Hides when data loads

### ✅ ExampleViewModel
- Can easily add loading support
- Inherits from BaseViewModel
- Use `showLoading()` and `hideLoading()`

---

## 🧪 Testing

### Test 1: Login with Loading
```swift
let viewModel = LoginViewModel()
viewModel.login(username: "test", password: "pass")

// Expected:
// 1. Loading indicator appears with "Logging in..."
// 2. Cyan spinner animates
// 3. After API response, loading disappears
// 4. Success or error callback triggered
```

### Test 2: Fetch Data with Loading
```swift
let viewModel = TournamentsViewModel()
viewModel.fetchTournaments()

// Expected:
// 1. Loading indicator appears with "Loading tournaments..."
// 2. Cyan spinner animates
// 3. After data loads, loading disappears
// 4. UI updates with tournament data
```

### Test 3: Manual Loading
```swift
showLoading(message: "Custom message")
DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
    hideLoading()
}

// Expected:
// 1. Loading shows immediately
// 2. Shows for 2 seconds
// 3. Automatically hides
```

---

## 📊 Before & After

### BEFORE ❌
```swift
// No loading indicator
viewModel.fetchData()
// User sees nothing while data loads
```

### AFTER ✅
```swift
// Automatic loading indicator
viewModel.fetchData()
// ✅ User sees cyan spinner with "Loading..." message
// ✅ Professional, polished experience
// ✅ Consistent across entire app
```

---

## 🎁 Benefits

### User Experience
- ✅ Visual feedback during API calls
- ✅ Professional loading animations
- ✅ Consistent theme color throughout app
- ✅ Clear messaging ("Loading...", "Logging in...", etc.)

### Developer Experience
- ✅ Automatic in all ViewModels
- ✅ No manual management needed
- ✅ Easy customization
- ✅ Thread-safe implementation
- ✅ Reusable across entire app

### Code Quality
- ✅ Centralized loading management
- ✅ Consistent implementation
- ✅ No code duplication
- ✅ Easy to maintain

---

## 🔧 Advanced Usage

### Conditional Loading
```swift
func fetchData(showLoading: Bool = true) {
    if showLoading {
        self.showLoading(message: "Loading...")
    }
    
    apiService.request(...) { result in
        if showLoading {
            self.hideLoading()
        }
        // Handle result
    }
}
```

### Multiple Sequential Calls
```swift
func loadAllData() {
    showLoading(message: "Loading data...")
    
    fetchUsers { [weak self] in
        self?.fetchPosts { [weak self] in
            self?.fetchTournaments { [weak self] in
                self?.hideLoading()
            }
        }
    }
}
```

### Error Handling with Loading
```swift
func fetchData() {
    showLoading(message: "Loading...")
    
    apiService.request(...) { [weak self] result in
        self?.hideLoading()
        
        switch result {
        case .success(let data):
            // Update UI
        case .failure(let error):
            // Show error alert (loading already hidden)
            self?.showError(error)
        }
    }
}
```

---

## 📝 Best Practices

1. **Always hide loading in both success and error cases**
   ```swift
   // Good ✅
   apiService.request(...) { result in
       hideLoading()  // Always hide first
       switch result { ... }
   }
   
   // Bad ❌
   apiService.request(...) { result in
       switch result {
       case .success:
           hideLoading()  // Only hides on success
       case .failure:
           // Loading never hidden on error!
       }
   }
   ```

2. **Use descriptive messages**
   ```swift
   // Good ✅
   showLoading(message: "Logging in...")
   showLoading(message: "Loading tournaments...")
   
   // Bad ❌
   showLoading(message: "Please wait")
   showLoading(message: "Loading...")
   ```

3. **Don't nest loading indicators**
   ```swift
   // Bad ❌
   showLoading()
   fetchData { result in
       showLoading()  // Don't show another one!
       processData()
   }
   ```

4. **Use ViewModel loading for API calls**
   ```swift
   // Good ✅ - In ViewModel
   func fetchData() {
       showLoading()
       apiService.request(...)
   }
   
   // Avoid - In ViewController
   func fetchData() {
       showLoading()  // Better in ViewModel
       viewModel.fetchData()
   }
   ```

---

## 🎓 Summary

**What Was Added:**
1. ✅ `AppTheme.swift` - Centralized theme colors
2. ✅ `LoadingIndicatorManager.swift` - Loading management
3. ✅ `BaseViewModel` - Loading methods for all ViewModels
4. ✅ Updated all ViewModels with automatic loading
5. ✅ UIViewController extensions for easy usage
6. ✅ UIView extensions for inline spinners

**Result:**
- 🎨 Consistent cyan/turquoise loading indicators
- 🔄 Automatic loading in all API calls
- 💼 Professional user experience
- 🛠️ Easy to use and maintain

---

**Ready to Use!** 🎉

All API calls now automatically show a beautiful loading indicator with your app's theme color.

---

Last Updated: October 8, 2025  
Version: 1.0



