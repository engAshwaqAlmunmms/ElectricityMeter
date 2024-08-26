//
//  ContentView.swift
//  ElectricityMeter
//
//  Created by Ashwaq Alghamdi on 16.08.2024.
//

import SwiftUI

struct ContentView: View {
    
    @State var theـPreviousـReading_Of_The_Meter_In_The_First_Apartment: Double = 0.0
    @State var theـCurrent_Reading_Of_The_Meter_In_The_First_Apartment: Double = 0.0
    @State var consumption_Amount_For_Main_Meter: Double = 0.0
    @State var cost: Double = 0.0
    @State var costWithTax: Double = 0.0
    @State var total: Double = 0.0
    
    var body: some View {
        VStack(alignment: .center) {
            
            Text("القراءة السابقة لعداد الشقة الاولى")
            TextField("", value: $theـPreviousـReading_Of_The_Meter_In_The_First_Apartment, format: .number)
                .padding(.leading, 160)
            
            Text("القراءة الحالية لعداد الشقة الاولى")
            TextField("", value: $theـCurrent_Reading_Of_The_Meter_In_The_First_Apartment,
                      format: .number)
            .padding(.leading, 160)
            
            VStack(alignment: .trailing) {
                
                HStack {
                    Text(getTheAmountOfConsumption())
                    Button("عرض كمية الاستهلاك للعداد الاضافي") {
                        _ = getTheAmountOfConsumption()
                    }
                }
                HStack {
                    Text(getCost())
                    Button("عرض قيمة التكلفة") {
                        _ = getCost()
                    }
                }
                
                HStack {
                    Text(getCostWithTax())
                    Button("عرض قيمة التكلفة مع الرسوم") {
                        _ = getCostWithTax()
                    }
                }
                
                HStack {
                    Text(getTotal())
                    Button("الاجمالي") {
                        _ = getTotal()
                    }
                }
            }.padding()
        }
        .padding()
    }
}

extension ContentView {
    
    func getTheAmountOfConsumption() -> String {
        consumption_Amount_For_Main_Meter = theـPreviousـReading_Of_The_Meter_In_The_First_Apartment - theـCurrent_Reading_Of_The_Meter_In_The_First_Apartment
        return String(consumption_Amount_For_Main_Meter)
    }
    
    func getCost() -> String {
        cost = consumption_Amount_For_Main_Meter * 0.18
        return String(cost)
    }
    
    func getCostWithTax() -> String {
        costWithTax = cost * 8.5
        return String(costWithTax)
    }
    
    func getTotal() -> String {
        total = costWithTax * 0.15
        return String(total)
    }
    
}

#Preview {
    ContentView()
}

