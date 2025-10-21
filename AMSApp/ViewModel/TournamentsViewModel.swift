//
//  TournamentsViewModel.swift
//  AMSApp
//
//  Created by Ifat Zahid on 08/10/25.
//

import Foundation

// MARK: - Tournaments View Model
class TournamentsViewModel: BaseViewModel {
    
    // MARK: - Properties
    private(set) var tournaments: [Tournament] = []
    
    // MARK: - Callbacks for View
    var onLoadingStateChanged: ((Bool) -> Void)?
    var onTournamentsLoaded: (([Tournament]) -> Void)?
    var onError: ((String) -> Void)?
    
    // MARK: - Public Methods
    
    /// Fetch all tournaments (authenticated request)
    func fetchTournaments() {
        print("📥 Fetching tournaments...")
        onLoadingStateChanged?(true)
        showLoading(message: "Loading tournaments...")
        
        apiService.authenticatedRequest(
            endpoint: .tournaments,
            method: .POST
        ) { [weak self] (result: Result<TournamentResponse, APIError>) in
            DispatchQueue.main.async {
                self?.handleTournamentsResult(result)
            }
        }
    }
    
    // MARK: - Private Methods
    
    private func handleTournamentsResult(_ result: Result<TournamentResponse, APIError>) {
        hideLoading()
        onLoadingStateChanged?(false)
        
        switch result {
        case .success(let response):
            if response.status && response.code == 200 {
                self.tournaments = response.data
                print("✅ Successfully loaded \(response.data.count) tournaments")
                onTournamentsLoaded?(response.data)
            } else {
                let errorMsg = response.errors.first?.value ?? "Failed to load tournaments"
                print("❌ Failed to load tournaments: \(errorMsg)")
                onError?(errorMsg)
            }
            
        case .failure(let error):
            print("❌ Failed to load tournaments: \(error)")
            onError?(getErrorMessage(for: error))
        }
    }
}

