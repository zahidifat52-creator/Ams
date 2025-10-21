//
//  HomeViewController.swift
//  AMSApp
//
//  Created by Ifat Zahid  on 26/09/25.
//

import UIKit


class HomeViewController: UIViewController {
    
    // MARK: - IBOutlets
    
    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var wellnessCardView: UIView!
    @IBOutlet weak var caloriesCardView: UIView!
    @IBOutlet weak var dailyMacrosCardView: UIView!
    @IBOutlet weak var competitionCollectionView: UICollectionView!
    @IBOutlet weak var bmiCardView: UIView!
    @IBOutlet weak var profileImageView: UIImageView!
    
    // MARK: - Properties
    private var tournaments: [Tournament] = []
    private let tournamentsViewModel = TournamentsViewModel()
    
    let progressView = CircularProgressView(frame: .zero)
    let wellnessScoreView = WellnessScoreView(frame: .zero)
    let caloriesProgressView = CaloriesProgressView(frame: .zero)
    
    // Macro progress views
    let carbsProgressView = MacroProgressView(frame: .zero)
    let fatProgressView = MacroProgressView(frame: .zero)
    let proteinProgressView = MacroProgressView(frame: .zero)

    override func viewDidLoad() {
        super.viewDidLoad()
        setupProfileImageTapGesture()
        setupProgressView()
        setupWellnessScoreView()
        setupCaloriesProgressView()
        setupDailyMacrosView()
        setupCompetitionCollectionView()
        setupBMICardTapGesture()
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
    
    private func setupProfileImageTapGesture() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(profileImageTapped))
        profileImageView.addGestureRecognizer(tapGesture)
        profileImageView.isUserInteractionEnabled = true
    }
    
    @objc private func profileImageTapped() {
        print("👤 Profile image tapped!")
        navigateToProfileViewController()
    }
    
    private func navigateToProfileViewController() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let profileVC = storyboard.instantiateViewController(withIdentifier: "ProfileViewController") as? ProfileViewController {
            
            // Check if we have a navigation controller
            if let navigationController = self.navigationController {
                // Push with navigation controller
                navigationController.pushViewController(profileVC, animated: true)
                print("✅ Navigating to ProfileViewController")
            } else {
                // Present modally if no navigation controller
                profileVC.modalPresentationStyle = .fullScreen
                present(profileVC, animated: true, completion: nil)
                print("✅ Presenting ProfileViewController modally")
            }
        } else {
            print("❌ Failed to instantiate ProfileViewController")
        }
    }
    
    private func setupBMICardTapGesture() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(bmiCardTapped))
        bmiCardView.addGestureRecognizer(tapGesture)
        bmiCardView.isUserInteractionEnabled = true
    }
    
    @objc private func bmiCardTapped() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let bmiVC = storyboard.instantiateViewController(withIdentifier: "BMICalculatorViewController") as! BMICalculatorViewController
        bmiVC.modalPresentationStyle = .overFullScreen
        bmiVC.modalTransitionStyle = .crossDissolve
        present(bmiVC, animated: true)
    }
    
    
    private func setupProgressView() {
        progressView.translatesAutoresizingMaskIntoConstraints = false
        progressView.lineWidth = 8
        progressView.progressColor = UIColor(red: 0, green: 1, blue: 0.898, alpha: 1) 
        progressView.trackColor = .white
        cardView.addSubview(progressView)

        // Set constraints
        NSLayoutConstraint.activate([
            progressView.centerYAnchor.constraint(equalTo: cardView.centerYAnchor),
            progressView.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -30),
            progressView.widthAnchor.constraint(equalToConstant: 86),
            progressView.heightAnchor.constraint(equalToConstant: 86)
        ])

        // Set the progress value (0.0 to 1.0)
        progressView.setProgress(0.7, animated: true)
    }
    
    private func setupWellnessScoreView() {
        wellnessScoreView.translatesAutoresizingMaskIntoConstraints = false
        wellnessScoreView.lineWidth = 9
        
        wellnessCardView.addSubview(wellnessScoreView)
        
        NSLayoutConstraint.activate([
            wellnessScoreView.topAnchor.constraint(equalTo: wellnessCardView.topAnchor, constant: 40),
            wellnessScoreView.centerXAnchor.constraint(equalTo: wellnessCardView.centerXAnchor),
            wellnessScoreView.widthAnchor.constraint(equalToConstant: 120),
            wellnessScoreView.heightAnchor.constraint(equalToConstant: 120)
        ])
        
        // Set wellness score after a short delay to ensure layout is complete
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
            self?.wellnessScoreView.setScore(22, animated: true)
        }
    }
    
    private func setupCaloriesProgressView() {
        caloriesProgressView.translatesAutoresizingMaskIntoConstraints = false
        caloriesProgressView.progressCornerRadius = 8
        caloriesProgressView.trackColor = UIColor.white.withAlphaComponent(0.4)
        caloriesProgressView.progressColor = UIColor(red: 0.525, green: 0.667, blue: 0.227, alpha: 1) // #86AA3A
        
        caloriesCardView.addSubview(caloriesProgressView)
        
        NSLayoutConstraint.activate([
            caloriesProgressView.leadingAnchor.constraint(equalTo: caloriesCardView.leadingAnchor, constant: 20),
            caloriesProgressView.trailingAnchor.constraint(equalTo: caloriesCardView.trailingAnchor, constant: -20),
            caloriesProgressView.bottomAnchor.constraint(equalTo: caloriesCardView.bottomAnchor, constant: -25),
            caloriesProgressView.heightAnchor.constraint(equalToConstant: 8)
        ])
        
        // Set calories progress (68% = 0.68)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
            self?.caloriesProgressView.setProgress(0.68, animated: true)
        }
    }
    
    private func setupDailyMacrosView() {
        // Configure carbs progress
        carbsProgressView.translatesAutoresizingMaskIntoConstraints = false
        carbsProgressView.configure(
            name: "Carbs",
            calories: "55 kcal",
            currentValue: "109",
            targetValue: "198g",
            progress: 0.55,
            color: UIColor(red: 1, green: 0.8, blue: 0.8, alpha: 1) // Light pink
        )
        
        // Configure fat progress
        fatProgressView.translatesAutoresizingMaskIntoConstraints = false
        fatProgressView.configure(
            name: "Fat",
            calories: "26 kcal",
            currentValue: "13.5",
            targetValue: "52g",
            progress: 0.26,
            color: UIColor(red: 1, green: 0.9, blue: 0.6, alpha: 1) // Light yellow
        )
        
        // Configure protein progress
        proteinProgressView.translatesAutoresizingMaskIntoConstraints = false
        proteinProgressView.configure(
            name: "Protein",
            calories: "28 kcal",
            currentValue: "34.2",
            targetValue: "122g",
            progress: 0.28,
            color: UIColor(red: 0.7, green: 0.85, blue: 1, alpha: 1) // Light blue
        )
        
        dailyMacrosCardView.addSubview(carbsProgressView)
        dailyMacrosCardView.addSubview(fatProgressView)
        dailyMacrosCardView.addSubview(proteinProgressView)
        
        NSLayoutConstraint.activate([
            // Carbs
            carbsProgressView.topAnchor.constraint(equalTo: dailyMacrosCardView.topAnchor, constant: 60),
            carbsProgressView.leadingAnchor.constraint(equalTo: dailyMacrosCardView.leadingAnchor, constant: 20),
            carbsProgressView.trailingAnchor.constraint(equalTo: dailyMacrosCardView.trailingAnchor, constant: -20),
            carbsProgressView.heightAnchor.constraint(equalToConstant: 50),
            
            // Fat
            fatProgressView.topAnchor.constraint(equalTo: carbsProgressView.bottomAnchor, constant: 20),
            fatProgressView.leadingAnchor.constraint(equalTo: dailyMacrosCardView.leadingAnchor, constant: 20),
            fatProgressView.trailingAnchor.constraint(equalTo: dailyMacrosCardView.trailingAnchor, constant: -20),
            fatProgressView.heightAnchor.constraint(equalToConstant: 50),
            
            // Protein
            proteinProgressView.topAnchor.constraint(equalTo: fatProgressView.bottomAnchor, constant: 20),
            proteinProgressView.leadingAnchor.constraint(equalTo: dailyMacrosCardView.leadingAnchor, constant: 20),
            proteinProgressView.trailingAnchor.constraint(equalTo: dailyMacrosCardView.trailingAnchor, constant: -20),
            proteinProgressView.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    
    private func setupCompetitionCollectionView() {
        // Register the custom cell
        let nib = UINib(nibName: "TournamentCollectionViewCell", bundle: nil)
        competitionCollectionView.register(nib, forCellWithReuseIdentifier: "TournamentCollectionViewCell")
        
        // Set delegates
        competitionCollectionView.delegate = self
        competitionCollectionView.dataSource = self
        
        // Configure layout for horizontal scrolling
        if let layout = competitionCollectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            layout.scrollDirection = .horizontal
            layout.minimumLineSpacing = 15
            layout.minimumInteritemSpacing = 0
        }
        
        competitionCollectionView.showsHorizontalScrollIndicator = false
        competitionCollectionView.backgroundColor = .clear
    }
    
    private func setupTournamentsViewModel() {
        tournamentsViewModel.onLoadingStateChanged = { [weak self] isLoading in
            // Optionally show/hide loading indicator
            print("Tournaments loading: \(isLoading)")
        }
        
        tournamentsViewModel.onTournamentsLoaded = { [weak self] tournaments in
            print("📱 HomeViewController: Received \(tournaments.count) tournaments")
            self?.tournaments = tournaments
            print("📱 HomeViewController: Set tournaments array to \(self?.tournaments.count ?? 0) items")
            self?.competitionCollectionView.reloadData()
            print("📱 HomeViewController: Collection view reloaded")
            print("✅ Tournaments loaded: \(tournaments.count) tournaments")
        }
        
        tournamentsViewModel.onError = { [weak self] errorMessage in
            print("❌ Failed to load tournaments: \(errorMessage)")
            self?.showEmptyTournaments()
        }
    }
    
    // MARK: - API Methods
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
        competitionCollectionView.reloadData()
    }

}

// MARK: - UICollectionViewDataSource
extension HomeViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        print("📱 numberOfItemsInSection called - tournaments.count = \(tournaments.count)")
        return tournaments.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "TournamentCollectionViewCell", for: indexPath) as! TournamentCollectionViewCell
        
        let tournament = tournaments[indexPath.item]
        print("📱 Configuring cell \(indexPath.item) with tournament: \(tournament.eventName)")
        print("📱 Tournament dates - from: \(tournament.fromDate), to: \(tournament.toDate)")
        print("📱 Formatted date range (single label): '\(tournament.formattedDateRange)'")
        print("📱 Days left calculation: \(tournament.daysLeft)")
        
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
extension HomeViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        // Set the size for each cell
        let height: CGFloat = collectionView.frame.height
        let width: CGFloat = collectionView.bounds.width - 30 // Full width minus padding
        return CGSize(width: width, height: height)
    }
}

// MARK: - UICollectionViewDelegate
extension HomeViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        // Handle cell tap
        print("Competition cell tapped at index: \(indexPath.item)")
    }
}
