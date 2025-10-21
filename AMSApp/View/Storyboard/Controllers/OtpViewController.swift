//
//  OtpViewController.swift
//  AMSApp
//
//  Created by Ifat Zahid  on 25/09/25.
//

import UIKit
import DPOTPView

class OtpViewController: UIViewController {
  

    //MARK: IBOutlets
    
    @IBOutlet weak var otpViewOutlet: DPOTPView!
   
   
    override func viewDidLoad() {
        super.viewDidLoad()
        
        otpViewOutlet.dpOTPViewDelegate = self
        otpViewOutlet.count = 6
        otpViewOutlet.spacing = 10
        otpViewOutlet.fontTextField = UIFont(name: "HelveticaNeue-Bold", size: 25)!
        otpViewOutlet.dismissOnLastEntry = true
        
        // Normal state
        otpViewOutlet.borderColorTextField = .gray
        otpViewOutlet.backGroundColorTextField = .white
        
        // Selected (when tapped)
        otpViewOutlet.selectedBorderColorTextField = .blue
//        otpViewOutlet.selectedBackGroundColorTextField = .white  // 👈 important
           
        otpViewOutlet.borderWidthTextField = 1
        otpViewOutlet.cornerRadiusTextField = 8
        otpViewOutlet.isCursorHidden = true
    }

    
    
 
}

extension OtpViewController: DPOTPViewDelegate{
    func dpOTPViewAddText(_ text: String, at position: Int) {
        print("addText:- " + text + " at:- \(position)" )
    }
    
    func dpOTPViewRemoveText(_ text: String, at position: Int) {
        print("removeText:- " + text + " at:- \(position)" )

    }
    
    func dpOTPViewChangePositionAt(_ position: Int) {
        print("at:-\(position)")

    }
    
    func dpOTPViewBecomeFirstResponder() {
    
    }
    
    func dpOTPViewResignFirstResponder() {
    
    }
    
}
