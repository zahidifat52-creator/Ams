# Token Flow Diagram

## Complete Token Lifecycle with Bearer Token

```
┌─────────────────────────────────────────────────────────────────────┐
│                          USER LOGIN                                  │
│                                                                      │
│  User enters: username + password                                   │
│         ↓                                                            │
│  POST /api/login                                                     │
│  Headers: { "Content-Type": "application/json" }                    │
│  Body: { "username": "...", "password": "..." }                     │
│         ↓                                                            │
│  Response 200 OK                                                     │
│  {                                                                   │
│    "data": {                                                         │
│      "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",           │
│      "token_type": "Bearer",                                         │
│      "expires_in": 3600                                              │
│    }                                                                 │
│  }                                                                   │
│         ↓                                                            │
│  UserDataManager.saveUserSession()                                  │
│  - Save token: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."          │
│  - Save token_type: "Bearer"                                         │
│  - Save expires_in: 3600                                             │
│  - Calculate expiry: now + 3600 seconds                              │
│  - Schedule proactive refresh: T-3 minutes                           │
│                                                                      │
└──────────────────────────┬───────────────────────────────────────────┘
                           ↓
┌─────────────────────────────────────────────────────────────────────┐
│                    TOKEN ACTIVE - READY TO USE                       │
│                                                                      │
│  Token stored in:                                                    │
│  - Memory: UserDataManager._userData                                │
│  - Disk: UserDefaults["user_data"]                                  │
│                                                                      │
│  Available via:                                                      │
│  - authToken: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."          │
│  - tokenType: "Bearer"                                               │
│  - bearerToken: "Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."  │
│                                                                      │
└──────────────────────────┬───────────────────────────────────────────┘
                           ↓
┌─────────────────────────────────────────────────────────────────────┐
│              MAKING AUTHENTICATED API REQUEST                        │
│                                                                      │
│  ViewModel calls:                                                    │
│  apiService.authenticatedRequest(endpoint: .tournaments)             │
│         ↓                                                            │
│  APIService.performAuthenticatedRequest()                           │
│  - Get token from UserDataManager.authToken                         │
│  - Get tokenType from UserDataManager.tokenType                     │
│  - Build Bearer token: "\(tokenType) \(token)"                      │
│  - Add to headers: ["Authorization": "Bearer eyJhbG..."]            │
│         ↓                                                            │
│  🔑 Log: "Using Bearer Token: Bearer eyJhbG..."                     │
│         ↓                                                            │
│  POST /api/athlete/tournament                                        │
│  Headers: {                                                          │
│    "Content-Type": "application/json",                              │
│    "Authorization": "Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..." │
│  }                                                                   │
│         ↓                                                            │
│  ┌────────────────┬────────────────┐                                │
│  │                │                │                                │
│  ↓                ↓                ↓                                │
│ 200 OK          401 Unauthorized  Other Error                       │
│                                                                      │
└──┬───────────────────┬────────────────────┬──────────────────────────┘
   │                   │                    │
   ↓                   ↓                    ↓
SUCCESS           TOKEN EXPIRED        NETWORK ERROR
   │                   │                    │
   │                   │                    │
   ↓                   ↓                    ↓
Return data      Auto Refresh         Return error
to ViewModel          │
                      │
                      ↓
┌─────────────────────────────────────────────────────────────────────┐
│              AUTOMATIC TOKEN REFRESH (401 Error)                     │
│                                                                      │
│  🔄 Log: "Received 401 - Attempting token refresh..."               │
│         ↓                                                            │
│  UserDataManager.refreshTokenFromAPI()                              │
│  - Get current authToken: "OLD_TOKEN"                               │
│  - Get current tokenType: "Bearer"                                   │
│  - Build headers with current Bearer token                          │
│         ↓                                                            │
│  📤 Log: "Using current token for refresh: Bearer OLD_TOKEN..."     │
│         ↓                                                            │
│  POST /api/refresh                                                   │
│  Headers: {                                                          │
│    "Content-Type": "application/json",                              │
│    "Authorization": "Bearer OLD_TOKEN"  ← 🔑 Current token sent!    │
│  }                                                                   │
│  Body: {}                                                            │
│         ↓                                                            │
│  Response 200 OK                                                     │
│  {                                                                   │
│    "data": {                                                         │
│      "token": "NEW_FRESH_TOKEN",                                     │
│      "token_type": "Bearer",                                         │
│      "expires_in": 3600                                              │
│    }                                                                 │
│  }                                                                   │
│         ↓                                                            │
│  UserDataManager.updateToken()                                      │
│  - Replace old token with: "NEW_FRESH_TOKEN"                        │
│  - Update token_type: "Bearer"                                       │
│  - Update expires_in: 3600                                           │
│  - Reset login time to NOW                                           │
│  - Reschedule proactive refresh                                     │
│         ↓                                                            │
│  ✅ Log: "Token refreshed from API successfully"                    │
│  ✅ Log: "New Token: NEW_FRESH_TOKEN..."                            │
│         ↓                                                            │
│  Retry original request with NEW token                               │
│  POST /api/athlete/tournament                                        │
│  Headers: {                                                          │
│    "Authorization": "Bearer NEW_FRESH_TOKEN"  ← 🔑 New token!       │
│  }                                                                   │
│         ↓                                                            │
│  Response 200 OK - SUCCESS! ✅                                      │
│                                                                      │
└──────────────────────────┬───────────────────────────────────────────┘
                           ↓
                    Back to TOKEN ACTIVE
```

---

## Proactive Token Refresh (Background Process)

```
Token saved at: 12:00:00
Expires in: 3600 seconds (1 hour)
Expiry time: 13:00:00

         │
         │ Normal API requests (Bearer token included)
         │
         ↓
Time: 12:57:00 (T-3 minutes)
         │
         ↓
┌─────────────────────────────────────────────────────────────────┐
│              PROACTIVE REFRESH TIMER FIRES                       │
│                                                                  │
│  Timer.scheduledTimer fires at T-3 minutes                      │
│         ↓                                                        │
│  UserDataManager.refreshTokenFromAPI()                          │
│         ↓                                                        │
│  POST /api/refresh                                               │
│  Headers: {                                                      │
│    "Authorization": "Bearer CURRENT_TOKEN"  ← 🔑 Current token  │
│  }                                                               │
│         ↓                                                        │
│  Response: { "token": "REFRESHED_TOKEN", ... }                  │
│         ↓                                                        │
│  Save new token                                                  │
│  Reset expiry time to: NOW + 3600                               │
│  Schedule next refresh at: NEW_TIME - 3 minutes                 │
│         ↓                                                        │
│  ✅ Token refreshed BEFORE expiry                               │
│  ✅ User experience uninterrupted                               │
│                                                                  │
└──────────────────────────┬───────────────────────────────────────┘
                           ↓
                Continue normal API requests
```

---

## Bearer Token Format

```
┌─────────────────────────────────────────────────────────────┐
│                   BEARER TOKEN ANATOMY                       │
└─────────────────────────────────────────────────────────────┘

Full Bearer Token:
┌──────────┬───┬──────────────────────────────────────────────┐
│  Bearer  │   │  eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...    │
└──────────┴───┴──────────────────────────────────────────────┘
     ↑      ↑                      ↑
     │      │                      │
Token Type Space           Access Token (JWT)

Stored separately:
- token_type: "Bearer"
- token: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."

Combined when needed:
- bearerToken: "Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."

Used in headers:
- "Authorization": "Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
```

---

## API Request Headers Comparison

### 1️⃣ Login Request (NO Bearer Token)
```
POST /api/login
┌────────────────────────────────────────┐
│ Headers:                               │
│ ├─ Content-Type: application/json     │
│ └─ Authorization: ❌ NONE             │
└────────────────────────────────────────┘
```

### 2️⃣ Refresh Request (WITH Bearer Token - Current Token)
```
POST /api/refresh
┌────────────────────────────────────────────────────────────┐
│ Headers:                                                   │
│ ├─ Content-Type: application/json                         │
│ └─ Authorization: Bearer CURRENT_TOKEN ✅ (Current token) │
└────────────────────────────────────────────────────────────┘
```

### 3️⃣ Authenticated Request (WITH Bearer Token)
```
POST /api/athlete/tournament
┌────────────────────────────────────────────────────────────┐
│ Headers:                                                   │
│ ├─ Content-Type: application/json                         │
│ └─ Authorization: Bearer ACTIVE_TOKEN ✅ (Active token)   │
└────────────────────────────────────────────────────────────┘
```

---

## Token State Diagram

```
┌─────────────────┐
│   NO TOKEN      │ ← App Launch / Logged Out
└────────┬────────┘
         │ User logs in
         ↓
┌─────────────────┐
│  TOKEN SAVED    │ ← Login successful
└────────┬────────┘
         │
         ↓
┌─────────────────┐
│  TOKEN ACTIVE   │ ← Used in all authenticated requests
└────────┬────────┘
         │
         ├───────────────────────┐
         │                       │
         ↓                       ↓
┌─────────────────┐    ┌─────────────────┐
│ PROACTIVE       │    │  401 ERROR      │
│ REFRESH         │    │  RECEIVED       │
│ (T-3 min)       │    │                 │
└────────┬────────┘    └────────┬────────┘
         │                       │
         └───────────┬───────────┘
                     │
                     ↓
            ┌─────────────────┐
            │ REFRESH TOKEN   │ ← Call /api/refresh WITH Bearer token
            │ API CALLED      │
            └────────┬────────┘
                     │
         ┌───────────┴───────────┐
         │                       │
         ↓                       ↓
┌─────────────────┐    ┌─────────────────┐
│ REFRESH         │    │ REFRESH         │
│ SUCCESS         │    │ FAILED          │
└────────┬────────┘    └────────┬────────┘
         │                       │
         ↓                       ↓
┌─────────────────┐    ┌─────────────────┐
│ NEW TOKEN       │    │ LOGOUT /        │
│ SAVED           │    │ LOGIN REQUIRED  │
└────────┬────────┘    └─────────────────┘
         │
         ↓
┌─────────────────┐
│  TOKEN ACTIVE   │ ← Continue with new token
└─────────────────┘
```

---

## Code Flow: Where Bearer Token is Used

```
┌──────────────────────────────────────────────────────────────┐
│                    VIEW CONTROLLER                            │
│                                                               │
│  let viewModel = TournamentsViewModel()                      │
│  viewModel.fetchTournaments()                                │
└───────────────────────┬──────────────────────────────────────┘
                        ↓
┌──────────────────────────────────────────────────────────────┐
│                      VIEW MODEL                               │
│                                                               │
│  apiService.authenticatedRequest(                            │
│      endpoint: .tournaments,                                 │
│      method: .POST                                           │
│  )                                                           │
└───────────────────────┬──────────────────────────────────────┘
                        ↓
┌──────────────────────────────────────────────────────────────┐
│                     API SERVICE                               │
│                                                               │
│  performAuthenticatedRequest() {                             │
│      // 🔑 GET BEARER TOKEN                                 │
│      if let token = UserDataManager.shared.authToken,       │
│         let tokenType = UserDataManager.shared.tokenType {  │
│                                                              │
│          headers["Authorization"] = "\(tokenType) \(token)" │
│          // Result: "Bearer eyJhbGci..."                    │
│      }                                                       │
│                                                              │
│      request(headers: headers)                              │
│  }                                                           │
└───────────────────────┬──────────────────────────────────────┘
                        ↓
┌──────────────────────────────────────────────────────────────┐
│                  USER DATA MANAGER                            │
│                                                               │
│  var authToken: String? {                                    │
│      return userData?.token  // "eyJhbGci..."               │
│  }                                                           │
│                                                              │
│  var tokenType: String? {                                    │
│      return userData?.token_type  // "Bearer"               │
│  }                                                           │
│                                                              │
│  var bearerToken: String? {                                  │
│      return "\(token_type) \(token)"                        │
│      // "Bearer eyJhbGci..."                                │
│  }                                                           │
└──────────────────────────────────────────────────────────────┘
```

---

## Key Points Summary

✅ **Login** → Receive token → Save to UserDataManager  
✅ **Authenticated Requests** → Auto-include Bearer token in headers  
✅ **Refresh Token** → Send CURRENT Bearer token → Receive NEW token → Save  
✅ **401 Error** → Auto refresh → Retry with new token  
✅ **Proactive Refresh** → Refresh 3 min before expiry → Prevent 401s  
✅ **Debug Logs** → Full visibility of token operations  

---

**Every authenticated API call now automatically includes:**
```
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

**No manual configuration needed! 🎉**



