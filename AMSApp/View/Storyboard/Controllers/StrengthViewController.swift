//
//  StrengthViewController.swift
//  AMSApp
//
//  Created to display the Strength screen circular progress.
//

import UIKit

class StrengthViewController: UIViewController {
    
    //MARK: IBOutlets
    
    
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var tableViewOutlet: UITableView!
    @IBOutlet weak var exerciseLabel: UILabel!
    @IBOutlet weak var backButton: UIButton!
    
    private let progressContainer = UIView()
    private let progressView = CircularProgressView(frame: .zero)
    private let heartImageView = UIImageView()
    private let percentLabel = UILabel()
    private let subtitleLabel = UILabel()
    
    // Data source for table view
    private var exercises: [CarePlanExercise] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupBackButton()
        setupUI()
        setupTableView()
        loadExerciseData()
    }
    
    // MARK: - Back Button Setup
    private func setupBackButton() {
        // Enable user interaction
        backButton.isUserInteractionEnabled = true
        
        // Add action to back button
        backButton.addTarget(self, action: #selector(backButtonTapped), for: .touchUpInside)
    }
    
    @objc private func backButtonTapped() {
        print("⬅️ Back button tapped in StrengthViewController!")
        
        // Check if we're in a navigation controller
        if let navigationController = self.navigationController {
            // Simply pop to the previous view controller
            navigationController.popViewController(animated: true)
            print("✅ Navigated back to previous view controller")
        } else {
            // If presented modally, dismiss
            dismiss(animated: true, completion: nil)
            print("✅ Dismissed view controller")
        }
    }
    
    private func setupUI() {
        containerView.backgroundColor = .white
        
        // Container to keep constraints simple
        progressContainer.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(progressContainer)
        
        NSLayoutConstraint.activate([
            progressContainer.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            progressContainer.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 20),
            progressContainer.widthAnchor.constraint(equalToConstant: 260),
            progressContainer.heightAnchor.constraint(equalToConstant: 260)
        ])
        
        // Configure circular progress view
        progressView.translatesAutoresizingMaskIntoConstraints = false
        progressView.lineWidth = 16
        progressView.gapAngle = .pi / 3 // 60° gap like reference
        progressView.startAngleOffset = .pi // Rotate 180° to move gap to bottom (6 o'clock position)
        if let green = UIColor(hex: "#3ECC7E") {
            progressView.progressColor = green
        }
        progressView.trackColor = UIColor(hex: "#E9E9E9") ?? UIColor(white: 0.92, alpha: 1)
        progressContainer.addSubview(progressView)
        
        NSLayoutConstraint.activate([
            progressView.leadingAnchor.constraint(equalTo: progressContainer.leadingAnchor),
            progressView.trailingAnchor.constraint(equalTo: progressContainer.trailingAnchor),
            progressView.topAnchor.constraint(equalTo: progressContainer.topAnchor),
            progressView.bottomAnchor.constraint(equalTo: progressContainer.bottomAnchor)
        ])
        
        // Heart image above percentage
        heartImageView.translatesAutoresizingMaskIntoConstraints = false
        heartImageView.image = UIImage(named: "heart")
        heartImageView.contentMode = .scaleAspectFit
        progressContainer.addSubview(heartImageView)
        
        // Percentage label (center)
        percentLabel.translatesAutoresizingMaskIntoConstraints = false
        percentLabel.text = "60%"
        percentLabel.textAlignment = .center
        percentLabel.textColor = .black
        percentLabel.font = UIFont.systemFont(ofSize: 56, weight: .bold)
        progressContainer.addSubview(percentLabel)

        // Subtitle label
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.text = "Sessional Intensity"
        subtitleLabel.textAlignment = .center
        subtitleLabel.textColor = .black
        subtitleLabel.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        progressContainer.addSubview(subtitleLabel)

        NSLayoutConstraint.activate([
            // Heart icon above percentage
            heartImageView.centerXAnchor.constraint(equalTo: progressContainer.centerXAnchor),
            heartImageView.centerYAnchor.constraint(equalTo: progressContainer.centerYAnchor, constant: -35),
            heartImageView.widthAnchor.constraint(equalToConstant: 24),
            heartImageView.heightAnchor.constraint(equalToConstant: 24),
            
            // Percentage label in center
            percentLabel.centerXAnchor.constraint(equalTo: progressContainer.centerXAnchor),
            percentLabel.centerYAnchor.constraint(equalTo: progressContainer.centerYAnchor),
            
            // Subtitle below percentage
            subtitleLabel.centerXAnchor.constraint(equalTo: progressContainer.centerXAnchor),
            subtitleLabel.topAnchor.constraint(equalTo: percentLabel.bottomAnchor, constant: 8)
        ])
        
        // Set an example progress (60%) to match the design screenshot
        progressView.setProgress(0.6, animated: false)
    }
    
    // MARK: - Table View Setup
    private func setupTableView() {
        tableViewOutlet.delegate = self
        tableViewOutlet.dataSource = self
        
        // Register the custom cell
        let nib = UINib(nibName: "CarePlanTableViewCell", bundle: nil)
        tableViewOutlet.register(nib, forCellReuseIdentifier: "CarePlanTableViewCell")
        
        tableViewOutlet.separatorStyle = .none
        tableViewOutlet.backgroundColor = .white
        tableViewOutlet.showsVerticalScrollIndicator = false
    }
    
    // MARK: - Load Exercise Data
    private func loadExerciseData() {
        // Creating 10 sample exercises as per requirement
        exercises = [
            CarePlanExercise(
                title: "Bench Press",
                set1: ExerciseSet(title: "Set 1", value: "12 reps x 60 kg"),
                set2: ExerciseSet(title: "Set 2", value: "10 reps x 65 kg"),
                set3: ExerciseSet(title: "Set 3", value: "8 reps x 70 kg"),
                set4: ExerciseSet(title: "Set 4", value: "6 reps x 75 kg")
            ),
            CarePlanExercise(
                title: "Squat",
                set1: ExerciseSet(title: "Set 1", value: "15 reps x 80 kg"),
                set2: ExerciseSet(title: "Set 2", value: "12 reps x 90 kg"),
                set3: ExerciseSet(title: "Set 3", value: "10 reps x 100 kg"),
                set4: ExerciseSet(title: "Set 4", value: "8 reps x 110 kg")
            ),
            CarePlanExercise(
                title: "Deadlift",
                set1: ExerciseSet(title: "Set 1", value: "10 reps x 100 kg"),
                set2: ExerciseSet(title: "Set 2", value: "8 reps x 120 kg"),
                set3: ExerciseSet(title: "Set 3", value: "6 reps x 140 kg"),
                set4: ExerciseSet(title: "Set 4", value: "4 reps x 160 kg")
            ),
            CarePlanExercise(
                title: "Shoulder Press",
                set1: ExerciseSet(title: "Set 1", value: "12 reps x 40 kg"),
                set2: ExerciseSet(title: "Set 2", value: "10 reps x 45 kg"),
                set3: ExerciseSet(title: "Set 3", value: "8 reps x 50 kg"),
                set4: ExerciseSet(title: "Set 4", value: "6 reps x 55 kg")
            ),
            CarePlanExercise(
                title: "Barbell Row",
                set1: ExerciseSet(title: "Set 1", value: "12 reps x 50 kg"),
                set2: ExerciseSet(title: "Set 2", value: "10 reps x 60 kg"),
                set3: ExerciseSet(title: "Set 3", value: "8 reps x 70 kg"),
                set4: ExerciseSet(title: "Set 4", value: "6 reps x 80 kg")
            ),
            CarePlanExercise(
                title: "Pull-ups",
                set1: ExerciseSet(title: "Set 1", value: "10 reps"),
                set2: ExerciseSet(title: "Set 2", value: "8 reps"),
                set3: ExerciseSet(title: "Set 3", value: "6 reps"),
                set4: ExerciseSet(title: "Set 4", value: "5 reps")
            ),
            CarePlanExercise(
                title: "Leg Press",
                set1: ExerciseSet(title: "Set 1", value: "15 reps x 120 kg"),
                set2: ExerciseSet(title: "Set 2", value: "12 reps x 140 kg"),
                set3: ExerciseSet(title: "Set 3", value: "10 reps x 160 kg"),
                set4: ExerciseSet(title: "Set 4", value: "8 reps x 180 kg")
            ),
            CarePlanExercise(
                title: "Bicep Curl",
                set1: ExerciseSet(title: "Set 1", value: "12 reps x 15 kg"),
                set2: ExerciseSet(title: "Set 2", value: "10 reps x 17.5 kg"),
                set3: ExerciseSet(title: "Set 3", value: "8 reps x 20 kg"),
                set4: ExerciseSet(title: "Set 4", value: "6 reps x 22.5 kg")
            ),
            CarePlanExercise(
                title: "Tricep Extension",
                set1: ExerciseSet(title: "Set 1", value: "12 reps x 30 kg"),
                set2: ExerciseSet(title: "Set 2", value: "10 reps x 35 kg"),
                set3: ExerciseSet(title: "Set 3", value: "8 reps x 40 kg"),
                set4: ExerciseSet(title: "Set 4", value: "6 reps x 45 kg")
            ),
            CarePlanExercise(
                title: "Lat Pulldown",
                set1: ExerciseSet(title: "Set 1", value: "12 reps x 50 kg"),
                set2: ExerciseSet(title: "Set 2", value: "10 reps x 55 kg"),
                set3: ExerciseSet(title: "Set 3", value: "8 reps x 60 kg"),
                set4: ExerciseSet(title: "Set 4", value: "6 reps x 65 kg")
            )
        ]
        
        tableViewOutlet.reloadData()
    }
}

// MARK: - UITableViewDataSource
extension StrengthViewController: UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return exercises.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "CarePlanTableViewCell", for: indexPath) as? CarePlanTableViewCell else {
            return UITableViewCell()
        }
        
//        let exercise = exercises[indexPath.row]
//        cell.configure(with: exercise)
        
        return cell
    }
}

// MARK: - UITableViewDelegate
extension StrengthViewController: UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        return 120
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        // Handle cell selection if needed
        let exercise = exercises[indexPath.row]
        print("Selected exercise: \(exercise.title)")
    }
}


