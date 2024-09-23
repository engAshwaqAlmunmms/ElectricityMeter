//
//  ContentView.swift
//  ElectricityMeter
//
//  Created by Ashwaq Alghamdi on 16.08.2024.
//

import SwiftUI

struct ContentView: View {
    
    @FocusState private var keyboardIsDismiss: Bool
    @StateObject private var viewModel = ViewModel()
    private var electricityChips: [Double] = [0.18, 0.30]
    private var cutterCapacities: [Double] = [15.0, 12.5, 11.0, 10.5, 7.5, 5.0]
    @State private var image: UIImage?
    
    var body: some View {
        
        VStack {
            HStack {
                Image(systemName: "plus.circle")
                    .resizable()
                    .symbolEffect(.pulse, value: 0)
                    .frame(width: 25, height: 25)
                    .foregroundColor(.brown)
                    .onTapGesture {
                        viewModel.clearField()
                    }
                Image(systemName: "square.and.arrow.up.circle")
                    .resizable()
                    .symbolEffect(.pulse, value: 0)
                    .frame(width: 25, height: 25)
                    .foregroundColor(.brown)
                    .onTapGesture {
                        takeScreenshot()
                    }
            }.padding(.trailing, 350)
            
            VStack(alignment: .center) {
                Text("القراءة الحالية لعداد الشقة الاولى")
                    .padding(.leading, 180)
                    .foregroundColor(.brown)

                TextField("", value: $viewModel.readingsForMeters.currentReading,
                          format: .number)
                .keyboardType(.decimalPad)
                .textFieldStyle(.roundedBorder)
                .focused($keyboardIsDismiss)
                Text("القراءة السابقة لعداد الشقة الاولى")
                    .padding(.leading, 170)
                    .foregroundColor(.brown)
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
                        .fixedSize(horizontal: true, vertical: false)
                        .foregroundColor(.red)
                        .padding(.leading, 50)
                } else if let consumptionAmount = viewModel.consumption_Amount_For_Main_Meter_String {
                    Text("\(consumptionAmount)")
                    Text("وحدة")
                        .foregroundColor(.brown)
                }
            }.padding(.leading, 290)
                .padding()
            
            HStack {
                Picker("", selection: $viewModel.electricityChip) {
                    ForEach(electricityChips, id: \.self) { chip in
                        Text("\(viewModel.doubleForrmat(doubleValue: chip))")
                            .tag(chip)
                    }
                }.pickerStyle(WheelPickerStyle())
                    .onChange(of: viewModel.electricityChip) { oldValue, newValue in
                        viewModel.selectedElectricityChip = newValue
                        viewModel.handleConsumption()
                        keyboardIsDismiss = false
                    }
                Text("الشريحة")
                    .foregroundColor(.brown)
            }.frame(height: 100)
            
            HStack {
                Text("\(viewModel.formattedCost) ريال ")
                Text("عرض قيمة التكلفة")
                    .fixedSize(horizontal: true, vertical: false)
                    .foregroundColor(.brown)
            }.padding(.leading, 150)
                .padding()
            
            HStack {
                Picker("", selection: $viewModel.cutterCapacity) {
                    ForEach(cutterCapacities, id: \.self) { capacity in
                        Text("\(viewModel.doubleForrmat(doubleValue: capacity))")
                            .tag(capacity)
                    }
                }.pickerStyle(WheelPickerStyle())
                    .onChange(of: viewModel.cutterCapacity) { oldValue, newValue in
                        viewModel.selectedCutterCapacity = newValue
                        viewModel.handleConsumption()
                    }
                Text("سعة القاطع")
                    .foregroundColor(.brown)
            }.frame(height: 100)
            
            HStack {
                Text("\(viewModel.costWithTax) ريال")
                    .fixedSize(horizontal: true, vertical: false)
                Text("قيمة التكلفة مع رسوم تكلفة العداد")
                    .foregroundColor(.brown)
            }.padding()
            
            HStack {
                Text("\(viewModel.tax) ريال ")
                Text("الضريبة")
                    .foregroundColor(.brown)
            }.padding(.leading, 170)
                .padding()
            HStack {
                Text("\(viewModel.total) ريال ")
                Text("الاجمالي")
                    .foregroundColor(.brown)
            }.padding(.leading, 170)
                .padding()
            
        }
        .padding()
        .padding(.bottom, 100)
    }
    
    private func takeScreenshot() {
        guard let windowScene = UIApplication.shared.connectedScenes
            .first as? UIWindowScene,
              let window = windowScene.windows.first else {
            return
        }
        
        let renderer = UIGraphicsImageRenderer(size: window.bounds.size)
        let image = renderer.image { context in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }
        
        self.image = image
        saveToPhotoLibrary(image: image)
    }
    
    func saveToPhotoLibrary(image: UIImage) {
        let imageSaver = ImageSaver()
        imageSaver.completionHandler = { error in
            if let error = error {
                print("Error saving image: \(error.localizedDescription)")
            } else {
                print("Image saved successfully")
            }
        }
        imageSaver.save(image: image)
    }
}
