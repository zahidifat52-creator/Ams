//
//  ReportsViewController.swift
//  AMSApp
//
//  Created by Ifat Zahid  on 03/10/25.
//

import UIKit

class ReportsViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var filterCollectionView: UICollectionView!
    @IBOutlet weak var reportsTableView: UITableView!
    
    // MARK: - Properties
    private var selectedFilterIndex = 0
    private let filterTitles = ["Biochemistry", "Training", "Nutrition", "Ph"]
    
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupFilterCollectionView()
        setupReportsTableView()
    }
    
    // MARK: - Setup Methods
    private func setupFilterCollectionView() {
        filterCollectionView.delegate = self
        filterCollectionView.dataSource = self
        
        // Register XIB file instead of class
        let nib = UINib(nibName: "ReportsCollectionViewCell", bundle: nil)
        filterCollectionView.register(nib, forCellWithReuseIdentifier: "ReportsCollectionViewCell")
        
        // Optional: Configure flow layout if needed
        if let flowLayout = filterCollectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            flowLayout.scrollDirection = .horizontal
            flowLayout.minimumInteritemSpacing = 8
            flowLayout.minimumLineSpacing = 8
            flowLayout.sectionInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        }
    }
    
    private func setupReportsTableView() {
        reportsTableView.delegate = self
        reportsTableView.dataSource = self
        
        // Register the ReportsTableViewCell XIB
        let nib = UINib(nibName: "ReportsTableViewCell", bundle: nil)
        reportsTableView.register(nib, forCellReuseIdentifier: "ReportsTableViewCell")
        
        // Configure table view appearance
        reportsTableView.separatorStyle = .none
        reportsTableView.backgroundColor = .systemGroupedBackground
        reportsTableView.showsVerticalScrollIndicator = false
        
        // Set estimated row height for better performance
        reportsTableView.estimatedRowHeight = 275
        reportsTableView.rowHeight = UITableView.automaticDimension
    }
    
    private func updateChipAppearance(button: UIButton, isSelected: Bool) {
        if isSelected {
            button.backgroundColor = UIColor.systemBlue
            button.setTitleColor(.white, for: .normal)
        } else {
            button.backgroundColor = UIColor.systemGray5
            button.setTitleColor(.systemGray, for: .normal)
        }
    }
    
    // MARK: - Actions
    @objc private func filterChipTapped(_ sender: UIButton) {
        selectedFilterIndex = sender.tag
        filterCollectionView.reloadData()
        print("Selected filter: \(filterTitles[selectedFilterIndex])")
    }
}

// MARK: - UICollectionViewDataSource
extension ReportsViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return filterTitles.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ReportsCollectionViewCell", for: indexPath) as! ReportsCollectionViewCell
        
        // Configure your cell here
        // Example: cell.reportTitleLabel.text = filterTitles[indexPath.item]
        // Example: cell.configure(with: filterTitles[indexPath.item], isSelected: indexPath.item == selectedFilterIndex)
        
        return cell
    }
}

// MARK: - UICollectionViewDelegate
extension ReportsViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        selectedFilterIndex = indexPath.item
        filterCollectionView.reloadData()
        print("Selected filter: \(filterTitles[selectedFilterIndex])")
    }
}

// MARK: - UICollectionViewDelegateFlowLayout
extension ReportsViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        // Option 1: Fixed size
        return CGSize(width: 120, height: 40)
        
        // Option 2: Dynamic size based on content (if you want dynamic width)
        // let title = filterTitles[indexPath.item]
        // let font = UIFont.systemFont(ofSize: 14, weight: .medium)
        // let size = title.size(withAttributes: [.font: font])
        // let width = size.width + 32 // Add padding
        // return CGSize(width: width, height: 40)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 8
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 8
    }
}

// MARK: - UITableViewDataSource
extension ReportsViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        //        return reports.count
        return 6
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ReportsTableViewCell", for: indexPath) as! ReportsTableViewCell
        
        //        let report = reports[indexPath.row]
        //        cell.configure(with: report)
        return cell
    }
}

// MARK: - UITableViewDelegate
extension ReportsViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        print("🎯 Row tapped at index: \(indexPath.row)")
        tableView.deselectRow(at: indexPath, animated: true)
        
        // Navigate to UpdatedReportViewController
        navigateToUpdateReport()
    }
    
    private func navigateToUpdateReport() {
        print("🔍 Navigate function called")
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let updateReportVC = storyboard.instantiateViewController(withIdentifier: "UpdatedReportViewController") as? UpdatedReportViewController {
            print("✅ UpdatedReportViewController instantiated")
            if navigationController != nil {
                print("✅ NavigationController exists, pushing...")
                navigationController?.pushViewController(updateReportVC, animated: true)
            } else {
                print("❌ NavigationController is nil!")
            }
        } else {
            print("❌ Failed to instantiate UpdatedReportViewController")
        }
    }
}


