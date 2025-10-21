//
//  BMICalculatorViewController.swift
//  AMSApp
//
//  Created by Ifat Zahid  on 30/09/25.
//

import UIKit

class BMICalculatorViewController: UIViewController {
    
//MARK: IBOutlets
    
    @IBOutlet weak var backButton: UIButton!
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
    }
    
//MARK: IBActions
    
    @IBAction func didTapBackButton(_ sender: UIButton) {
        dismiss(animated: true, completion: nil)
    }
    

}
