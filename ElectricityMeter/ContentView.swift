//
//  ContentView.swift
//  ElectricityMeter
//
//  Created by Ashwaq Alghamdi on 16.08.2024.
//

import SwiftUI

struct ContentView: View {
    
    @FocusState private var keyboardIsDismiss: Bool
    @StateObject var viewModel = ViewModel()
    var electricityChips: [Double] = [0.18, 0.30]
    var cutterCapacities: [Double] = [15.0, 12.5, 11.0, 10.5, 7.5, 5.0]
    @State var cutterCapacity: Double = 15.0
    @State var electricityChip: Double = 0.18
    
    var body: some View {
        VStack {
            VStack(alignment: .center) {
                Text("القراءة الحالية لعداد الشقة الاولى")
                TextField("", value: $viewModel.readingsForMeters.currentReading,
                          format: .number)
                .keyboardType(.decimalPad)
                .textFieldStyle(.roundedBorder)
                .focused($keyboardIsDismiss)
                Text("القراءة السابقة لعداد الشقة الاولى")
                TextField("", value: $viewModel.readingsForMeters.previousReading, format: .number)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(.roundedBorder)
                    .focused($keyboardIsDismiss)
            }.onChange(of: viewModel.readingsForMeters) { oldValue, newValue in
                viewModel.handleConsumption()
            }
            
            HStack {
                if let errorMessage = viewModel.errorMessage {
                    Text("\(errorMessage)")
                        .foregroundColor(.red)
                } else if let consumptionAmount = viewModel.consumption_Amount_For_Main_Meter_String {
                    Text("وحدة \(consumptionAmount)")
//                        .onChange(of: viewModel.consumption_Amount_For_Main_Meter_String) { oldValue, newValue in
//                            _ = viewModel.getCost()
//                            keyboardIsDismiss = false
//                        }
                }
            }
            
            HStack {
                Picker("", selection: $electricityChip) {
                    ForEach(electricityChips, id: \.self) { chip in
                        Text("\(viewModel.doubleForrmat(doubleValue: chip))")
                            .tag(chip)
                    }
                }.pickerStyle(WheelPickerStyle())
                    .onChange(of: electricityChip) { oldValue, newValue in
                        viewModel.selectedElectricityChip = newValue
                        viewModel.handleConsumption()
                        keyboardIsDismiss = false
                    }
                Text("الشريحة")
            }.frame(height: 100)
            
            HStack {
                Text("\(viewModel.formattedCost) ريال ")
//                    .onChange(of: viewModel.cost) { oldValue, newValue in
//                        _ = viewModel.getCostWithTax()
//                        keyboardIsDismiss = false
//                    }
                Text("عرض قيمة التكلفة")
            }
            
            HStack {
                Picker("", selection: $cutterCapacity) {
                    ForEach(cutterCapacities, id: \.self) { capacity in
                        Text("\(viewModel.doubleForrmat(doubleValue: capacity))")
                            .tag(capacity)
                    }
                }.pickerStyle(WheelPickerStyle())
                    .onChange(of: cutterCapacity) { oldValue, newValue in
                        viewModel.selectedCutterCapacity = newValue
                        viewModel.handleConsumption()
                    }
                Text("سعة القاطع")
            }.frame(height: 100)
            
            HStack {
                Text("\(viewModel.costWithTax) ريال")
                    .fixedSize(horizontal: true, vertical: false)
//                    .onChange(of: viewModel.selectedCutterCapacity) { oldValue, newValue in
//                        _ = viewModel.getCostWithTax()
//                        keyboardIsDismiss = false
//                    }
                Text("قيمة التكلفة مع رسوم تكلفة العداد")
            }.padding()
            
            HStack {
                Text("\(viewModel.tax) ريال ")
                Text("الضريبة")
//                    .onChange(of: viewModel.costWithTax) { oldValue, newValue in
//                        _ = viewModel.getTax()
//                        keyboardIsDismiss = false
//                    }
            }.padding()
            
            HStack {
                Text("\(viewModel.total) ريال ")
                Text("الاجمالي")
//                    .onChange(of: viewModel.tax) { oldValue, newValue in
//                        _ = viewModel.getTotal()
//                        keyboardIsDismiss = false
//                    }
            }.padding()
        }.padding()
    }
}
