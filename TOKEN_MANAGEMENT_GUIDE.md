# Token Management Guide

## Overview
This application now has a comprehensive token management system that:
1. ✅ Saves refresh tokens from the API
2. ✅ Automatically sends Bearer tokens in all API headers
3. ✅ Automatically refreshes tokens when they expire
4. ✅ Retries failed requests after token refresh

---

## 🔐 Token Flow

### 1. Login Flow
```
User Login
    ↓
POST /api/login
    ↓
Response contains:
    - token (access token)
    - token_type (e.g., "Bearer")
    - expires_in (seconds)
    ↓
Save to UserDataManager
    ↓
Token available for all authenticated requests
```

### 2. Token Usage in API Calls
```
Authenticated API Request
    ↓
Get current token from UserDataManager
    ↓
Add to header: "Authorization: Bearer {token}"
    ↓
Make API call
    ↓
If 200: Success ✅
If 401: Token expired → Trigger refresh
```

### 3. Token Refresh Flow
```
Token expires or 401 error
    ↓
Call /api/refresh with current Bearer token in header
    ↓
Response contains new:
    - token (new access token)
    - token_type
    - expires_in
    ↓
Save new token to UserDataManager
    ↓
Retry original failed request with new token
    ↓
Success ✅
```

### 4. Proactive Token Refresh
```
Token saved with expires_in = 3600 seconds
    ↓
Schedule refresh for T-3 minutes (3420 seconds)
    ↓
Timer fires 3 minutes before expiry
    ↓
Automatically call /api/refresh
    ↓
Save new token
    ↓
Reschedule next refresh
```

---

## 🔑 Implementation Details

### Token Storage (UserDataManager)

```swift
// Access Token
var authToken: String? {
    return userData?.token
}

// Bearer Token (formatted)
var bearerToken: String? {
    guard let token = authToken, 
          let tokenType = userData?.token_type else { return nil }
    return "\(tokenType) \(token)"
}

// Token Expiry
var tokenExpiryTime: Date? {
    guard let loginTime = _loginTime,
          let userData = _userData else { return nil }
    return loginTime.addingTimeInterval(TimeInterval(userData.expires_in))
}
```

### Login & Token Save

```swift
// After successful login
UserDataManager.shared.saveUserSession(userData: userData)

// Internally saves:
// - User data (name, dob, picture, sports, user_id)
// - Token (access token)
// - Token type (e.g., "Bearer")
// - Expires in (seconds)
// - Login time (for expiry calculation)
```

### Token Refresh with Bearer Token

```swift
func refreshTokenFromAPI(completion: @escaping (Bool) -> Void) {
    // Prepare headers with current Bearer token
    var headers = ["Content-Type": "application/json"]
    if let token = authToken, let tokenType = tokenType {
        headers["Authorization"] = "\(tokenType) \(token)"
        print("📤 Using current token for refresh")
    }
    
    // Call refresh endpoint with Bearer token
    APIService.shared.request(
        endpoint: .refreshToken,
        method: .POST,
        body: nil as RefreshTokenRequest?,
        headers: headers
    ) { result in
        // Save new token from response
        if let newToken = response.data {
            self.updateToken(
                token: newToken.token,
                tokenType: newToken.token_type,
                expiresIn: newToken.expires_in
            )
        }
    }
}
```

### Authenticated API Requests

```swift
func authenticatedRequest<T: Decodable>(
    endpoint: Endpoint,
    method: HTTPMethod = .GET,
    body: Encodable? = nil,
    completion: @escaping (Result<T, APIError>) -> Void
) {
    // Automatically adds Bearer token to headers
    var headers = ["Content-Type": "application/json"]
    
    if let token = UserDataManager.shared.authToken,
       let tokenType = UserDataManager.shared.tokenType {
        headers["Authorization"] = "\(tokenType) \(token)"
        print("🔑 Using Bearer Token: \(tokenType) \(token.prefix(20))...")
    }
    
    // Make request with Bearer token
    request(endpoint: endpoint, method: method, body: body, headers: headers) { result in
        switch result {
        case .success:
            // Handle success
        case .failure(.serverError(401)):
            // Automatically refresh token and retry
            refreshTokenAndRetry()
        }
    }
}
```

---

## 📋 API Request Examples

### Example 1: Login (No Bearer Token)

**Request:**
```http
POST /api/login
Content-Type: application/json

{
  "username": "athlete@example.com",
  "password": "password123"
}
```

**Response:**
```json
{
  "data": {
    "name": "John Doe",
    "dob": "1990-01-01",
    "picture": "https://example.com/pic.jpg",
    "sports": "Athletics",
    "user_id": 123,
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "token_type": "Bearer",
    "expires_in": 3600
  },
  "errors": {},
  "code": 200
}
```

**What Happens:**
1. Token is saved: `eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...`
2. Token type is saved: `Bearer`
3. Expiry is calculated: Current time + 3600 seconds
4. Proactive refresh scheduled for: Current time + 3420 seconds (T-3 minutes)

---

### Example 2: Refresh Token (WITH Bearer Token)

**Request:**
```http
POST /api/refresh
Content-Type: application/json
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...

{}
```

**Response:**
```json
{
  "status": true,
  "message": "Token refreshed successfully",
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.NEW_TOKEN...",
    "token_type": "Bearer",
    "expires_in": 3600
  },
  "errors": {},
  "code": 200
}
```

**What Happens:**
1. ✅ Current Bearer token sent in Authorization header
2. ✅ New token received and saved
3. ✅ Old token is replaced
4. ✅ New expiry time calculated
5. ✅ New proactive refresh scheduled

---

### Example 3: Authenticated Request (WITH Bearer Token)

**Request:**
```http
POST /api/athlete/tournament
Content-Type: application/json
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...

{}
```

**Response:**
```json
{
  "status": true,
  "message": "Success",
  "data": [
    {
      "id": 1,
      "event_name": "National Championship 2025",
      "sport_name": "Athletics",
      "from_date": "2025-12-01",
      "to_date": "2025-12-07"
    }
  ],
  "errors": {},
  "code": 200
}
```

**What Happens:**
1. ✅ Bearer token automatically added to header
2. ✅ Request succeeds with valid token
3. ✅ Data returned to ViewModel
4. ✅ UI updated

---

### Example 4: 401 Error & Auto Refresh

**Initial Request:**
```http
POST /api/athlete/tournament
Authorization: Bearer EXPIRED_TOKEN
```

**Response:**
```http
HTTP 401 Unauthorized
```

**Auto Refresh Triggered:**
```http
POST /api/refresh
Authorization: Bearer EXPIRED_TOKEN
```

**Refresh Response:**
```json
{
  "data": {
    "token": "NEW_FRESH_TOKEN",
    "token_type": "Bearer",
    "expires_in": 3600
  },
  "code": 200
}
```

**Retry Original Request:**
```http
POST /api/athlete/tournament
Authorization: Bearer NEW_FRESH_TOKEN
```

**Success:**
```http
HTTP 200 OK
{
  "status": true,
  "data": [...]
}
```

---

## 🔄 Token Lifecycle

```
┌─────────────────────────────────────────────────────────┐
│                    LOGIN                                 │
│  - User enters credentials                              │
│  - POST /api/login                                       │
│  - Receive token, token_type, expires_in                │
│  - Save to UserDataManager                              │
└─────────────────┬───────────────────────────────────────┘
                  ↓
┌─────────────────────────────────────────────────────────┐
│              TOKEN ACTIVE                                │
│  - Token saved in memory & UserDefaults                 │
│  - All API calls use: Authorization: Bearer {token}     │
│  - Proactive refresh scheduled at T-3 minutes           │
└─────────────────┬───────────────────────────────────────┘
                  ↓
┌─────────────────────────────────────────────────────────┐
│          PROACTIVE REFRESH (T-3 min)                    │
│  - Timer fires 3 minutes before expiry                  │
│  - POST /api/refresh with current Bearer token          │
│  - Receive new token                                    │
│  - Save new token                                       │
│  - Reschedule next refresh                              │
└─────────────────┬───────────────────────────────────────┘
                  ↓
           ┌──────┴──────┐
           │             │
           ↓             ↓
    TOKEN VALID    TOKEN EXPIRED (401)
           │             │
           │             ↓
           │    ┌────────────────┐
           │    │ AUTO REFRESH   │
           │    │ - POST /refresh│
           │    │ - Get new token│
           │    │ - Retry request│
           │    └────────┬───────┘
           │             │
           └──────┬──────┘
                  ↓
         Back to TOKEN ACTIVE
```

---

## 📱 Usage in Code

### ViewModel Usage (Recommended)

```swift
// In any ViewModel
class MyViewModel: BaseViewModel {
    func fetchData() {
        // Bearer token automatically included
        apiService.authenticatedRequest(
            endpoint: .myEndpoint,
            method: .GET
        ) { result in
            // Token refresh happens automatically if needed
            switch result {
            case .success(let data):
                // Handle success
            case .failure(let error):
                // Handle error
            }
        }
    }
}
```

### Direct Usage (Advanced)

```swift
// Check if token is valid
if UserDataManager.shared.isTokenValid {
    print("Token is still valid")
}

// Get current token
if let token = UserDataManager.shared.authToken {
    print("Current token: \(token)")
}

// Get Bearer token (formatted)
if let bearerToken = UserDataManager.shared.bearerToken {
    print("Bearer token: \(bearerToken)")
}

// Manually refresh token
UserDataManager.shared.refreshTokenFromAPI { success in
    if success {
        print("Token refreshed successfully")
    }
}
```

---

## 🎯 Key Features

### 1. Automatic Bearer Token Injection
✅ All `authenticatedRequest()` calls automatically include Bearer token  
✅ Token format: `{token_type} {token}` (e.g., "Bearer eyJhbG...")  
✅ No manual header configuration needed  

### 2. Automatic Token Refresh
✅ 401 errors trigger automatic token refresh  
✅ Original request is retried with new token  
✅ Transparent to the calling code  

### 3. Proactive Token Refresh
✅ Token refreshed 3 minutes before expiry  
✅ Prevents 401 errors during user sessions  
✅ Seamless user experience  

### 4. Secure Token Storage
✅ Token stored in UserDefaults (encrypted by iOS)  
✅ Token expires after specified time  
✅ Token cleared on logout  

### 5. Debug Logging
✅ `🔑 Using Bearer Token: Bearer eyJhbG...`  
✅ `✅ Token refreshed from API successfully`  
✅ `✅ New Token: eyJhbG...`  
✅ Clear visibility of token operations  

---

## ⚠️ Important Notes

1. **Refresh Token Endpoint Requirements:**
   - ✅ Must accept current Bearer token in Authorization header
   - ✅ Must return new token, token_type, and expires_in
   - ✅ Should validate the current token before issuing new one

2. **Token Expiry:**
   - Token expiry is calculated from login time
   - Proactive refresh happens at T-3 minutes
   - Manual refresh can be triggered anytime

3. **Security:**
   - Tokens are stored securely in UserDefaults
   - Tokens are cleared on logout
   - Old tokens are replaced immediately on refresh

4. **Error Handling:**
   - 401 errors trigger automatic refresh
   - If refresh fails, user is redirected to login
   - Network errors are handled gracefully

---

## 🧪 Testing

### Test Scenarios

1. **Login Flow:**
   ```swift
   let viewModel = LoginViewModel()
   viewModel.onLoginSuccess = { print("✅ Login successful") }
   viewModel.login(username: "test@example.com", password: "password")
   ```

2. **Authenticated Request:**
   ```swift
   let viewModel = TournamentsViewModel()
   viewModel.onTournamentsLoaded = { print("✅ Data loaded") }
   viewModel.fetchTournaments()
   // Check console for: 🔑 Using Bearer Token: Bearer eyJhbG...
   ```

3. **Token Refresh:**
   ```swift
   UserDataManager.shared.refreshTokenFromAPI { success in
       print(success ? "✅ Refreshed" : "❌ Failed")
   }
   // Check console for:
   // 📤 Using current token for refresh: Bearer eyJhbG...
   // ✅ Token refreshed from API successfully
   // ✅ New Token: eyJhbG...
   ```

4. **401 Auto Recovery:**
   - Wait for token to expire
   - Make authenticated request
   - Should see automatic refresh and retry

---

## 📊 Debug Output Example

```
🔑 Using Bearer Token: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
🌐 Making POST request to: http://192.168.23.252:8087/api/athlete/tournament
📋 Headers: ["Content-Type": "application/json", "Authorization": "Bearer eyJhbG..."]
📊 Response Status Code: 200
✅ Response Data: {"status":true,"data":[...],"code":200}
✅ Successfully loaded 5 tournaments
```

When token expires:
```
🔑 Using Bearer Token: Bearer OLD_TOKEN...
📊 Response Status Code: 401
🔄 Received 401 - Attempting token refresh...
📤 Using current token for refresh: Bearer OLD_TOKEN...
✅ Token refreshed from API successfully
✅ New Token: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.NEW_TOKEN...
✅ Token refreshed successfully - Retrying original request
🔑 Using Bearer Token: Bearer NEW_TOKEN...
📊 Response Status Code: 200
✅ Success!
```

---

## 🎓 Summary

✅ **Tokens are saved** from login and refresh API responses  
✅ **Bearer tokens are used** in all authenticated API requests  
✅ **Token refresh is automatic** on 401 errors  
✅ **Proactive refresh** prevents token expiry during usage  
✅ **Debug logging** provides full visibility  
✅ **Secure storage** via UserDefaults  
✅ **Seamless UX** with auto-retry on refresh  

---

**Last Updated:** October 8, 2025  
**Version:** 2.0  
**Status:** ✅ Fully Implemented



