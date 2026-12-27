//
//  Theme.swift
//  Weather-iOS
//

import SwiftUI

extension Color {
    static let panel = Color(red: 0x1D / 255, green: 0x4E / 255, blue: 0x89 / 255)
    static let onPanel = Color.white
    static let onPanelSecondary = Color.white.opacity(0.8)
}

extension Double {
    var degrees: String { "\(Int(rounded()))°" }
    var spokenDegrees: String { "\(Int(rounded())) degrees Celsius" }
}
