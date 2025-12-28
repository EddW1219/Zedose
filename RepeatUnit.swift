//
//  RepeatUnit.swift
//  Zedose
//
//  Created by 滑滑 on 27/12/2025.
//


import Foundation

enum RepeatUnit: String, Codable, CaseIterable {
    case minute
    case hour
    case day
    case week
    case month

    var displayName: String {
        switch self {
        case .minute: return "Minutes"
        case .hour: return "Hours"
        case .day: return "Days"
        case .week: return "Weeks"
        case .month: return "Months"
        }
    }
}

