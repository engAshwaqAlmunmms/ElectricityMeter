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
    @Published var totalCostForOtherMeter: Double = 0.0
    @Published var errorMessage: String?
    @Published var selectedElectricityChip: Double = 0.18
    @Published var cutterCapacityText: String = ""
    @Published var cutterCapacity: Double = 0.0
    @Published var electricityChip: Double = 0.18
    @Published var currentReadingText = ""
    @Published var previousReadingText = ""
    @Published var billMetersText = ""
    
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
    
    var formattedTotalCostForOtherMeter: String {
        return doubleForrmat(doubleValue: totalCostForOtherMeter)
    }
    
    func clearField() {
        DispatchQueue.main.async {
            self.consumption_Amount_For_Main_Meter_String = "0.0"
            self.total = 0
            self.tax = 0
            self.costWithTax = 0
            self.cost = 0
            self.electricityChip = 0.18
            self.cutterCapacity = 0.0
            self.cutterCapacityText = ""
            self.currentReadingText = ""
            self.previousReadingText = ""
            self.billMetersText = ""
            self.totalCostForOtherMeter = 0
            self.readingsForMeters.currentReading = 0.0
            self.readingsForMeters.previousReading = 0.0
        }
    }
    
    func handleConsumption() {
        let result = getTheAmountOfConsumption()
        
        switch result {
        case .success(let amount):
            consumption_Amount_For_Main_Meter_String = amount
            self.getCost()
            self.getCostWithTax()
            self.getTax()
            self.getTotal()
            self.getTotalCostForOtherMeter()
            errorMessage = ""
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
    
    private func getTheAmountOfConsumption() -> Result<String, ElectricityMeterError> {
        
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
        
        consumption_Amount_For_Main_Meter = readingsForMeters.currentReading - readingsForMeters.previousReading
        let consumptionString = String(format: "%.2f", consumption_Amount_For_Main_Meter)
        return .success(consumptionString)
    }
    
    private func getCost(){
        let newCost = consumption_Amount_For_Main_Meter * selectedElectricityChip
        self.cost = newCost
    }
    
    private func getCostWithTax() {
        let selectedCutterCapacityAfterDevidedOn2 = cutterCapacity / 2
        let newCostWithTax = cost + selectedCutterCapacityAfterDevidedOn2
        self.costWithTax = newCostWithTax
    }
    
    private func getTax() {
        let newTax = costWithTax * 0.15
        self.tax = newTax
    }
    
    private func getTotal() {
        let newTotal = tax + costWithTax
        self.total = newTotal
    }
    
    private func getTotalCostForOtherMeter() {
        let newTotal = abs(total - (Double(billMetersText) ?? 0.0))
        self.totalCostForOtherMeter = newTotal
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
