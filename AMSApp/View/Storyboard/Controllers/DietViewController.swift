//
//  DietViewController.swift
//  AMSApp
//
//  Created by Ifat Zahid  on 07/10/25.
//

import UIKit

class DietViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var monthLabel: UILabel! // Keep this to avoid storyboard connection crash
    
    @IBOutlet weak var titleLabel: UILabel!
    // MARK: - Properties
    private var dietItems: [DietItem] = []
    private var customCalendarView: CustomCalendarView!
    private var dietForTodayLabel: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Setup navigation title
        self.title = "My Diet"
        self.navigationController?.navigationBar.prefersLargeTitles = false
        self.navigationController?.navigationBar.isHidden = false
        self.navigationController?.navigationBar.backgroundColor = .white
        self.navigationController?.navigationBar.tintColor = .black
        
        setupData()
        setupTableView()
        setupCustomCalendar()
        
        // Hide the storyboard monthLabel since we use the one in CustomCalendarView
        monthLabel?.isHidden = true
    }
    
    private func setupData() {
        dietItems = [
            DietItem(
                mealType: "WAKE UP",
                calories: "1/10 Kcal",
                foodName: "Jeera, ajwain and saunf water",
                portion: "1 cup-150ml/1 Kcal, 0.11 gms Protein",
                imageName: "jeera_water", // Add your image to Assets
                isVegetarian: true
            ),
            DietItem(
                mealType: "BEFORE BREAKFAST",
                calories: "1/10 Kcal",
                foodName: "Soaked 6 almonds + 2 Walnuts",
                portion: "1 portion/ 82 Kcal, 2.5 gms Protein",
                imageName: "almonds_walnuts",
                isVegetarian: true
            ),
            DietItem(
                mealType: "BREAKFAST",
                calories: "1/10 Kcal",
                foodName: "Soaked 6 almonds + 2 Walnuts",
                portion: "1 portion/ 82 Kcal, 2.5 gms Protein",
                imageName: "almonds_walnuts",
                isVegetarian: true
            ),
            DietItem(
                mealType: "SNACK",
                calories: "1/10 Kcal",
                foodName: "Red Apple (Medium)",
                portion: "1pc/92 Kcal, 0.41gms Protein",
                imageName: "red_apple",
                isVegetarian: true
            )
        ]
    }
    
    private func setupTableView() {
        let nib = UINib(nibName: "DietableViewCell", bundle: nil)
        tableView.register(nib, forCellReuseIdentifier: "DietableViewCell")
        tableView.dataSource = self
        tableView.delegate = self
        tableView.separatorStyle = .none
        tableView.backgroundColor = .systemGroupedBackground
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 181
        // Content inset will be set in setupCustomCalendar to account for calendar
    }
    
    private func setupCustomCalendar() {
        // Create custom calendar view
        customCalendarView = CustomCalendarView()
        customCalendarView.translatesAutoresizingMaskIntoConstraints = false
        customCalendarView.delegate = self
        
        // Add to view hierarchy - insert at the top of the view
        view.insertSubview(customCalendarView, at: 0)
        
        // Set initial date to today
        let today = Date()
        customCalendarView.setSelectedDate(today)
        
        // Perfect constraints matching your design exactly
        NSLayoutConstraint.activate([
            // Calendar constraints - positioned below navigation bar
            customCalendarView.topAnchor.constraint(equalTo: titleLabel.topAnchor, constant: 30),
            customCalendarView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            customCalendarView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            customCalendarView.heightAnchor.constraint(equalToConstant: 95) // More compact calendar
        ])
        
        // Setup "Diet for Today" label
        setupDietForTodayLabel()
        
        // Table view constraints are now handled by storyboard
        // Just set content insets for proper spacing
        tableView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 20, right: 0)
        tableView.scrollIndicatorInsets = tableView.contentInset
    }
    
    private func setupDietForTodayLabel() {
        // Create the label programmatically
        dietForTodayLabel = UILabel()
        dietForTodayLabel.text = "Diet for Today"
        dietForTodayLabel.font = UIFont.systemFont(ofSize: 12, weight: .bold)
        dietForTodayLabel.textColor = .black
        dietForTodayLabel.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(dietForTodayLabel)
        
        NSLayoutConstraint.activate([
            dietForTodayLabel.topAnchor.constraint(equalTo: customCalendarView.bottomAnchor, constant: 32), // More spacing from calendar
            dietForTodayLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            dietForTodayLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            dietForTodayLabel.heightAnchor.constraint(equalToConstant: 24)
        ])
    }
}

// MARK: - Custom Calendar Delegate
extension DietViewController: CustomCalendarViewDelegate {
    
    func calendarView(_ calendarView: CustomCalendarView, didSelectDate date: Date) {
        print("Selected date: \(date)")
        
        // Update diet items based on selected date (you can implement date-specific data here)
        updateDietItemsForSelectedDate(date)
        
        // Reload table data for selected date
        tableView.reloadData()
        
        // Add haptic feedback for better UX
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
    }
    
    func calendarView(_ calendarView: CustomCalendarView, didChangeMonth month: Date) {
        // Month label is updated automatically in CustomCalendarView
    }
    
    private func updateDietItemsForSelectedDate(_ date: Date) {
        // This method can be used to load different diet items based on the selected date
        // For now, we'll keep the same items, but you can implement date-specific logic here
        
        let calendar = Calendar.current
        let dayOfWeek = calendar.component(.weekday, from: date)
        
        // You can customize diet items based on the day of the week or specific dates
        // Example: Different meals for weekends vs weekdays
        if dayOfWeek == 1 || dayOfWeek == 7 { // Sunday or Saturday
            // Weekend diet items
            print("Weekend diet plan for \(date)")
        } else {
            // Weekday diet items
            print("Weekday diet plan for \(date)")
        }
    }
}

// MARK: - TableView DataSource & Delegate
extension DietViewController: UITableViewDataSource, UITableViewDelegate {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return dietItems.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "DietableViewCell", for: indexPath) as! DietableViewCell
        cell.configure(with: dietItems[indexPath.row])
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 181 // Original cell height
    }
    
    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        return 181
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        print("Selected: \(dietItems[indexPath.row].foodName)")
    }
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return 16 // Match design spacing between cells exactly
    }
    
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        return UIView() // Empty footer view for spacing
    }
}
