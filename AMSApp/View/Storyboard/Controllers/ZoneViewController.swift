//
//  ZoneViewController.swift
//  AMSApp
//
//  Created by Ifat Zahid  on 01/10/25.
//

import UIKit

class ZoneViewController: UIViewController {
    
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var collectionView: UICollectionView!
    
    // MARK: - Properties
    private var tournaments: [Tournament] = []
    private let tournamentsViewModel = TournamentsViewModel()
    
    // Sample data model
    struct ZoneData {
        let day: String
        let month: String
        let title: String
        let event: String
        let level: String
        let badgeImage: String
    }
    
    // Sample data array
//    var zoneItems: [ZoneData] = [
//        ZoneData(day: "15", month: "AUG", title: "National Championships", event: "400m Sprint", level: "Senior Level", badgeImage: "Gold"),
//        ZoneData(day: "22", month: "AUG", title: "State Competition", event: "100m Sprint", level: "Junior Level", badgeImage: "Gold"),
//        ZoneData(day: "05", month: "SEP", title: "Regional Meet", event: "200m Sprint", level: "Senior Level", badgeImage: "Gold")
//    ]

    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupTableView()
        setupCompetitionCollectionView()
        setupNavigationBar()
        setupTournamentsViewModel()
        loadTournaments()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Reload tournaments when view appears (in case user logged in)
        if tournaments.isEmpty {
            loadTournaments()
        }
    }
    
    func setupTableView() {
        // Register the custom cell
        let nib = UINib(nibName: "ZoneTableViewCell", bundle: nil)
        tableView.register(nib, forCellReuseIdentifier: "ZoneTableViewCell")
        
        // Set delegate and datasource
        tableView.delegate = self
        tableView.dataSource = self
        
        // Configure table view appearance
        tableView.separatorStyle = .none
        tableView.backgroundColor = .white
        tableView.showsVerticalScrollIndicator = false
        
        // Set row height
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 131
    }
    
    func setupNavigationBar() {
        // Customize navigation bar if needed
        title = "My Zone"
        navigationController?.navigationBar.prefersLargeTitles = false
    }
    private func setupCompetitionCollectionView() {
        // Register the custom cell
        let nib = UINib(nibName: "TournamentCollectionViewCell", bundle: nil)
        collectionView.register(nib, forCellWithReuseIdentifier: "TournamentCollectionViewCell")
        
        // Set delegates
        collectionView.delegate = self
        collectionView.dataSource = self
        
        // Configure layout for horizontal scrolling with proper padding
        if let layout = collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            layout.scrollDirection = .horizontal
            layout.minimumLineSpacing = 15
            layout.minimumInteritemSpacing = 0
            // Add left padding to align with reference design
            layout.sectionInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        }
        
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.backgroundColor = .clear
    }
    
    // MARK: - Tournament API Methods
    private func setupTournamentsViewModel() {
        tournamentsViewModel.onLoadingStateChanged = { [weak self] isLoading in
            // Optionally show/hide loading indicator
            print("ZoneViewController: Tournaments loading: \(isLoading)")
        }
        
        tournamentsViewModel.onTournamentsLoaded = { [weak self] tournaments in
            print("📱 ZoneViewController: Received \(tournaments.count) tournaments")
            self?.tournaments = tournaments
            print("📱 ZoneViewController: Set tournaments array to \(self?.tournaments.count ?? 0) items")
            self?.collectionView.reloadData()
            print("📱 ZoneViewController: Collection view reloaded")
            print("✅ ZoneViewController: Tournaments loaded: \(tournaments.count) tournaments")
        }
        
        tournamentsViewModel.onError = { [weak self] errorMessage in
            print("❌ ZoneViewController: Failed to load tournaments: \(errorMessage)")
            self?.showEmptyTournaments()
        }
    }
    
    private func loadTournaments() {
        tournamentsViewModel.fetchTournaments()
    }
    
    private func showEmptyTournaments() {
        // Show fallback sample data when API fails
        tournaments = [
            Tournament(
                id: 0,
                eventName: "Sample Championship 2025",
                sportId: 16,
                fromDate: "2025-12-01",
                toDate: "2025-12-07",
                eventYear: "2025",
                isQuestionarie: nil,
                createdAt: "",
                updatedAt: "",
                deletedAt: nil,
                sportName: "Athletics"
            )
        ]
        collectionView.reloadData()
    }

}

// MARK: - UITableViewDelegate, UITableViewDataSource
extension ZoneViewController: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
//        return zoneItems.count
        return 10
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "ZoneTableViewCell", for: indexPath) as? ZoneTableViewCell else {
            return UITableViewCell()
        }
        
//        let item = zoneItems[indexPath.row]
//        cell.configure(day: item.day, month: item.month, title: item.title, event: item.event, level: item.level, badgeImage: item.badgeImage)
        
        return cell
    }
    
//    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
//        // Handle cell selection
//        let selectedItem = zoneItems[indexPath.row]
//        print("Selected: \(selectedItem.title)")
//    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 131
    }
}

// MARK: - UICollectionViewDataSource
extension ZoneViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        print("📱 ZoneViewController: numberOfItemsInSection called - tournaments.count = \(tournaments.count)")
        return tournaments.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "TournamentCollectionViewCell", for: indexPath) as! TournamentCollectionViewCell
        
        let tournament = tournaments[indexPath.item]
        print("📱 ZoneViewController: Configuring cell \(indexPath.item) with tournament: \(tournament.eventName)")
        print("📱 ZoneViewController: Tournament dates - from: \(tournament.fromDate), to: \(tournament.toDate)")
        print("📱 ZoneViewController: Formatted date range (single label): '\(tournament.formattedDateRange)'")
        print("📱 ZoneViewController: Days left calculation: \(tournament.daysLeft)")
        
        // Configure cell with tournament data
        cell.configure(
            title: tournament.eventName,
            date: tournament.formattedDateRange,
            daysLeft: tournament.daysLeft,
            backgroundColor: .systemTeal
        )
        
        return cell
    }
}

// MARK: - UICollectionViewDelegateFlowLayout
extension ZoneViewController: UICollectionViewDelegateFlowLayout {
    
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        // Set the size for each cell matching reference design
        let height: CGFloat = collectionView.frame.height
        // Account for left (16) + right (16) padding = 32, plus extra spacing
        let width: CGFloat = collectionView.bounds.width - 62
        return CGSize(width: width, height: height)
    }
}

// MARK: - UICollectionViewDelegate
extension ZoneViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        // Handle cell tap
        print("Competition cell tapped at index: \(indexPath.item)")
    }
}
 // Hello one 
