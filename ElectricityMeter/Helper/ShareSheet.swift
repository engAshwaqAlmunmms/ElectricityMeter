//
//  ShareSheet.swift
//  ElectricityMeter
//
//  Created by Ashwaq Alghamdi on 23.09.2024.
//

import Foundation
import SwiftUI

///SwiftUI does not have a built-in way to present a share sheet directly
struct ShareSheet: UIViewControllerRepresentable {
    
    var items: [Any]
    let applicationActivities: [UIActivity]? = nil

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: applicationActivities)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
