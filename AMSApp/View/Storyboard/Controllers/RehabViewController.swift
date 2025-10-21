//
//  RehabViewController.swift
//  AMSApp
//
//  Created by Ifat Zahid  on 16/10/25.
//

import UIKit

class RehabViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var topView: UIView!
    @IBOutlet weak var optionSelectionStackView: UIStackView!
    @IBOutlet weak var trainingButton: UIButton!
    @IBOutlet weak var rehabButton: UIButton!
    @IBOutlet weak var backButton: UIButton!
    
    // MARK: - Properties
    private var customCalendarView: CustomCalendarView!
    private var sessionsForTodayLabel: UILabel!
    private var sessionItems: [SessionItem] = []
    
    // Cell types enum
    enum RehabCellType {
        case rehab
        case careSession
        case therapyTime
    }
    
    // Data model for table rows
    struct RehabRowData {
        let cellType: RehabCellType
        // Add any additional data you need for each cell
    }
    
    // Array to hold the cell configuration
    private var tableData: [RehabRowData] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Setup navigation
        self.navigationController?.navigationBar.isHidden = true
        
        setupTableData()
        setupButtons()
        setupBackButton()
        setupTableView()
        setupCustomCalendar()
    }
    
    // MARK: - Button Setup
    private func setupButtons() {
        // Check if outlets are connected
        guard let trainingBtn = trainingButton, let rehabBtn = rehabButton else {
            print("⚠️ Warning: Button outlets are not connected in storyboard for RehabViewController")
            return
        }
        
        // Set initial selection to Rehab button (blue)
        selectRehabButton()
        
        // Add actions to buttons
        trainingBtn.addTarget(self, action: #selector(trainingButtonTapped), for: .touchUpInside)
        rehabBtn.addTarget(self, action: #selector(rehabButtonTapped), for: .touchUpInside)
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
            // Simply pop to the previous view controller
            navigationController.popViewController(animated: true)
            print("✅ Navigated back to previous view controller")
        } else {
            // If presented modally, dismiss
            dismiss(animated: true, completion: nil)
            print("✅ Dismissed view controller")
        }
    }

    
    @objc private func trainingButtonTapped() {
        // Navigate back to Training View Controller
        navigateToTrainingViewController()
    }
    
    @objc private func rehabButtonTapped() {
        // Already on rehab screen, just update UI
        selectRehabButton()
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
    
    private func navigateToTrainingViewController() {
        // Pop back to My Sessions View Controller or navigate to it
        if let navigationController = self.navigationController {
            // Check if MySessionsViewController is in the navigation stack
            for viewController in navigationController.viewControllers {
                if viewController is MySessionsViewController {
                    navigationController.popToViewController(viewController, animated: true)
                    return
                }
            }
            
            // If not in stack, instantiate new one and push
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            if let mySessionsVC = storyboard.instantiateViewController(withIdentifier: "MySessionsViewController") as? MySessionsViewController {
                navigationController.pushViewController(mySessionsVC, animated: true)
            }
        } else {
            // If no navigation controller, present modally
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            if let mySessionsVC = storyboard.instantiateViewController(withIdentifier: "MySessionsViewController") as? MySessionsViewController {
                mySessionsVC.modalPresentationStyle = .fullScreen
                present(mySessionsVC, animated: true, completion: nil)
            } else {
                print("❌ Failed to instantiate MySessionsViewController")
            }
        }
    }
    
    private func setupTableData() {
        // Configure only 3 cells - one of each type
        tableData = [
            RehabRowData(cellType: .rehab),
            RehabRowData(cellType: .careSession),
            RehabRowData(cellType: .therapyTime)
        ]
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
        // Register all three cell types
        let rehabNib = UINib(nibName: "RehabTableViewCell", bundle: nil)
        tableView.register(rehabNib, forCellReuseIdentifier: "RehabTableViewCell")
        
        let careSessionNib = UINib(nibName: "CareSessionTableViewCell", bundle: nil)
        tableView.register(careSessionNib, forCellReuseIdentifier: "CareSessionTableViewCell")
        
        let therapyTimeNib = UINib(nibName: "TherapyTimeTableViewCell", bundle: nil)
        tableView.register(therapyTimeNib, forCellReuseIdentifier: "TherapyTimeTableViewCell")
        
        // Set table view properties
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
}

// MARK: - Custom Calendar Delegate
extension RehabViewController: CustomCalendarViewDelegate {
    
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
extension RehabViewController: UITableViewDataSource, UITableViewDelegate {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return tableData.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let rowData = tableData[indexPath.row]
        
        switch rowData.cellType {
        case .rehab:
            let cell = tableView.dequeueReusableCell(withIdentifier: "RehabTableViewCell", for: indexPath) as! RehabTableViewCell
            // Configure your RehabTableViewCell here
            // cell.configure(with: yourData)
            return cell
            
        case .careSession:
            let cell = tableView.dequeueReusableCell(withIdentifier: "CareSessionTableViewCell", for: indexPath) as! CareSessionTableViewCell
            // Configure your CareSessionTableViewCell here
            // cell.configure(with: yourData)
            return cell
            
        case .therapyTime:
            let cell = tableView.dequeueReusableCell(withIdentifier: "TherapyTimeTableViewCell", for: indexPath) as! TherapyTimeTableViewCell
            // Configure your TherapyTimeTableViewCell here
            // cell.configure(with: yourData)
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        print("🎯 Rehab session row tapped at index: \(indexPath.row)")
        tableView.deselectRow(at: indexPath, animated: true)
        
        let rowData = tableData[indexPath.row]
        
        switch rowData.cellType {
        case .rehab:
            // First cell - no navigation (or navigate to a different screen if needed)
            print("Rehab cell tapped - no navigation")
            
        case .careSession:
            // Second cell - navigate to TherapyViewController
            print("CareSession cell tapped - navigating to TherapyViewController")
      
            navigateToCarePlanViewController()
            
        case .therapyTime:
            // Third cell - navigate to CarePlanViewController
            print("TherapyTime cell tapped - navigating to CarePlanViewController")
            navigateToTherapyViewController()
        }
    }
    
    private func navigateToTherapyViewController() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let therapyVC = storyboard.instantiateViewController(withIdentifier: "TherapyViewController") as? TherapyViewController {
            
            // Check if we have a navigation controller
            if let navigationController = self.navigationController {
                // Push with navigation controller
                navigationController.pushViewController(therapyVC, animated: true)
            } else {
                // Present modally if no navigation controller
                therapyVC.modalPresentationStyle = .fullScreen
                present(therapyVC, animated: true, completion: nil)
            }
            
            print("✅ Navigating to TherapyViewController from Rehab")
        } else {
            print("❌ Failed to instantiate TherapyViewController")
        }
    }
    
    private func navigateToCarePlanViewController() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let carePlanVC = storyboard.instantiateViewController(withIdentifier: "CarePlanViewController") as? CarePlanViewController {
            
            // Check if we have a navigation controller
            if let navigationController = self.navigationController {
                // Push with navigation controller
                navigationController.pushViewController(carePlanVC, animated: true)
            } else {
                // Present modally if no navigation controller
                carePlanVC.modalPresentationStyle = .fullScreen
                present(carePlanVC, animated: true, completion: nil)
            }
            
            print("✅ Navigating to CarePlanViewController from Rehab")
        } else {
            print("❌ Failed to instantiate CarePlanViewController")
        }
    }
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return 0.01 // remove extra gap after last row; spacing handled by cell insets
    }
    
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        return UIView(frame: .zero)
    }
}

// MARK: - Cell Delegates
// If any of your cells have delegates (RehabTableViewCell, CareSessionTableViewCell, or TherapyTimeTableViewCell),
// implement their delegate methods here

// Example:
// extension RehabViewController: RehabTableViewCellDelegate {
//     func rehabCellDidPerformAction(_ cell: RehabTableViewCell) {
//         // Handle action
//     }
// }

/* 
// MARK: - MySessionTableViewCell Delegate (Unused - Kept for reference)
extension RehabViewController: MySessionTableViewCellDelegate {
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
*/

