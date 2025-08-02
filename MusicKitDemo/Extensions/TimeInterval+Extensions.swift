//
//  TimeInterval+Extensions.swift
//  MusicKitDemo
//
//  Created by Itsuki on 2025/07/13.
//

import SwiftUI

extension TimeInterval{
    var formattedDigits: String {
        let sec = Duration.seconds(self)
        let pattern: Duration.TimeFormatStyle.Pattern = sec > .seconds(60 * 60) ? .hourMinuteSecond : .minuteSecond
        return sec.formatted(.time(pattern: pattern))

    }
    
    var formattedString: String? {
        let formatter = DateComponentsFormatter()
        formatter.unitsStyle = .abbreviated
        formatter.allowedUnits = [.hour, .minute, .second]
        return formatter.string(from: self)
    }
}
