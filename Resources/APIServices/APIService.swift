import Foundation

final class APIService {
    static let shared = APIService()
    private init() {}
    
    func request<T: Decodable>(
        endpoint: Endpoint,
        method: HTTPMethod = .GET,
        body: Encodable? = nil,
        headers: [String: String] = ["Content-Type": "application/json"],
        completion: @escaping (Result<T, APIError>) -> Void
    ) {
        guard let url = URL(string: endpoint.url) else {
            print("❌ Invalid URL: \(endpoint.url)")
            completion(.failure(.invalidURL))
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        
        headers.forEach { request.setValue($1, forHTTPHeaderField: $0) }
        
        if let body = body {
            do { 
                request.httpBody = try JSONEncoder().encode(body)
                if let bodyData = request.httpBody {
                    print("📤 Request Body: \(String(data: bodyData, encoding: .utf8) ?? "Unable to decode")")
                }
            }
            catch { 
                print("❌ Encoding Error: \(error)")
                completion(.failure(.decodingError(error)))
                return 
            }
        }
        
        print("🌐 Making \(method.rawValue) request to: \(endpoint.url)")
        print("📋 Headers: \(headers)")
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("❌ Network Error: \(error.localizedDescription)")
                completion(.failure(.unknown(error)))
                return
            }
            
            if let httpResponse = response as? HTTPURLResponse {
                print("📊 Response Status Code: \(httpResponse.statusCode)")
                print("📋 Response Headers: \(httpResponse.allHeaderFields)")
                
                if !(200...299).contains(httpResponse.statusCode) {
                    if let data = data {
                        print("❌ Error Response Body: \(String(data: data, encoding: .utf8) ?? "Unable to decode")")
                    }
                    completion(.failure(.serverError(httpResponse.statusCode)))
                    return
                }
            }
            
            guard let data = data else {
                print("❌ No data received")
                completion(.failure(.noData))
                return
            }
            
            print("✅ Response Data: \(String(data: data, encoding: .utf8) ?? "Unable to decode")")
            
            do {
                let decoded = try JSONDecoder().decode(T.self, from: data)
                completion(.success(decoded))
            } catch {
                print("❌ Decoding Error: \(error)")
                completion(.failure(.decodingError(error)))
            }
        }.resume()
    }
    
    // MARK: - Authenticated Request with Auto Token Refresh
    func authenticatedRequest<T: Decodable>(
        endpoint: Endpoint,
        method: HTTPMethod = .GET,
        body: Encodable? = nil,
        completion: @escaping (Result<T, APIError>) -> Void
    ) {
        performAuthenticatedRequest(endpoint: endpoint, method: method, body: body, isRetry: false, completion: completion)
    }
    
    private func performAuthenticatedRequest<T: Decodable>(
        endpoint: Endpoint,
        method: HTTPMethod = .GET,
        body: Encodable? = nil,
        isRetry: Bool,
        completion: @escaping (Result<T, APIError>) -> Void
    ) {
        var headers = ["Content-Type": "application/json"]
        
        if let token = UserDataManager.shared.authToken, let tokenType = UserDataManager.shared.tokenType {
            let bearerToken = "\(tokenType) \(token)"
            headers["Authorization"] = bearerToken
            print("🔑 Using Bearer Token: \(tokenType) \(token.prefix(20))...")
        } else {
            print("⚠️ No authentication token available")
        }
        
        request(endpoint: endpoint, method: method, body: body, headers: headers) { [weak self] (result: Result<T, APIError>) in
            switch result {
            case .success(let data):
                completion(.success(data))
                
            case .failure(let error):
                // Check if it's a 401 error and we haven't already retried
                if case .serverError(401) = error, !isRetry {
                    print("🔄 Received 401 - Attempting token refresh...")
                    self?.refreshTokenAndRetry(endpoint: endpoint, method: method, body: body, completion: completion)
                } else {
                    completion(.failure(error))
                }
            }
        }
    }
    
    private func refreshTokenAndRetry<T: Decodable>(
        endpoint: Endpoint,
        method: HTTPMethod,
        body: Encodable?,
        completion: @escaping (Result<T, APIError>) -> Void
    ) {
        UserDataManager.shared.refreshTokenFromAPI { [weak self] success in
            if success {
                print("✅ Token refreshed successfully - Retrying original request")
                self?.performAuthenticatedRequest(endpoint: endpoint, method: method, body: body, isRetry: true, completion: completion)
            } else {
                print("❌ Token refresh failed - Redirecting to login")
                completion(.failure(.serverError(401)))
            }
        }
    }
    
}
