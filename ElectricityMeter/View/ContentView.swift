//
//  ContentView.swift
//  ElectricityMeter
//
//  Created by Ashwaq Alghamdi on 16.08.2024.
//

import SwiftUI

struct ContentView: View {
    
    @StateObject private var viewModel = ViewModel()
    @State private var screenshotImage: UIImage?
    @State private var isSheetPresented = false
    private var electricityChips: [Double] = [0.18, 0.30]
    private let screenWidth = UIScreen.main.bounds.width
    @State private var openFirstImage = false
    @State private var openSecondImage = false
    @State private var openThirdImage = false
    
    var body: some View {
        VStack {
            VStack(alignment: .trailing) {
                Text("حساب تكلفة العداد الأضافي")
                    .bold()
                    .fixedSize(horizontal: true, vertical: false)
                HStack {
                    Image(systemName: "trash.circle")
                        .resizable()
                        .frame(width: 25, height: 25)
                        .onTapGesture {
                            viewModel.clearField()
                        }
                    Image(systemName: "square.and.arrow.up.circle")
                        .resizable()
                        .frame(width: 25, height: 25)
                        .onTapGesture {
                            isSheetPresented = true
                        }
                        .fullScreenCover(isPresented: $isSheetPresented) {
                            ShareSheet(items: [takeScreenshot(), formattedDate()])
                        }
                }
                .padding(.bottom, 20)
                .padding(.leading, screenWidth - 100)
            }
            .frame(width: UIScreen.main.bounds.width + 2, height: 60)
            .padding(.top, 60)
            .background(Color.fromRGB(red: 255, green: 165, blue: 73))
            .blur(radius: openFirstImage || openSecondImage || openThirdImage ? 10: 0)
            List {
                VStack {
                    VStack(alignment: .trailing) {
                        HStack {
                            Image(systemName: "questionmark.circle.fill")
                                .frame(width: 15, height: 15)
                                .onTapGesture {
                                    dismissKeyboard()
                                    openThirdImage.toggle()
                                }
                            Text("تكلفة الفاتورة الشهرية للعدادين")
                                .fixedSize(horizontal: true, vertical: false)
                        }
                        TextField("0.0", text: $viewModel.billMetersText)
                            .textFieldStyle(.roundedBorder)
                            .onChange(of: viewModel.billMetersText) { newValue in
                                viewModel.billMetersText = newValue.replacingOccurrences(of: ",", with: ".")
                            }
                        Text("القراءة الحالية للعداد الاضافي")
                            .fixedSize(horizontal: true, vertical: false)
                        
                        TextField("0.0", text: $viewModel.currentReadingText)
                            .textFieldStyle(.roundedBorder)
                            .onChange(of: viewModel.currentReadingText) { newValue in
                                let filtered = newValue.filter { $0.isWholeNumber }
                                viewModel.currentReadingText = String(filtered.prefix(6))
                                viewModel.readingsForMeters.currentReading = Double(newValue) ?? 0.0
                            }
                        Text("القراءة السابقة للعداد الاضافي")
                            .fixedSize(horizontal: true, vertical: false)
                        TextField("0.0", text: $viewModel.previousReadingText)
                            .textFieldStyle(.roundedBorder)
                            .onChange(of: viewModel.previousReadingText) { newValue in
                                let filtered = newValue.filter { $0.isWholeNumber }
                                viewModel.previousReadingText = String(filtered.prefix(6))
                                viewModel.readingsForMeters.previousReading = Double(newValue) ?? 0.0
                            }
                        if viewModel.errorMessage != nil && !viewModel.previousReadingText.isEmpty {
                            Text("\(viewModel.errorMessage ?? "")")
                                .foregroundColor(.red)
                        }
                        
                        HStack {
                            Image(systemName: "questionmark.circle.fill")
                                .frame(width: 15, height: 15)
                                .onTapGesture {
                                    dismissKeyboard()
                                    openSecondImage.toggle()
                                }
                            Text("خدمة العداد")
                                .fixedSize(horizontal: true, vertical: false)
                        }
                        
                        TextField("0.0", text: $viewModel.cutterCapacityText)
                            .textFieldStyle(.roundedBorder)
                            .onChange(of: viewModel.cutterCapacityText) { newValue in
                                _ = newValue.filter { $0.isWholeNumber }
                                viewModel.cutterCapacity = Double(newValue) ?? 0.0
                                viewModel.handleConsumption()
                            }
                    }
                    .onChange(of: viewModel.readingsForMeters) { newValue in
                        viewModel.handleConsumption()
                    }
                    .keyboardType(.decimalPad)
                    .toolbar {
                        ToolbarItem(placement: .keyboard) {
                            Button("Done") {
                                dismissKeyboard()
                            }.frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .padding([.leading, .trailing])
                    HStack {
                        Picker("", selection: $viewModel.electricityChip) {
                            ForEach(electricityChips, id: \.self) { chip in
                                Text("\(viewModel.doubleForrmat(doubleValue: chip))")
                                    .tag(chip)
                            }
                        }
                        .pickerStyle(WheelPickerStyle())
                        .onChange(of: viewModel.electricityChip) { newValue in
                            viewModel.selectedElectricityChip = newValue
                            viewModel.handleConsumption()
                        }
                        .padding(.leading, 15)
                        Image(systemName: "questionmark.circle.fill")
                            .frame(width: 15, height: 15)
                            .onTapGesture {
                                dismissKeyboard()
                                openFirstImage.toggle()
                            }
                        Text("استهلاك الشريحة")
                            .fixedSize(horizontal: true, vertical: false)
                            .padding(.trailing)
                    }
                    .frame(width: screenWidth, height: 100)
                    .padding([.leading, .trailing])
                    
                    VStack(alignment: .trailing) {
                        Text("كمية استهلاك الوحدات")
                            .fontWeight(.semibold)
                            .font(.system(size: 20))
                        Text("\(viewModel.consumption_Amount_For_Main_Meter_String ?? "")")
                        Text("عرض قيمة التكلفة")
                            .fontWeight(.semibold)
                            .font(.system(size: 20))
                        Text("\(viewModel.formattedCost) ريال ")
                        Text("قيمة التكلفة مع رسوم تكلفة العداد")
                            .fontWeight(.semibold)
                            .font(.system(size: 20))
                        Text("\(viewModel.formattedCostWithTax) ريال")
                        Text("الضريبة")
                            .fontWeight(.semibold)
                            .font(.system(size: 20))
                        Text("\(viewModel.formattedTax) ريال")
                        Text("الاجمالي")
                            .fontWeight(.semibold)
                            .font(.system(size: 20))
                        Text("\(viewModel.formattedTotal) ريال ")
                        Text("‎اجمالي التكلفة للعداد الاضافي")
                            .fontWeight(.semibold)
                            .font(.system(size: 20))
                        Text("\(viewModel.formattedTotalCostForOtherMeter) ريال ")
                    }
                    .frame(width: UIScreen.main.bounds.width - 50, alignment: .trailing)
                    .foregroundColor(.black)
                    .background(Color.fromRGB(red: 245, green: 242, blue: 237))
                    .cornerRadius(10)
                }.frame(width: screenWidth)
                    .blur(radius: openFirstImage || openSecondImage || openThirdImage ? 10: 0)
                    .listRowSeparator(.hidden)
            }
            .listStyle(.plain)
            .overlay {
                if openFirstImage {
                    helperImages(helpImage: UIImage(named: "secondImage")!)
                }else if openSecondImage {
                    helperImages(helpImage: UIImage(named: "firstImage")!)
                } else if openThirdImage {
                    helperImages(helpImage: UIImage(named: "thirdImage")!)
                }
            }
        }
        .ignoresSafeArea()
    }
    
    func helperImages(helpImage: UIImage) -> some View {
        VStack {
            Image(uiImage: helpImage)
                .resizable()
                .frame(width: UIScreen.main.bounds.width - 50, height: UIScreen.main.bounds.width - 50)
                .cornerRadius(10)
            
            Image(systemName: "xmark.circle.fill")
                .resizable()
                .frame(width: 35, height: 35)
                .foregroundColor(.black)
                .onTapGesture {
                    openFirstImage = false
                    openSecondImage = false
                    openThirdImage = false
                }
        }
    }
    
    func formattedDate() -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd/MM/yyyy"
        return dateFormatter.string(from: Date())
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
    
    func dismissKeyboard() {
        UIApplication.shared.windows.filter {$0.isKeyWindow}.first?.endEditing(true)
    }
}

public extension Color {
    static func fromRGB(red: Double, green: Double, blue: Double, opacity: Double = 255) -> Color {
        Color(red: red/255, green: green/255, blue: blue/255, opacity: opacity/255)
    }
}
