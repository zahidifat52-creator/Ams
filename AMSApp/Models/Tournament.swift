//
//  Tournament.swift
//  AMSApp
//
//  Created by Assistant on 07/10/25.
//

import Foundation

// MARK: - Tournament Response Model
struct TournamentResponse: Codable {
    let status: Bool
    let message: String
    let data: [Tournament]
    let errors: [String: String]
    let code: Int
}

// MARK: - Tournament Model
struct Tournament: Codable {
    let id: Int
    let eventName: String
    let sportId: Int
    let fromDate: String
    let toDate: String
    let eventYear: String
    let isQuestionarie: String?
    let createdAt: String
    let updatedAt: String
    let deletedAt: String?
    let sportName: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case eventName = "event_name"
        case sportId = "sport_id"
        case fromDate = "from_date"
        case toDate = "to_date"
        case eventYear = "event_year"
        case isQuestionarie = "is_questionarie"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case deletedAt = "deleted_at"
        case sportName = "sport_name"
    }
    
    // Computed property to calculate days left
    var daysLeft: Int {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        
        guard let tournamentStartDate = formatter.date(from: fromDate) else { 
            print("⚠️ Failed to parse tournament start date: \(fromDate)")
            return 0 
        }
        
        let today = Date()
        let calendar = Calendar.current
        
        // Start of today and tournament date for accurate comparison
        let startOfToday = calendar.startOfDay(for: today)
        let startOfTournamentDate = calendar.startOfDay(for: tournamentStartDate)
        
        let components = calendar.dateComponents([.day], from: startOfToday, to: startOfTournamentDate)
        let daysLeft = max(0, components.day ?? 0)
        
        print("📅 Tournament start date: \(fromDate)")
        print("📅 Today's date: \(formatter.string(from: today))")
        print("📅 Days left: \(daysLeft)")
        
        return daysLeft
    }
    
    // Computed property to format date range - show as single date range
    var formattedDateRange: String {
        // Parse the API dates and format as a single date range
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        
        guard let fromDateObj = formatter.date(from: fromDate),
              let toDateObj = formatter.date(from: toDate) else { 
            return "\(fromDate) to \(toDate)" // Fallback to raw dates
        }
        
        // Format as single date range: "8 Oct 2025 - 8 Jan 2026"
        let displayFormatter = DateFormatter()
        displayFormatter.dateFormat = "d MMM yyyy"
        
        let fromString = displayFormatter.string(from: fromDateObj)
        let toString = displayFormatter.string(from: toDateObj)
        
        return "\(fromString) - \(toString)"
    }
}

