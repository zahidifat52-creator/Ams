//
//  ExampleViewModel.swift
//  AMSApp
//
//  Created by Ifat Zahid on 26/09/25.
//

import Foundation

// MARK: - Example View Model (for Reports or other screens)
class ExampleViewModel: BaseViewModel {
    
    // MARK: - Callbacks for View
    var onLoadingStateChanged: ((Bool) -> Void)?
    var onDataLoaded: (([String]) -> Void)?
    var onError: ((String) -> Void)?
    
    // MARK: - Public Methods
    func loadData() {
        onLoadingStateChanged?(true)
        
        // Example: Use your global APIService
        apiService.authenticatedRequest<[String]>(endpoint: .users) { [weak self] result in
            DispatchQueue.main.async {
                self?.handleResult(result)
            }
        }
    }
    
    // MARK: - Private Methods
    private func handleResult(_ result: Result<[String], APIError>) {
        onLoadingStateChanged?(false)
        
        switch result {
        case .success(let data):
            onDataLoaded?(data)
        case .failure(let error):
            onError?(getErrorMessage(for: error)) // Using global error handling
        }
    }
}
