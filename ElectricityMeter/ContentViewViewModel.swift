//
//  ContentViewViewModel.swift
//  ElectricityMeter
//
//  Created by Ashwaq Alghamdi on 16.08.2024.
//

import Foundation

class ContentViewViewModel: ObservableObject {
    
    @Published var theـCurrent_Reading_Of_The_Meter_In_The_First_Apartment = 0.0
    
    @Published var consumption_Amount_For_Main_Meter = 0.0

    @Published var result = 0.0

    init(theـCurrent_Reading_Of_The_Meter_In_The_First_Apartment: Double = 0.0, consumption_Amount_For_Main_Meter: Double = 0.0, result: Double = 0.0) {
        self.theـCurrent_Reading_Of_The_Meter_In_The_First_Apartment = theـCurrent_Reading_Of_The_Meter_In_The_First_Apartment
        self.consumption_Amount_For_Main_Meter = consumption_Amount_For_Main_Meter
        self.result = result
    }
    
    func get_Consumption_Amount_For_The_First_Apartment_Meter() -> String {
        result = theـCurrent_Reading_Of_The_Meter_In_The_First_Apartment - consumption_Amount_For_Main_Meter
        return String(result)
    }
}
