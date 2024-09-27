//
//  ViewModel.swift
//  ElectricityMeter
//
//  Created by Ashwaq Alghamdi on 14.09.2024.
//

import Foundation

enum ElectricityMeterError: String, Error {
    case currentReadingEqualZero
    case previousReadingEqualZero
    case previousReadingGraterThanCurrentReading
}

extension ElectricityMeterError: LocalizedError {
    
    var errorDescription: String? {
        switch self {
        case .currentReadingEqualZero:
            return "يجب ان يكون الرقم اكبر من الصفر في القراءة الحالية"
        case .previousReadingEqualZero:
            return "يجب ان يكون الرقم اكبر من الصفر في القراءة السابقة"
        case .previousReadingGraterThanCurrentReading:
            return "يجب ان تكون القراءة الحالية اكبر من القراءة السابقة"
        }
    }
}

class ViewModel: ObservableObject {
    
    @Published var readingsForMeters = ReadingsModel(currentReading: 0.0, previousReading: 0.0)
    @Published var consumption_Amount_For_Main_Meter: Double = 0.0
    @Published var consumption_Amount_For_Main_Meter_String: String? = "0.0"
    @Published var cost: Double = 0.0
    @Published var costWithTax: Double = 0.0
    @Published var tax: Double = 0.0
    @Published var total: Double = 0.0
    @Published var errorMessage: String?
    @Published var selectedElectricityChip: Double = 0.18
    @Published var selectedCutterCapacity: Double = 15.0
    @Published var cutterCapacity: Double = 15.0
    @Published var electricityChip: Double = 0.18
    
    var formattedCost: String {
        return doubleForrmat(doubleValue: cost)
    }
    
    var formattedTotal: String {
        return doubleForrmat(doubleValue: total)
    }
    
    var formattedTax: String {
        return doubleForrmat(doubleValue: tax)
    }
    
    var formattedCostWithTax: String {
        return doubleForrmat(doubleValue: costWithTax)
    }
    
    
    func clearField() {
        consumption_Amount_For_Main_Meter_String = "0.0"
        total = 0
        tax = 0
        costWithTax = 0
        cost = 0
        electricityChip = 0.18
        cutterCapacity = 15.0
        readingsForMeters.currentReading = 0
        readingsForMeters.previousReading = 0
    }
    
    func handleConsumption() {
        let result = getTheAmountOfConsumption()
        
        switch result {
        case .success(let amount):
            consumption_Amount_For_Main_Meter_String = amount
            _ = self.getCost()
            _ = self.getCostWithTax()
            _ = self.getTax()
            _ = self.getTotal()
            errorMessage = nil
        case .failure(let error):
            consumption_Amount_For_Main_Meter_String = "0.0"
            errorMessage = error.localizedDescription
        }
    }
    
    func ensureOfReading() -> Bool {
        guard readingsForMeters.currentReading != 0 else { return false}
        
        guard readingsForMeters.previousReading != 0 else { return false}
        
        guard readingsForMeters.currentReading > readingsForMeters.previousReading else { return false}
        
        return true
    }
    
    func getTheAmountOfConsumption() -> Result<String, ElectricityMeterError> {
        
        guard readingsForMeters
            .currentReading != 0 else {
            return .failure(.currentReadingEqualZero)
        }
        
        guard readingsForMeters
            .previousReading != 0 else {
            return .failure(.previousReadingEqualZero)
        }
        
        guard readingsForMeters
            .currentReading > readingsForMeters
            .previousReading else {
            return .failure(.previousReadingGraterThanCurrentReading)
        }
        
        consumption_Amount_For_Main_Meter = readingsForMeters
            .currentReading - readingsForMeters
            .previousReading
        let consumptionString = String(format: "%.2f", consumption_Amount_For_Main_Meter)
        return .success(consumptionString)
    }
    
    func getCost(){
        let newCost = consumption_Amount_For_Main_Meter * selectedElectricityChip
        self.cost = newCost
    }
    
    func getCostWithTax() -> String {
        let newCostWithTax = cost + selectedCutterCapacity
        self.costWithTax = newCostWithTax
        
        return doubleForrmat(doubleValue: costWithTax)
    }
    
    func getTax() -> String {
        let newTax = costWithTax * 0.15
        self.tax = newTax
        
        return String(tax)
        
    }
    
    func getTotal() -> String {
        let newTotal = tax + costWithTax
        self.total = newTotal
        
        return String(total)
    }
    
    func doubleForrmat(doubleValue: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        let number = NSNumber(value: doubleValue)
        
        if let formattedString = formatter.string(from: number) {
            return formattedString
        } else {
            return ""
        }
    }
}
