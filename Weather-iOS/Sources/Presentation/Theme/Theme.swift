//
//  Theme.swift
//  Weather-iOS
//

import SwiftUI

extension Color {
    /// The app's only colour besides black, white and grey. The accent colour is the
    /// same blue, lightened in dark mode so that thin shapes stay visible.
    static let panel = Color(red: 0x1D / 255, green: 0x4E / 255, blue: 0x89 / 255)
}

extension Double {
    /// Whole degrees, such as "31°".
    var degrees: String { "\(Int(rounded()))°" }
}
