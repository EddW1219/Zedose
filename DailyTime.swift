//
//  DailyTime.swift
//  Zedose
//
//  Created by 滑滑 on 27/12/2025.
//


import Foundation
import SwiftData

@Model
final class DailyTime {
    var hour: Int
    var minute: Int

    init(hour: Int, minute: Int) {
        self.hour = hour
        self.minute = minute
    }

    var asDateComponents: DateComponents {
        DateComponents(hour: hour, minute: minute)
    }

    var display: String {
        String(format: "%02d:%02d", hour, minute)
    }
}
