//
//  CustomCalendarView.swift
//  AMSApp
//
//  Created by Assistant on 08/10/25.
//

import UIKit

protocol CustomCalendarViewDelegate: AnyObject {
    func calendarView(_ calendarView: CustomCalendarView, didSelectDate date: Date)
    func calendarView(_ calendarView: CustomCalendarView, didChangeMonth month: Date)
}

class CustomCalendarView: UIView {
    
    // MARK: - Properties
    weak var delegate: CustomCalendarViewDelegate?
    
    private var currentDate = Date()
    private var selectedDate = Date()
    
    // MARK: - UI Components
    private let containerView = UIView()
    private let monthLabel = UILabel()
    private let leftArrowButton = UIButton()
    private let rightArrowButton = UIButton()
    private let weekdaysStackView = UIStackView()
    private var weekdayLabels: [UILabel] = []
    private let datesStackView = UIStackView()
    private var dateButtons: [UIButton] = []
    private let selectionView = UIView() // single combined pill highlight
    private let weekdayHighlightView = UIView() // deprecated, kept for safety
    private let dateHighlightView = UIView() // deprecated, kept for safety
    private var selectionCenterXConstraint: NSLayoutConstraint?
    private var weekdayHighlightCenterY: NSLayoutConstraint?
    private var dateHighlightCenterY: NSLayoutConstraint?
    private var currentWeekStart: Date = Date()
    
    // MARK: - Initialization
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    // MARK: - Setup
    private func setupUI() {
        backgroundColor = .clear
        
        setupMonthHeader()
        setupContainerView()
        setupWeekdays()
        setupDates()
        setupConstraints()
        setupSelectionView()
        
        updateDisplay()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        // Make the selection view a true capsule regardless of height changes
        selectionView.layer.cornerRadius = 16
    }
    
    private func setupContainerView() {
        containerView.backgroundColor = .systemGroupedBackground
        containerView.layer.cornerRadius = 12
        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOffset = CGSize(width: 0, height: 1)
        containerView.layer.shadowOpacity = 0.05
        containerView.layer.shadowRadius = 4
        
        addSubview(containerView)
    }
    
    private func setupMonthHeader() {
        // Set current month and year
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        monthLabel.text = formatter.string(from: Date())
        monthLabel.font = UIFont.systemFont(ofSize: 12, weight: .bold)
        monthLabel.textColor = .black
        monthLabel.textAlignment = .left
        
        // Left arrow button - using system chevron
        leftArrowButton.setImage(UIImage(systemName: "chevron.left"), for: .normal)
        leftArrowButton.tintColor = .darkGray
        leftArrowButton.backgroundColor = UIColor(red: 0.95, green: 0.95, blue: 0.95, alpha: 1.0)
        leftArrowButton.layer.cornerRadius = 15
        leftArrowButton.layer.masksToBounds = true
        leftArrowButton.addTarget(self, action: #selector(previousWeek), for: .touchUpInside)
        
        // Right arrow button - using system chevron
        rightArrowButton.setImage(UIImage(systemName: "chevron.right"), for: .normal)
        rightArrowButton.tintColor = .darkGray
        rightArrowButton.backgroundColor = UIColor(red: 0.95, green: 0.95, blue: 0.95, alpha: 1.0)
        rightArrowButton.layer.cornerRadius = 15
        rightArrowButton.layer.masksToBounds = true
        rightArrowButton.addTarget(self, action: #selector(nextWeek), for: .touchUpInside)
        
        addSubview(monthLabel)
        addSubview(leftArrowButton)
        addSubview(rightArrowButton)
    }
    
    private func setupWeekdays() {
        weekdaysStackView.axis = .horizontal
        weekdaysStackView.distribution = .fillEqually
        weekdaysStackView.spacing = 0
        
        let weekdays = ["S", "M", "T", "W", "T", "F", "S"]
        weekdayLabels.removeAll()
        for weekday in weekdays {
            let label = UILabel()
            label.text = weekday
            label.font = UIFont.systemFont(ofSize: 14, weight: .medium)
            label.textColor = .systemGray2
            label.textAlignment = .center
            label.layer.cornerRadius = 12
            label.clipsToBounds = true
            weekdayLabels.append(label)
            weekdaysStackView.addArrangedSubview(label)
        }
        
        containerView.addSubview(weekdaysStackView)
    }
    
    private func setupDates() {
        datesStackView.axis = .horizontal
        datesStackView.distribution = .fillEqually
        datesStackView.spacing = 0
        
        containerView.addSubview(datesStackView)
    }

    private func setupSelectionView() {
        // Single pill spanning weekday row to date row
        selectionView.backgroundColor = UIColor(red: 0.0, green: 0.48, blue: 1.0, alpha: 1.0) // System blue color
        selectionView.translatesAutoresizingMaskIntoConstraints = false
        containerView.insertSubview(selectionView, at: 0)
        NSLayoutConstraint.activate([
            selectionView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 8),
            selectionView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -8)
        ])
        selectionView.widthAnchor.constraint(equalTo: weekdaysStackView.widthAnchor, multiplier: (1.0/7.0), constant: -8).isActive = true
        if let first = weekdayLabels.first {
            selectionCenterXConstraint = selectionView.centerXAnchor.constraint(equalTo: first.centerXAnchor)
            selectionCenterXConstraint?.isActive = true
        }
        // Hide deprecated individual highlights if they exist
        weekdayHighlightView.isHidden = true
        dateHighlightView.isHidden = true
    }
    
    private func setupConstraints() {
        containerView.translatesAutoresizingMaskIntoConstraints = false
        monthLabel.translatesAutoresizingMaskIntoConstraints = false
        leftArrowButton.translatesAutoresizingMaskIntoConstraints = false
        rightArrowButton.translatesAutoresizingMaskIntoConstraints = false
        weekdaysStackView.translatesAutoresizingMaskIntoConstraints = false
        datesStackView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            // Month header - positioned at the top, outside container
            monthLabel.topAnchor.constraint(equalTo: topAnchor),
            monthLabel.leadingAnchor.constraint(equalTo: leadingAnchor),
            monthLabel.heightAnchor.constraint(equalToConstant: 22),
            
            // Arrow buttons - positioned to the right of month label, aligned horizontally
            leftArrowButton.centerYAnchor.constraint(equalTo: monthLabel.centerYAnchor),
            leftArrowButton.trailingAnchor.constraint(equalTo: rightArrowButton.leadingAnchor, constant: -8),
            leftArrowButton.widthAnchor.constraint(equalToConstant: 30),
            leftArrowButton.heightAnchor.constraint(equalToConstant: 30),
            
            rightArrowButton.centerYAnchor.constraint(equalTo: monthLabel.centerYAnchor),
            rightArrowButton.trailingAnchor.constraint(equalTo: trailingAnchor),
            rightArrowButton.widthAnchor.constraint(equalToConstant: 30),
            rightArrowButton.heightAnchor.constraint(equalToConstant: 30),
            
            // Container view - positioned below month header
            containerView.topAnchor.constraint(equalTo: monthLabel.bottomAnchor, constant: 16),
            containerView.leadingAnchor.constraint(equalTo: leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: trailingAnchor),
            containerView.heightAnchor.constraint(equalToConstant: 80),
            
            // Weekdays - inside container
            weekdaysStackView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            weekdaysStackView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            weekdaysStackView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            weekdaysStackView.heightAnchor.constraint(equalToConstant: 34),
            
            // Dates - inside container
            datesStackView.topAnchor.constraint(equalTo: weekdaysStackView.bottomAnchor, constant: 4),
            datesStackView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            datesStackView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            datesStackView.heightAnchor.constraint(equalToConstant: 44),
            datesStackView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -12)
        ])
        
        //weekdaysStackView.backgroundColor = .yellow
        //datesStackView.backgroundColor = .red
        //containerView.backgroundColor = .green
    }
    
    // MARK: - Actions
    @objc private func previousWeek() {
        let calendar = Calendar.current
        currentDate = calendar.date(byAdding: .weekOfYear, value: -1, to: currentDate) ?? currentDate
        updateDisplay()
        delegate?.calendarView(self, didChangeMonth: currentDate)
    }
    
    @objc private func nextWeek() {
        let calendar = Calendar.current
        currentDate = calendar.date(byAdding: .weekOfYear, value: 1, to: currentDate) ?? currentDate
        updateDisplay()
        delegate?.calendarView(self, didChangeMonth: currentDate)
    }
    
    // MARK: - Display Update
    private func updateDisplay() {
        updateMonthLabel()
        updateDates()
        updateWeekdayHighlight()
    }
    
    private func updateMonthLabel() {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        monthLabel.text = formatter.string(from: currentDate)
    }
    
    private func updateDates() {
        // Clear existing date buttons
        datesStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        dateButtons.removeAll()
        
        let calendar = Calendar.current
        let today = Date()
        
        // Get the first day of the current week
        let weekInterval = calendar.dateInterval(of: .weekOfYear, for: currentDate)
        let startOfWeek = weekInterval?.start ?? currentDate
        currentWeekStart = startOfWeek
        
        // Create 7 date buttons for the week
        for i in 0..<7 {
            let date = calendar.date(byAdding: .day, value: i, to: startOfWeek) ?? currentDate
            let button = createDateButton(for: date, isToday: calendar.isDate(date, inSameDayAs: today))
            datesStackView.addArrangedSubview(button)
            dateButtons.append(button)
        }
        // Move combined selection pill under selected index
        updateSelectionPillPosition()
    }

    private func updateWeekdayHighlight() {
        let calendar = Calendar.current
        // Determine start of the week shown
        let weekInterval = calendar.dateInterval(of: .weekOfYear, for: currentDate)
        let startOfWeek = weekInterval?.start ?? currentDate
        for i in 0..<weekdayLabels.count {
            guard i < weekdayLabels.count else { continue }
            let label = weekdayLabels[i]
            let dateForIndex = calendar.date(byAdding: .day, value: i, to: startOfWeek) ?? currentDate
            let isSelected = calendar.isDate(dateForIndex, inSameDayAs: selectedDate)
            if isSelected {
                label.backgroundColor = .clear
                label.textColor = .white
                label.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
            } else {
                label.backgroundColor = .clear
                label.textColor = .systemGray2
                label.font = UIFont.systemFont(ofSize: 14, weight: .medium)
            }
        }
    }

    private func updateSelectionPillPosition() {
        guard !weekdayLabels.isEmpty else { return }
        let calendar = Calendar.current
        let dayOffset = calendar.dateComponents([.day], from: currentWeekStart, to: selectedDate).day ?? 0
        let index = max(0, min(6, dayOffset))
        let target = weekdayLabels[index]
        selectionCenterXConstraint?.isActive = false
        selectionCenterXConstraint = selectionView.centerXAnchor.constraint(equalTo: target.centerXAnchor)
        selectionCenterXConstraint?.isActive = true
        layoutIfNeeded()
    }
    
    private func createDateButton(for date: Date, isToday: Bool) -> UIButton {
        let button = UIButton(type: .custom)
        
        let calendar = Calendar.current
        let dayNumber = calendar.component(.day, from: date)
        button.setTitle("\(dayNumber)", for: .normal)
        
        // Style the button
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        button.layer.cornerRadius = 12
        button.clipsToBounds = false
        
        // Check if this is the selected date
        let isSelected = calendar.isDate(date, inSameDayAs: selectedDate)
        
        if isSelected {
            // Highlights behind provide background; keep button clear with white text
            button.backgroundColor = .clear
            button.setTitleColor(.white, for: .normal)
            button.transform = .identity
        } else if isToday {
            button.backgroundColor = .clear
            button.setTitleColor(.black, for: .normal)
            button.layer.borderWidth = 0
        } else {
            button.backgroundColor = .clear
            button.setTitleColor(.black, for: .normal)
            button.layer.borderWidth = 0
        }
        
        // Add touch animation
        button.addTarget(self, action: #selector(dateButtonTouchDown(_:)), for: .touchDown)
        button.addTarget(self, action: #selector(dateButtonTouchUp(_:)), for: .touchUpInside)
        button.addTarget(self, action: #selector(dateButtonTouchUp(_:)), for: .touchUpOutside)
        button.addTarget(self, action: #selector(dateButtonTapped(_:)), for: .touchUpInside)
        
        // Store the date in the button's tag
        button.tag = Int(date.timeIntervalSince1970)
        
        return button
    }
    
    @objc private func dateButtonTouchDown(_ sender: UIButton) {
        UIView.animate(withDuration: 0.1) {
            sender.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        }
    }
    
    @objc private func dateButtonTouchUp(_ sender: UIButton) {
        let calendar = Calendar.current
        let date = Date(timeIntervalSince1970: TimeInterval(sender.tag))
        let isSelected = calendar.isDate(date, inSameDayAs: selectedDate)
        
        UIView.animate(withDuration: 0.2, delay: 0, usingSpringWithDamping: 0.6, initialSpringVelocity: 0.8) {
            if isSelected {
                sender.transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
            } else {
                sender.transform = .identity
            }
        }
    }
    
    @objc private func dateButtonTapped(_ sender: UIButton) {
        let date = Date(timeIntervalSince1970: TimeInterval(sender.tag))
        selectedDate = date
        updateDisplay()
        delegate?.calendarView(self, didSelectDate: date)
    }
    
    // MARK: - Public Methods
    func getCurrentMonth() -> Date {
        return currentDate
    }
    
    func getSelectedDate() -> Date {
        return selectedDate
    }
    
    func setSelectedDate(_ date: Date) {
        selectedDate = date
        // Don't change currentDate to keep showing the current week
        updateDisplay()
    }
}
