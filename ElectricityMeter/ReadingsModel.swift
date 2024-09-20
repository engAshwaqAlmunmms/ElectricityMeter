//
//  ReadingsModel.swift
//  ElectricityMeter
//
//  Created by Ashwaq Alghamdi on 14.09.2024.
//

import Foundation

struct ReadingsModel: Equatable {
    var currentReading: Double
    var previousReading: Double
    
    static func ==(lhs: ReadingsModel, rhs: ReadingsModel) -> Bool {
        return lhs.currentReading == rhs.currentReading && lhs.previousReading == rhs.previousReading
    }
}
