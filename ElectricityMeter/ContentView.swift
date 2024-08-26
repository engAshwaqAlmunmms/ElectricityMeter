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
    
    @State var theـCurrent_Reading_Of_The_Meter_In_The_Second_Apartment: Double = 0.0
    @State var theـCurrent_Reading_Of_The_Meter_In_The_Second_Apartment_Text: String = ""

    @State var consumption_Amount_For_Main_Meter: Double = 0.0
    
    @State var consumption_Value_Without_Tax: Double = 0.0
    @State var consumption_Value_Including_Tax: Double = 0.0
    @State var consumption_Value_Including_Tax_String: String = ""

    @State var value_Tax: Double = 0.0
    @State var value_Tax_string: String = ""

    
    @State var consumption_Amount_For_The_First_Apartment_Meter: Double = 0.0
    @State var consumption_Amount_For_The_First_Apartment_Meter_string: String = ""

    @State var consumption_Amount_For_The_Second_Apartment_Meter: Double = 0.0
    @State var consumption_Amount_For_The_Second_Apartment_Meter_string: String = ""

    @State var required_Percentage_Of_The_First_Apartment: Double = 0.0
    @State var required_Percentage_Of_The_Second_Apartment: Double = 0.0
    
    @State var amount_Required_For_The_First_Apartment: Double = 0.0
    @State var amount_Required_For_The_First_Apartment_text: String = ""

    @State var amount_Required_For_The_Second_Apartment: Double = 0.0
    @State var amount_Required_For_The_Second_Apartment_text: String = ""

    @State var total: Double = 0.0
    @State var totalـstring: String = ""
    @State var percent_First_Apartment : Double = 0.0
    @State var percent_Second_Apartment : Double = 0.0

    @State var percent_First_Apartment_string : String = ""
    @State var percent_Second_Apartment_string : String = ""

    var body: some View {
        VStack {
            
            Text("القراءة السابقة لعداد الشقة الاولى")
            TextField("write..", value: $theـPreviousـReading_Of_The_Meter_In_The_First_Apartment,
                      format: .number)
            .keyboardType(.decimalPad)

            Text("القراءة الحالية لعداد الشقة الاولى")
            TextField("write..", value: $theـCurrent_Reading_Of_The_Meter_In_The_First_Apartment,
                      format: .number)
            .keyboardType(.decimalPad)

//            Button("القراءة الحالية لعداد الشقة الثانية ") {
//                theـCurrent_Reading_Of_The_Meter_In_The_Second_Apartment_Text = get_theـCurrent_Reading_Of_The_Meter_In_The_Second_Apartment()
//            }
//            Text(theـCurrent_Reading_Of_The_Meter_In_The_Second_Apartment_Text)

            Text("كمية الاستهلاك للعداد الرئيسي")
            TextField("write..", value: $consumption_Amount_For_Main_Meter,
                      format: .number)
            .keyboardType(.decimalPad)

            Text("قيمة الاستهلاك بدون ضريبة")
            TextField("write..", value: $consumption_Value_Without_Tax,
                      format: .number)
            .keyboardType(.decimalPad)
            .onChange(of: consumption_Value_Without_Tax) { oldValue, newValue in
                self.consumption_Value_Including_Tax_String = get_consumption_Value_Including_Tax()
                self.value_Tax_string = get_Tax()
            }
        
            Text("قيمة الاستهلاك شامل الضريبة")
            Text(consumption_Value_Including_Tax_String)
                .foregroundColor(.green)
            
            Text("ضريبة الاستهلاك")
            Text(value_Tax_string)
            
            Button("عرض كمية الاستهلاك للفترة / الشقة الاولى") {
                consumption_Amount_For_The_First_Apartment_Meter_string = get_Consumption_Amount_For_The_First_Apartment_Meter()
            }
            

            Text(consumption_Amount_For_The_First_Apartment_Meter_string)


            Button("عرض كمية الاستهلاك للفترة / الشقة الثانية") {
                consumption_Amount_For_The_Second_Apartment_Meter_string = get_Consumption_Amount_For_The_Second_Apartment_Meter()
            }
            
            Text(consumption_Amount_For_The_Second_Apartment_Meter_string)
           
            Button("النسبة المئوية المطلوبة من الشقة الاولى") {
                percent_First_Apartment = consumption_Amount_For_The_First_Apartment_Meter * 100 / consumption_Amount_For_Main_Meter
                percent_First_Apartment_string = String(percent_First_Apartment)
            }
            
            Text(percent_First_Apartment_string)
            
            Button("النسبة المئوية المطلوبة من الشقة الثانية") {
                percent_Second_Apartment = consumption_Amount_For_The_Second_Apartment_Meter * 100 / consumption_Amount_For_Main_Meter
                percent_Second_Apartment_string = String(percent_Second_Apartment)
            }
            
            Text(percent_Second_Apartment_string)

            Button("عرض المبلغ المطلوب للشقة الاولى") {
                amount_Required_For_The_First_Apartment_text = getAmount_Required_For_The_First_Apartment()
            }
        
            Text(amount_Required_For_The_First_Apartment_text)

            Button("المبلغ المطلوب للشقة الثانية") {
                amount_Required_For_The_Second_Apartment_text = getAmount_Required_For_The_Second_Apartment()
            }
           
            Text(amount_Required_For_The_Second_Apartment_text)

            Button("المبلغ الاجمالي") {
                totalـstring = getTotel()
            }
           
            Text(totalـstring)
                .foregroundColor(.yellow)
            
            
            Text("خدمة العداد شامل الضريبه ١٧.٢٥")

        }
        .padding()
    }
}

extension ContentView {
    
//    func get_theـCurrent_Reading_Of_The_Meter_In_The_Second_Apartment() -> String{
//// كمية الاستهلاك لعداد الرئيسي - القراءة الحالية لعداد الشقة الاولى
//        theـCurrent_Reading_Of_The_Meter_In_The_Second_Apartment = consumption_Amount_For_Main_Meter - theـCurrent_Reading_Of_The_Meter_In_The_First_Apartment
//        return String(theـCurrent_Reading_Of_The_Meter_In_The_Second_Apartment)
//    }
    
    func get_consumption_Value_Including_Tax() -> String {
        /// قيمة الاستهلاك بدون  ضريبه في ١٥ بالمية
        self.consumption_Value_Including_Tax = consumption_Value_Without_Tax * 0.15 + consumption_Value_Without_Tax
        return String(consumption_Value_Including_Tax)
    }
    
    func get_Tax() -> String {
        /// قيمة الاستهلاك بدون  ضريبه في ١٥ بالمية
        self.value_Tax = consumption_Value_Without_Tax * 0.15
        return String(value_Tax)
    }
    
    func get_Consumption_Amount_For_The_First_Apartment_Meter() -> String {
        /// القراءة الحالية لعداد الشقة الاولى ناقص القراءة السابقة للشقه ١
            self.consumption_Amount_For_The_First_Apartment_Meter = self.theـCurrent_Reading_Of_The_Meter_In_The_First_Apartment - theـPreviousـReading_Of_The_Meter_In_The_First_Apartment
        return String(consumption_Amount_For_The_First_Apartment_Meter)
    }
    
    func get_Consumption_Amount_For_The_Second_Apartment_Meter() -> String {
        /// القراءة الحالية لعداد الشقة الاولئ ناقص كمية الاستهلاك للعداد الرئيسي
        self.consumption_Amount_For_The_Second_Apartment_Meter = self.consumption_Amount_For_Main_Meter - consumption_Amount_For_The_First_Apartment_Meter
        return String(consumption_Amount_For_The_Second_Apartment_Meter)
    }
    
    func getAmount_Required_For_The_First_Apartment() -> String {
        /// قيمة الاستهلاك شامل الضريبه في النسبة المطلوبه للشقه الاولى زايد ٨.٦٢٥
        self.amount_Required_For_The_First_Apartment = self.consumption_Value_Including_Tax * (percent_First_Apartment / 100) + 8.625
        return String(amount_Required_For_The_First_Apartment)
    }
    
    func getAmount_Required_For_The_Second_Apartment() -> String {
        /// قيمة الاستهلاك شامل الضريبه في النسبة المطلوبه للشقه الالثانية  زايد ٨.٦٢٥
        self.amount_Required_For_The_Second_Apartment = self.consumption_Value_Including_Tax * ( percent_Second_Apartment / 100 ) + 8.625
        return String(amount_Required_For_The_Second_Apartment)
    }
    
    func getTotel() -> String {
        ///المبلغ المطلوب من الشقة الاولى + المبلغ المطلوب من الشقة الثانية
        self.total = self.amount_Required_For_The_First_Apartment + self.amount_Required_For_The_Second_Apartment
        return String(total)
    }
}
