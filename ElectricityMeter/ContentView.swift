//
//  ContentView.swift
//  ElectricityMeter
//
//  Created by Ashwaq Alghamdi on 16.08.2024.
//

import SwiftUI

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

struct ContentView: View {
    
    @State var theـPreviousـReading_Of_The_Meter_In_The_First_Apartment: Double = 0.0
    @State var theـCurrent_Reading_Of_The_Meter_In_The_First_Apartment: Double = 0.0
    @State var consumption_Amount_For_Main_Meter: Double = 0.0
    @State var consumption_Amount_For_Main_Meter_String: String? = "0.0"
    @State var cost: Double = 0.0
    @State var costWithTax: Double = 0.0
    @State var tax: Double = 0.0
    @State var total: Double = 0.0
    @State private var errorMessage: String?
    @FocusState private var keyboardIsDismiss: Bool
    @State var electricityChip: Double = 0.18
    @State var electricityChips: [Double] = [0.18, 0.30]
    @State var cutterCapacities: [Double] = [15.0, 12.5, 11.0, 10.5, 7.5, 5.0]
    @State var cutterCapacity: Double = 15.0
    @State private var cutterCapacityIsSelected : Bool = false
    
    var body: some View {
        VStack(alignment: .center) {
            
            Text("القراءة الحالية لعداد الشقة الاولى")
            TextField("", value: $theـCurrent_Reading_Of_The_Meter_In_The_First_Apartment,
                      format: .number)
            .keyboardType(.decimalPad)
            .textFieldStyle(.roundedBorder)
            .focused($keyboardIsDismiss)
            
            Text("القراءة السابقة لعداد الشقة الاولى")
            TextField("", value: $theـPreviousـReading_Of_The_Meter_In_The_First_Apartment, format: .number)
                .keyboardType(.decimalPad)
                .textFieldStyle(.roundedBorder)
                .focused($keyboardIsDismiss)
            
            VStack(alignment: .trailing) {
                HStack {
                    if let errorMessage = errorMessage {
                        Text("\(errorMessage)")
                            .foregroundColor(.red)
                    } else if let consumptionAmount = consumption_Amount_For_Main_Meter_String {
                        Text("\(consumptionAmount) وحدة")
                    }
                    Button("عرض كمية الاستهلاك للعداد الاضافي") {
                        handleConsumption()
                        keyboardIsDismiss = false
                    }.disabled(theـPreviousـReading_Of_The_Meter_In_The_First_Apartment == 0.0 && theـCurrent_Reading_Of_The_Meter_In_The_First_Apartment == 0.0)
                        .fixedSize(horizontal: true, vertical: false)
                    
                }
                
                Text("الشريحة")
                Picker("Select a Fetcher", selection: $electricityChip) {
                    ForEach(electricityChips, id: \.self) { chip in
                        Text("\(doubleForrmat(doubleValue: chip))")
                            .onChange(of: chip) { newValue in
                                electricityChip = newValue
                            }
                    }
                }.pickerStyle(WheelPickerStyle())
                    .foregroundColor(.blue)
                
                HStack {
                    Text("\(getCost()) ريال ")
                    Button("عرض قيمة التكلفة") {
                        _ = getCost()
                        keyboardIsDismiss = false
                    }
                }
                
                Text("سعة القاطع")
                HStack {
                    Picker("", selection: $cutterCapacity) {
                        ForEach(cutterCapacities, id: \.self) { capacity in
                            Text("\(doubleForrmat(doubleValue: capacity))")
                                .onChange(of: capacity) { newValue in
                                    cutterCapacity = newValue
                                }
                        }
                    }.pickerStyle(WheelPickerStyle())
                }
                
                HStack {
                    Text("\(getCostWithTax()) ريال ")
                        .fixedSize(horizontal: true, vertical: false)
                    Button("عرض قيمة التكلفة مع رسوم تكلفة العداد") {
                        _ = getCostWithTax()
                        keyboardIsDismiss = false
                    }.fixedSize(horizontal: true, vertical: false)
                    
                }
                
                HStack {
                    Text("\(getTax()) ريال ")
                    Button("الضريبة") {
                        _ = getTax()
                        keyboardIsDismiss = false
                    }.disabled(costWithTax == 0.0)
                }
                
                HStack {
                    Text("\(getTotal()) ريال ")
                    Button("الاجمالي") {
                        _ = getTotal()
                        keyboardIsDismiss = false
                    }.disabled(tax == 0.0)
                }
            }.padding()
        }
        .padding()
    }
}

extension ContentView {
    
    private func handleConsumption() {
        let result = getTheAmountOfConsumption()
        
        switch result {
        case .success(let amount):
            consumption_Amount_For_Main_Meter_String = amount
            errorMessage = nil
        case .failure(let error):
            consumption_Amount_For_Main_Meter_String = ""
            errorMessage = error.localizedDescription
        }
    }
    
    func getTheAmountOfConsumption() -> Result<String, ElectricityMeterError> {
        
        guard theـCurrent_Reading_Of_The_Meter_In_The_First_Apartment != 0 else {
            return .failure(.currentReadingEqualZero)
        }
        
        guard theـPreviousـReading_Of_The_Meter_In_The_First_Apartment != 0 else {
            return .failure(.previousReadingEqualZero)
        }
        
        guard theـCurrent_Reading_Of_The_Meter_In_The_First_Apartment > theـPreviousـReading_Of_The_Meter_In_The_First_Apartment else {
            return .failure(.previousReadingGraterThanCurrentReading)
        }
        
        consumption_Amount_For_Main_Meter = theـCurrent_Reading_Of_The_Meter_In_The_First_Apartment - theـPreviousـReading_Of_The_Meter_In_The_First_Apartment
        let consumptionString = String(format: "%.2f", consumption_Amount_For_Main_Meter)
        return .success(consumptionString)
    }
    
    func getCost() -> String {
        cost = consumption_Amount_For_Main_Meter * electricityChip
        return doubleForrmat(doubleValue: cost)
    }
    
    func getCostWithTax() -> String {
        costWithTax = cost + cutterCapacity
        return doubleForrmat(doubleValue: costWithTax)
    }
    
    func getTax() -> String {
        tax = costWithTax * 0.15
        return String(tax)
    }
    
    func getTotal() -> String {
        total = tax + costWithTax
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
    
    func clearData() {
        theـPreviousـReading_Of_The_Meter_In_The_First_Apartment = 0.0
        theـCurrent_Reading_Of_The_Meter_In_The_First_Apartment = 0.0
        consumption_Amount_For_Main_Meter = 0.0
        consumption_Amount_For_Main_Meter_String = nil
        cost = 0.0
        costWithTax = 0.0
        tax = 0.0
        total = 0.0
    }
}

struct RoundedButton : ButtonStyle {
    @State private var isSelected : Bool = true
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(width: 50, height: 50)
            .background(Color(red: 255/255, green: 255/255, blue: 255/255))
            .foregroundStyle(self.isSelected ? Color.orange : Color.black)
            .clipShape(RoundedRectangle(cornerRadius: 10.0))
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(self.isSelected ? .orange : .black, lineWidth: 2))
            .onChange(of: configuration.isPressed) {
                if $0 {
                    isSelected.toggle()
                }
            }
    }
}


#Preview {
    ContentView()
}

