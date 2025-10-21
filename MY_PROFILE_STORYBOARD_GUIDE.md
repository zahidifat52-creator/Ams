# My Profile Screen - Storyboard Implementation Guide

## Overview
This guide documents the complete storyboard-based implementation of the "My Profile" screen in the AMSApp, created **without any programmatic UI code**.

## Implementation Details

### Files Created/Modified

1. **ProfileViewController.swift** (`AMSApp/View/Storyboard/Controllers/ProfileViewController.swift`)
   - View controller class with IBOutlet connections
   - IBAction methods for button interactions
   - Basic setup code only (no UI creation)

2. **Main.storyboard** (`AMSApp/View/Base.lproj/Main.storyboard`)
   - Complete UI layout using Interface Builder
   - All constraints and styling defined in storyboard
   - Scene ID: `PHc-Y0-vHd`
   - View Controller ID: `HOf-sB-NY1`

## Screen Components

### 1. Header Section
- **Back Button**: Navigation button (top-left)
- **Title Label**: "My Profile" (centered)
- **Separator Line**: Thin horizontal divider

### 2. Profile Image Section
- **Profile Image View**: Circular image (118x118 points)
  - Uses `Mask Group 17` asset
  - Corner radius: 59 (half of width for perfect circle)
  - Centered horizontally

- **Camera Button**: Circular overlay button (36x36 points)
  - Blue background (#5494EB)
  - Photo icon
  - Corner radius: 18
  - Positioned at bottom-right of profile image

### 3. Name Label
- **Text**: "John" (placeholder)
- **Font**: System Semibold, 18pt
- **Alignment**: Center
- **Spacing**: 8pt below profile image

### 4. Information Blocks (Horizontal Stack)
Three equal-width blocks with icons and labels:

#### Age Block
- **Icon Background**: Light gray circular background (34x34)
- **Icon**: Path 3611 asset
- **Value**: "24 yrs" (Semibold, 10pt, dark color)
- **Label**: "Age" (Medium, 8pt, light gray)
- **Background**: White with 12pt corner radius

#### NSRS ID Block
- **Icon Background**: Light gray circular background (34x34)
- **Icon**: ID asset
- **Value**: "RD44034M98" (Semibold, 10pt, dark color)
- **Label**: "NSRS ID" (Medium, 8pt, light gray)
- **Background**: White with 12pt corner radius

#### Sport Block
- **Icon Background**: Light gray circular background (34x34)
- **Icon**: Athlete asset
- **Value**: "Football" (Semibold, 10pt, dark color)
- **Label**: "Sport" (Medium, 8pt, light gray)
- **Background**: White with 12pt corner radius

**Layout**: 
- Distribution: Fill Equally
- Spacing: 45pt between blocks
- Margins: 16pt left/right

### 5. Details Card (2x2 Grid)
Gray background container (157pt height) with 4 white rounded blocks:

#### Row 1:
- **Center Block**:
  - Value: "NSRS, Lahore" (Semibold, 14pt)
  - Label: "Center" (Medium, 10pt, light gray)
  
- **Height Block**:
  - Value: "5'10"" (Semibold, 14pt)
  - Label: "Height" (Medium, 10pt, light gray)

#### Row 2:
- **Weight Block**:
  - Value: "70 kg" (Semibold, 14pt)
  - Label: "Weight" (Medium, 10pt, light gray)
  
- **Gender Block**:
  - Value: "Male" (Semibold, 14pt)
  - Label: "Gender" (Medium, 10pt, light gray)

**Layout**:
- Vertical stack with 2 horizontal stacks
- 12pt spacing between blocks
- Each block: White background, 12pt corner radius
- 12pt padding inside each block

### 6. Footer Buttons

#### Privacy Policy Button
- **Height**: 40pt
- **Text**: "Privacy Policy" (14pt)
- **Color**: Blue (#5494EB)
- **Background**: Transparent
- **Spacing**: 24pt below details card

#### Log Out Button
- **Height**: 54pt
- **Text**: "Log Out" (Semibold, 16pt, White)
- **Background**: Blue (#5494EB)
- **Corner Radius**: 27pt
- **Spacing**: 16pt below Privacy Policy button

## Colors Used

### Primary Blue
- **RGB**: 84, 148, 235
- **Hex**: #5494EB
- **Usage**: Buttons, camera button, links

### Dark Text
- **RGB**: 70, 72, 113
- **Hex**: #464871
- **Usage**: Main values/labels

### Light Gray Text
- **RGB**: 187, 186, 191
- **Hex**: #BBBABF
- **Usage**: Secondary labels

### Light Gray Background
- **RGB**: 247, 246, 249
- **Hex**: #F7F6F9
- **Usage**: Icon backgrounds, card background

### White
- **Usage**: Main background, block backgrounds

## Auto Layout Constraints

All elements use Auto Layout constraints defined entirely in the storyboard:

1. **Profile Image Container**: Centered horizontally, 30pt below separator
2. **Name Label**: 8pt below profile image, 16pt margins
3. **Info Stack**: 24pt below name, 16pt margins
4. **Details Card**: 18pt below info stack, 16pt margins, fixed 157pt height
5. **Privacy Button**: 24pt below details card, 16pt margins
6. **Log Out Button**: 16pt below privacy button, 16pt margins

## IBOutlet Connections

All UI elements are connected to the ProfileViewController through Interface Builder:

```swift
@IBOutlet weak var profileImageView: UIImageView!
@IBOutlet weak var cameraButton: UIButton!
@IBOutlet weak var nameLabel: UILabel!

// Icon views
@IBOutlet weak var ageIconView: UIView!
@IBOutlet weak var nsrsIconView: UIView!
@IBOutlet weak var sportIconView: UIView!

// Icon labels
@IBOutlet weak var ageValueLabel: UILabel!
@IBOutlet weak var nsrsValueLabel: UILabel!
@IBOutlet weak var sportValueLabel: UILabel!

// Details card
@IBOutlet weak var detailsCardView: UIView!
@IBOutlet weak var centerValueLabel: UILabel!
@IBOutlet weak var heightValueLabel: UILabel!
@IBOutlet weak var weightValueLabel: UILabel!
@IBOutlet weak var genderValueLabel: UILabel!

// Footer buttons
@IBOutlet weak var privacyPolicyButton: UIButton!
@IBOutlet weak var logOutButton: UIButton!
```

## IBAction Methods

```swift
@IBAction func cameraButtonTapped(_ sender: UIButton)
@IBAction func privacyPolicyButtonTapped(_ sender: UIButton)
@IBAction func logOutButtonTapped(_ sender: UIButton)
```

## Assets Required

The following image assets are used in the storyboard:
- `Mask Group 17`: Profile picture placeholder
- `Photo`: Camera button icon
- `Back`: Back button icon
- `Path 3611`: Age icon
- `ID`: NSRS ID icon
- `Athlete`: Sport icon

All assets are referenced from `Assets.xcassets`.

## Key Features

### 100% Storyboard-Based
- ✅ All UI elements created in Interface Builder
- ✅ All constraints defined visually
- ✅ All styling applied using User Defined Runtime Attributes
- ✅ No programmatic view creation
- ✅ No programmatic constraint setup
- ✅ No programmatic styling code

### User Defined Runtime Attributes
Corner radius is applied using Key Paths in Interface Builder:
- Key Path: `cornerRadius`
- Type: Number
- Value: Varies per element (12, 17, 18, 27, 59)

### Reusable Components
- Icon containers with circular backgrounds
- Information blocks with consistent styling
- Grid layout for details

### Accessibility Ready
- All labels have proper text
- Buttons have titles
- Images can have accessibility labels added

## How to Use

1. **Open Main.storyboard** in Xcode
2. **Navigate** to the Profile View Controller scene
3. **Customize** values by selecting labels and changing text
4. **Connect IBOutlets** if not already connected
5. **Implement IBActions** in ProfileViewController.swift for button functionality

## Testing

To test the screen:
1. Set ProfileViewController as the initial view controller (for testing)
2. Or navigate to it from another view controller
3. Run the app
4. All UI should appear exactly as designed in the storyboard

## Notes

- The implementation uses stack views for flexible, responsive layouts
- All colors are defined using RGB values in the storyboard
- Font sizes are defined in the storyboard attributes inspector
- The screen is fully responsive and will adapt to different screen sizes
- No code is required to display the UI - it's all in the storyboard

## Future Enhancements

To make the screen fully functional:
1. Implement data binding in `viewDidLoad()`
2. Add actual user data from the app's data model
3. Implement camera picker in `cameraButtonTapped`
4. Add navigation logic for Privacy Policy
5. Implement logout functionality with confirmation alert

---

**Created**: October 10, 2025
**Implementation**: 100% Storyboard-based
**No Programmatic UI Code Required**

