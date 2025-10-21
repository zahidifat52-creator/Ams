//
//  ContentReportViewController.swift
//  AMSApp
//
//  Created by Ifat Zahid  on 08/10/25.
//

import UIKit

protocol ContentReportViewControllerDelegate: AnyObject {
    func contentReportViewControllerDidDismiss(_ viewController: ContentReportViewController)
}

class ContentReportViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var dismissButton: UIButton!
    
    // MARK: - Properties
    weak var delegate: ContentReportViewControllerDelegate?
   
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTableView()
        setupDismissButton()
    }
    
    private func setupDismissButton() {
        dismissButton.setImage(UIImage(systemName: "minus.circle.fill"), for: .normal)
        dismissButton.addTarget(self, action: #selector(dismissButtonTapped), for: .touchUpInside)
    }
    
    @objc private func dismissButtonTapped() {
        delegate?.contentReportViewControllerDidDismiss(self)
        dismiss(animated: true)
    }
    
    private func setupTableView() {
        let nib = UINib(nibName: "IronReportTableViewCell", bundle: nil)
        tableView.register(nib, forCellReuseIdentifier: "IronReportTableViewCell")
        tableView.dataSource = self
        tableView.delegate = self
        tableView.backgroundColor = .systemGroupedBackground
    }
}

extension ContentReportViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 10
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "IronReportTableViewCell", for: indexPath) as! IronReportTableViewCell
        // Configure cell with sample data
        return cell
    }
}

extension ContentReportViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 113
    }
}


