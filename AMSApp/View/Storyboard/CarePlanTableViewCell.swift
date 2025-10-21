//
//  CarePlanTableViewCell.swift
//  AMSApp
//
//  Created by Ifat Zahid  on 13/10/25.
//

import UIKit

class CarePlanTableViewCell: UITableViewCell {
    
    @IBOutlet weak var exerciseTitleLabel: UILabel!
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var stackView: UIStackView!
    
    // Set 1 outlets
    @IBOutlet weak var set1TitleLabel: UILabel!
    @IBOutlet weak var set1ValueLabel: UILabel!
    
    // Set 2 outlets
    @IBOutlet weak var set2TitleLabel: UILabel!
    @IBOutlet weak var set2ValueLabel: UILabel!
    
    // Set 3 outlets
    @IBOutlet weak var set3TitleLabel: UILabel!
    @IBOutlet weak var set3ValueLabel: UILabel!
    
    // Set 4 outlets
    @IBOutlet weak var set4TitleLabel: UILabel!
    @IBOutlet weak var set4ValueLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        selectionStyle = .none
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        // Configure the view for the selected state
    }
    
    func configure(with carePlan: CarePlanExercise) {
        exerciseTitleLabel.text = carePlan.title
        set1TitleLabel.text = carePlan.set1.title
        set1ValueLabel.text = carePlan.set1.value
        set2TitleLabel.text = carePlan.set2.title
        set2ValueLabel.text = carePlan.set2.value
        set3TitleLabel.text = carePlan.set3.title
        set3ValueLabel.text = carePlan.set3.value
        set4TitleLabel.text = carePlan.set4.title
        set4ValueLabel.text = carePlan.set4.value
    }
}

// MARK: - Care Plan Models
struct CarePlanExercise {
    let title: String
    let set1: ExerciseSet
    let set2: ExerciseSet
    let set3: ExerciseSet
    let set4: ExerciseSet
}

struct ExerciseSet {
    let title: String
    let value: String
}
