import SwiftUI

struct SettingsView: View {
    @AppStorage("unit") private var unit = "c"
    @AppStorage("pushHour") private var pushHour = 8
    @AppStorage("defaultCity") private var defaultCity = "Beijing"

    var body: some View {
        NavigationStack {
            Form {
                Section("单位") {
                    Picker("温度单位", selection: $unit) {
                        Text("摄氏 °C").tag("c")
                        Text("华氏 °F").tag("f")
                    }
                    .pickerStyle(.segmented)
                }
                Section("每日提醒") {
                    Stepper("推送时间:\(pushHour):00", value: $pushHour, in: 0...23)
                }
                Section("默认城市") {
                    TextField("城市", text: $defaultCity)
                }
                Section {
                    LabeledContent("版本", value: "0.6.0")
                }
            }
            .navigationTitle("设置")
        }
    }
}
