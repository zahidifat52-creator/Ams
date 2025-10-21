//
//  MySessionsViewController.swift
//  AMSApp
//
//  Created by Ifat Zahid on 14/10/25.
//

import UIKit

class MySessionsViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var topView: UIView!
    @IBOutlet weak var optionSelectionStackView: UIStackView!
    @IBOutlet weak var trainingLabel: UILabel!
    @IBOutlet weak var trainingButton: UIButton!
    @IBOutlet weak var rehabButton: UIButton!
    @IBOutlet weak var backButton: UIButton!
    
    
    // MARK: - Properties
    private var customCalendarView: CustomCalendarView!
    private var sessionsForTodayLabel: UILabel!
    private var sessionItems: [SessionItem] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Setup navigation
        self.navigationController?.navigationBar.isHidden = true
        
//        setupData()
        setupBackButton()
        setupButtons()
        setupTableView()
        setupCustomCalendar()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        // Reset to Training button selection whenever view appears
        // This ensures that when navigating back from Rehab, Training is selected
        selectTrainingButton()
        loadTrainingData()
    }
    
    // MARK: - Back Button Setup
    private func setupBackButton() {
       
        // Enable user interaction
        backButton.isUserInteractionEnabled = true
        
        // Add action to back button
        backButton.addTarget(self, action: #selector(backButtonTapped), for: .touchUpInside)
       
    }
    
    @objc private func backButtonTapped() {
        print("⬅️ Back button tapped!")
        
        // Check if we're in a navigation controller
        if let navigationController = self.navigationController {
            // Try to find HomeViewController in the navigation stack
            for viewController in navigationController.viewControllers {
                if viewController is HomeViewController {
                    navigationController.popToViewController(viewController, animated: true)
                    print("✅ Navigated back to HomeViewController")
                    return
                }
            }
            
            // If HomeViewController not found, pop to root
            navigationController.popToRootViewController(animated: true)
            print("✅ Navigated back to root view controller")
        } else {
            // If presented modally, dismiss
            dismiss(animated: true, completion: nil)
            print("✅ Dismissed view controller")
        }
    }
    
    // MARK: - Button Setup
    private func setupButtons() {
        // Check if outlets are connected
        guard let trainingBtn = trainingButton, let rehabBtn = rehabButton else {
            print("⚠️ Warning: Button outlets are not connected in storyboard for MySessionsViewController")
            print("trainingButton: \(String(describing: trainingButton))")
            print("rehabButton: \(String(describing: rehabButton))")
            return
        }
        
        print("✅ Button outlets connected successfully")
        
        // Enable user interaction
        trainingBtn.isUserInteractionEnabled = true
        rehabBtn.isUserInteractionEnabled = true
        
        // Set initial selection to Training button (blue)
        selectTrainingButton()
        
        // Add actions to buttons
        trainingBtn.addTarget(self, action: #selector(trainingButtonTapped), for: .touchUpInside)
        rehabBtn.addTarget(self, action: #selector(rehabButtonTapped), for: .touchUpInside)
        
        print("✅ Button actions configured")
    }
    
    @objc private func trainingButtonTapped() {
        print("🔵 Training button tapped!")
        // Switch to training content
        selectTrainingButton()
        loadTrainingData()
    }
    
    @objc private func rehabButtonTapped() {
        print("🔵 Rehab button tapped!")
        // Switch to rehab content
        selectRehabButton()
        loadRehabData()
        navigateToRehyabViewController()
        
        
    }
    
    private func selectTrainingButton() {
        // Check if outlets are connected
        guard let trainingBtn = trainingButton, let rehabBtn = rehabButton else {
            print("⚠️ Warning: Button outlets are not connected in storyboard")
            return
        }
        
        // Training button - selected state (blue #5494EB)
        trainingBtn.backgroundColor = UIColor(hex: "#5494EB")
        trainingBtn.setTitleColor(.white, for: .normal)
        trainingBtn.layer.borderWidth = 0
        
        // Rehab button - unselected state (gray)
        rehabBtn.backgroundColor = .clear
        rehabBtn.setTitleColor(UIColor(red: 0.557, green: 0.557, blue: 0.557, alpha: 1.0), for: .normal)
        rehabBtn.layer.borderWidth = 1
        rehabBtn.layer.borderColor = UIColor.systemGray.cgColor
    }
    
    private func selectRehabButton() {
        // Check if outlets are connected
        guard let trainingBtn = trainingButton, let rehabBtn = rehabButton else {
            print("⚠️ Warning: Button outlets are not connected in storyboard")
            return
        }
        
        // Rehab button - selected state (blue #5494EB)
        rehabBtn.backgroundColor = UIColor(hex: "#5494EB")
        rehabBtn.setTitleColor(.white, for: .normal)
        rehabBtn.layer.borderWidth = 0
        
        // Training button - unselected state (gray)
        trainingBtn.backgroundColor = .clear
        trainingBtn.setTitleColor(UIColor(red: 0.557, green: 0.557, blue: 0.557, alpha: 1.0), for: .normal)
        trainingBtn.layer.borderWidth = 1
        trainingBtn.layer.borderColor = UIColor.systemGray.cgColor
    }
    
    private func loadTrainingData() {
        // Load training sessions data
        print("📊 Loading Training sessions...")
        // Show label for training
        trainingLabel?.isHidden = false
        trainingLabel?.text = "Training Objective: Hypertrophy"
        
        // Reload table with training data
        // sessionItems = fetchTrainingSessionsFromAPI()
        tableView.reloadData()
    }
    
    private func loadRehabData() {
        // Load rehab sessions data
        print("📊 Loading Rehab sessions...")
        // Hide label for rehab
        trainingLabel?.isHidden = true
        
        // Reload table with rehab data
        // sessionItems = fetchRehabSessionsFromAPI()
        tableView.reloadData()
    }
    
    private func setupData() {
        // Sample session data - replace with actual API data
        sessionItems = [
            SessionItem(
                sessionType: "Training",
                title: "Morning Workout",
                time: "8:00 AM - 9:30 AM",
                duration: "1h 30m",
                status: "Upcoming"
            ),
            SessionItem(
                sessionType: "Rehab",
                title: "Physical Therapy",
                time: "2:00 PM - 3:00 PM",
                duration: "1h",
                status: "Completed"
            )
        ]
    }
    
    private func setupTableView() {
        let nib = UINib(nibName: "MySessionTableViewCell", bundle: nil)
        tableView.register(nib, forCellReuseIdentifier: "MySessionTableViewCell")
        tableView.dataSource = self
        tableView.delegate = self
        tableView.separatorStyle = .none
        tableView.backgroundColor = .clear
        tableView.contentInsetAdjustmentBehavior = .never
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 187
    }
    
    private func setupCustomCalendar() {
        // Get the table header view
        guard let headerView = topView else { return }
        
        // Create custom calendar view
        customCalendarView = CustomCalendarView()
        customCalendarView.translatesAutoresizingMaskIntoConstraints = false
        customCalendarView.delegate = self
        
        // Add calendar to the header view
        headerView.addSubview(customCalendarView)
        
        // Set initial date to today
        let today = Date()
        customCalendarView.setSelectedDate(today)
        
        // Find the stackView in the header (it's the first subview)
        if let stackView = headerView.subviews.first as? UIStackView {
            // Calendar constraints - positioned below the stackView
            NSLayoutConstraint.activate([
                customCalendarView.topAnchor.constraint(equalTo: stackView.bottomAnchor, constant: 24),
                customCalendarView.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 16),
                customCalendarView.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -16),
                customCalendarView.heightAnchor.constraint(equalToConstant: 95)
            ])
        }
        
        // Setup "Sessions for Today" label
//        setupSessionsForTodayLabel(in: headerView)
        
        // Update header view height to accommodate calendar and label
//        var frame = headerView.frame
//        frame.size.height = 210  // stackView (48) + spacing (24) + calendar (95) + spacing (24) + label (24) + bottom spacing (8)
//        headerView.frame = frame
//        tableView.tableHeaderView = headerView
//        
//        // Force layout update
//        tableView.tableHeaderView = tableView.tableHeaderView
        
        // Set content insets for proper spacing
        tableView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 24, right: 0)
        tableView.scrollIndicatorInsets = tableView.contentInset
    }
    
    private func setupSessionsForTodayLabel(in headerView: UIView) {
        // Create the label programmatically
        sessionsForTodayLabel = UILabel()
        sessionsForTodayLabel.text = "Sessions for Today"
        sessionsForTodayLabel.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        sessionsForTodayLabel.textColor = .black
        sessionsForTodayLabel.translatesAutoresizingMaskIntoConstraints = false
        
        headerView.addSubview(sessionsForTodayLabel)
        
        NSLayoutConstraint.activate([
            sessionsForTodayLabel.topAnchor.constraint(equalTo: customCalendarView.bottomAnchor, constant: 16),
            sessionsForTodayLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 16),
            sessionsForTodayLabel.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -16),
            sessionsForTodayLabel.heightAnchor.constraint(equalToConstant: 24)
        ])
    }
    
    private func navigateToRehyabViewController() {
        // Pop back to My Sessions View Controller or navigate to it
        if let navigationController = self.navigationController {
            // Check if MySessionsViewController is in the navigation stack
            for viewController in navigationController.viewControllers {
                if viewController is RehabViewController {
                    navigationController.popToViewController(viewController, animated: true)
                    return
                }
            }
            
            // If not in stack, instantiate new one and push
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            if let mySessionsVC = storyboard.instantiateViewController(withIdentifier: "RehabViewController") as? RehabViewController {
                navigationController.pushViewController(mySessionsVC, animated: true)
            }
        } else {
            // If no navigation controller, present modally
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            if let mySessionsVC = storyboard.instantiateViewController(withIdentifier: "RehabViewController") as? RehabViewController {
                mySessionsVC.modalPresentationStyle = .fullScreen
                present(mySessionsVC, animated: true, completion: nil)
            } else {
                print("❌ Failed to instantiate RehabViewController")
            }
        }
    }
    
    
}

// MARK: - Custom Calendar Delegate
extension MySessionsViewController: CustomCalendarViewDelegate {
    
    func calendarView(_ calendarView: CustomCalendarView, didSelectDate date: Date) {
        print("Selected date: \(date)")
        
        // Update session items based on selected date
        updateSessionsForSelectedDate(date)
        
        // Reload table data for selected date
        tableView.reloadData()
        
        // Add haptic feedback for better UX
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
    }
    
    func calendarView(_ calendarView: CustomCalendarView, didChangeMonth month: Date) {
        // Month label is updated automatically in CustomCalendarView
    }
    
    private func updateSessionsForSelectedDate(_ date: Date) {
        // This method can be used to load different sessions based on the selected date
        // For now, we'll keep the same items, but you can implement date-specific logic here
        
        let calendar = Calendar.current
        let dayOfWeek = calendar.component(.weekday, from: date)
        
        // You can customize session items based on the day of the week or specific dates
        // Example: Different sessions for weekends vs weekdays
        if dayOfWeek == 1 || dayOfWeek == 7 { // Sunday or Saturday
            print("Weekend sessions for \(date)")
        } else {
            print("Weekday sessions for \(date)")
        }
    }
}

// MARK: - TableView DataSource & Delegate
extension MySessionsViewController: UITableViewDataSource, UITableViewDelegate {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 10
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "MySessionTableViewCell", for: indexPath) as! MySessionTableViewCell
        // Configure cell with session data
        // cell.configure(with: sessionItems[indexPath.row])
        cell.delegate = self
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        print("🎯 Session row tapped at index: \(indexPath.row)")
        tableView.deselectRow(at: indexPath, animated: true)
        
        // Navigate to StrengthViewController
        navigateToStrengthViewController()
    }
    
    private func navigateToStrengthViewController() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let strengthVC = storyboard.instantiateViewController(withIdentifier: "StrengthViewController") as? StrengthViewController {
            
            // Check if we have a navigation controller
            if let navigationController = self.navigationController {
                // Push with navigation controller
                navigationController.pushViewController(strengthVC, animated: true)
            } else {
                // Present modally if no navigation controller
                strengthVC.modalPresentationStyle = .fullScreen
                present(strengthVC, animated: true, completion: nil)
            }
            
            print("✅ Navigating to StrengthViewController")
        } else {
            print("❌ Failed to instantiate StrengthViewController")
        }
    }
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return 0.01 // remove extra gap after last row; spacing handled by cell insets
    }
    
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        return UIView(frame: .zero)
    }
}

// MARK: - MySessionTableViewCell Delegate
extension MySessionsViewController: MySessionTableViewCellDelegate {
    func mySessionCellDidTapEnterButton(_ cell: MySessionTableViewCell) {
        print("🎯 Enter button tapped in session cell")
        presentExertionViewController()
    }
    
    private func presentExertionViewController() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let exertionVC = storyboard.instantiateViewController(withIdentifier: "ExertionViewController") as? ExertionViewController {
            
            // Present as a sheet (modal)
            if #available(iOS 15.0, *) {
                if let sheet = exertionVC.sheetPresentationController {
                    sheet.detents = [.medium(), .large()]
                    sheet.prefersGrabberVisible = true
                    if #available(iOS 15.0, *) {
                        sheet.preferredCornerRadius = 20
                    } else {
                        // Fallback on earlier versions
                    }
                }
            } else {
                // Fallback on earlier versions
            }
            
            present(exertionVC, animated: true, completion: nil)
        } else {
            print("❌ Failed to instantiate ExertionViewController")
        }
    }
}

// MARK: - Session Item Model
struct SessionItem {
    let sessionType: String  // "Training" or "Rehab"
    let title: String
    let time: String
    let duration: String
    let status: String  // "Upcoming", "Completed", "Cancelled"
}

