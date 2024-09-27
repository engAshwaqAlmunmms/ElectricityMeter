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
    @State var screenshotImage: UIImage?
    @State private var isSheetPresented = false
    
    var body: some View {
        VStack {
            Text("حساب تكلفة العداد")
                .bold()
                .padding(.leading, 260)
            HStack {
                Image(systemName: "plus.circle")
                    .resizable()
                    .symbolEffect(.pulse, value: 0)
                    .frame(width: 25, height: 25)
                    .onTapGesture {
                        viewModel.clearField()
                    }
                Image(systemName: "square.and.arrow.up.circle")
                    .resizable()
                    .symbolEffect(.pulse, value: 0)
                    .frame(width: 25, height: 25)
                    .onTapGesture {
                        screenshotImage = takeScreenshot()
                        isSheetPresented = true
                    }
            }
            .padding(.leading, 330)
            .sheet(isPresented: $isSheetPresented) {
                ShareSheet(items: [screenshotImage])
            }
        }
        .frame(minWidth: 100, maxWidth: .infinity, minHeight: 100, maxHeight: .infinity)
        .padding(.top, 30)
        .background(Color.fromRGB(red: 255, green: 165, blue: 73))
        
        VStack {
            VStack(alignment: .center) {
                Text("القراءة الحالية لعداد الشقة الاولى")
                    .padding(.leading, 180)
                TextField("", value: $viewModel.readingsForMeters.currentReading,
                          format: .number)
                .textFieldStyle(.roundedBorder)
                .focused($keyboardIsDismiss)
                Text("القراءة السابقة لعداد الشقة الاولى")
                    .padding(.leading, 170)
                TextField("", value: $viewModel.readingsForMeters.previousReading, format: .number)
                    .textFieldStyle(.roundedBorder)
                    .focused($keyboardIsDismiss)
            }.onChange(of: viewModel.readingsForMeters) { oldValue, newValue in
                viewModel.handleConsumption()
            }
            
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
            }.frame(height: 100)
            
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
                        keyboardIsDismiss = false
                    }
                Text("سعة القاطع")
            }.frame(height: 100)
            
            VStack {
                Text("وحدة")
                    .padding(.leading, 325)
                    .padding(.top, 10)
                    .bold()
                Text("\(viewModel.consumption_Amount_For_Main_Meter_String ?? "")")
                    .padding(.leading, 340)
                Text("عرض قيمة التكلفة")
                    .padding(.leading, 235)
                    .bold()
                Text("\(viewModel.formattedCost) ريال ")
                    .padding(.leading, 300)
                Text("قيمة التكلفة مع رسوم تكلفة العداد")
                    .bold()
                    .fixedSize(horizontal: true, vertical: false)
                    .padding(.leading, 120)
                Text("\(viewModel.costWithTax) ريال")
                    .padding(.leading, 250)
                Text("الضريبة")
                    .bold()
                    .padding(.leading, 300)
                Text("\(viewModel.tax) ريال")
                    .padding(.leading, 250)
                Text("الاجمالي")
                    .bold()
                    .padding(.leading, 300)
                Text("\(viewModel.total) ريال ")
                    .padding(.leading, 250)
                    .padding(.bottom, 10)
            }
            .frame(maxWidth: .infinity)
            .foregroundColor(.black)
            .background(Color.fromRGB(red: 245, green: 242, blue: 237))
            .cornerRadius(10)
        }
        .padding()
        .padding(.bottom, 50)
    }
    
    private func takeScreenshot() -> UIImage {
        guard let windowScene = UIApplication.shared.connectedScenes
            .first as? UIWindowScene,
              let window = windowScene.windows.first else {
            print("Failed to get window")
            return UIImage()
        }
        
        let renderer = UIGraphicsImageRenderer(size: window.bounds.size)
        let image = renderer.image { context in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }
        saveToPhotoLibrary(image: image)
        return image
    }
    
    func saveToPhotoLibrary(image: UIImage) {
        UIImageWriteToSavedPhotosAlbum(image, self, nil, nil)
    }
}

public extension Color {
    static func fromRGB(red: Double, green: Double, blue: Double, opacity: Double = 255) -> Color {
        Color(red: red/255, green: green/255, blue: blue/255, opacity: opacity/255)
    }
}

