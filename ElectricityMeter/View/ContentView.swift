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
    @State private var screenshotImage: UIImage?
    @State private var isSheetPresented = false
    private var electricityChips: [Double] = [0.18, 0.30]
    private var cutterCapacities: [Double] = [5.0, 7.5, 10.5, 11.0 , 12.5 , 15.0]
    private let screenWidth = UIScreen.main.bounds.width
    
    var body: some View {
        GeometryReader { geometry in
            VStack {
                Text("حساب تكلفة العداد")
                    .bold()
                    .padding(.leading, screenWidth - 170)
                    .fixedSize(horizontal: true, vertical: false)
                HStack {
                    Image(systemName: "trash.circle")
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
                .padding(.bottom, 20)
                .padding(.leading, screenWidth - 100)
                .sheet(isPresented: $isSheetPresented) {
                    ShareSheet(items: [screenshotImage as Any])
                }
            }
            .frame(width: UIScreen.main.bounds.width, height: 60)
            .padding(.top, 40)
            .background(Color.fromRGB(red: 255, green: 165, blue: 73))
            
            VStack {
                VStack(alignment: .center) {
                    Text("القراءة الحالية لعداد الشقة الاولى")
                        .padding(.leading, screenWidth - 250)
                        .fixedSize(horizontal: true, vertical: false)
                    TextField("0.0", text: $viewModel.currentReadingText)
                    .textFieldStyle(.roundedBorder)
                    .focused($keyboardIsDismiss)
                    .onChange(of: viewModel.currentReadingText) { oldValue, newValue in
                        let filtered = newValue.filter { $0.isWholeNumber }
                        viewModel.currentReadingText = String(filtered.prefix(6))
                        viewModel.readingsForMeters.currentReading = Double(newValue) ?? 0.0
                    }
                    
                    Text("القراءة السابقة لعداد الشقة الاولى")
                        .fixedSize(horizontal: true, vertical: false)
                        .padding(.leading, screenWidth - 250)
                    
                    TextField("0.0", text: $viewModel.previousReadingText)
                        .textFieldStyle(.roundedBorder)
                        .focused($keyboardIsDismiss)
                        .onChange(of: viewModel.previousReadingText) { oldValue, newValue in
                            let filtered = newValue.filter { $0.isWholeNumber }
                            viewModel.previousReadingText = String(filtered.prefix(6))
                            viewModel.readingsForMeters.previousReading = Double(newValue) ?? 0.0
                        }
                    if viewModel.errorMessage != nil {
                        Text("\(viewModel.errorMessage ?? "")")
                            .foregroundColor(.red)
                    }
                }
                .padding(.top, 100)
                .onChange(of: viewModel.readingsForMeters) { oldValue, newValue in
                    viewModel.handleConsumption()
                }
                .keyboardType(.numberPad)
                .toolbar {
                    ToolbarItemGroup(placement: .keyboard) {
                        Spacer()
                        Button("Done") {
                            keyboardIsDismiss = false
                        }
                    }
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
                    Text("استهلاك الشريحة")
                        .fixedSize(horizontal: true, vertical: false)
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
                    Text("رسوم الخدمة")
                        .fixedSize(horizontal: true, vertical: false)
                }.frame(height: 100)
                
                VStack {
                    Text("كمية استهلاك الوحدات")
                        .fixedSize(horizontal: true, vertical: false)
                        .padding(.leading, screenWidth - 90)
                        .padding(.top, 10)
                        .bold()
                    Text("\(viewModel.consumption_Amount_For_Main_Meter_String ?? "")")
                        .padding(.leading, screenWidth - 100)
                    Text("عرض قيمة التكلفة")
                        .fixedSize(horizontal: true, vertical: false)
                        .padding(.leading, screenWidth - 180)
                        .bold()
                    Text("\(viewModel.formattedCost) ريال ")
                        .padding(.leading, screenWidth - 125)
                    Text("قيمة التكلفة مع رسوم تكلفة العداد")
                        .bold()
                        .fixedSize(horizontal: true, vertical: false)
                        .padding(.leading, screenWidth - 290)
                    Text("\(viewModel.formattedCostWithTax) ريال")
                        .padding(.leading, screenWidth - 130)
                    Text("الضريبة")
                        .bold()
                        .padding(.leading, screenWidth - 110)
                        .fixedSize(horizontal: true, vertical: false)
                    Text("\(viewModel.formattedTax) ريال")
                        .padding(.leading, screenWidth - 130)
                    Text("الاجمالي")
                        .bold()
                        .padding(.leading, screenWidth - 110)
                        .fixedSize(horizontal: true, vertical: false)
                    Text("\(viewModel.formattedTotal) ريال ")
                        .padding(.leading, screenWidth - 130)
                        .padding(.bottom, 10)
                }
                .frame(maxWidth: .infinity)
                .foregroundColor(.black)
                .background(Color.fromRGB(red: 245, green: 242, blue: 237))
                .cornerRadius(10)
            }
            .padding()
        }.ignoresSafeArea(.keyboard, edges: .all)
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
