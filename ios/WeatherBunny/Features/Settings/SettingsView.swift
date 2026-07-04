import SwiftUI

struct SettingsView: View {
    @AppStorage("unit") private var unit = "c"
    @AppStorage("pushHour") private var pushHour = 8
    @AppStorage("defaultCity") private var defaultCity = "Beijing"

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        SettingIcon(emoji: "°", color: WBTheme.sky)
                        Picker("温度单位", selection: $unit) {
                            Text("摄氏 °C").tag("c")
                            Text("华氏 °F").tag("f")
                        }
                        .pickerStyle(.segmented)
                    }
                    HStack {
                        SettingIcon(emoji: "🏙", color: WBTheme.violet)
                        TextField("默认城市", text: $defaultCity)
                    }
                } header: {
                    Text("通用")
                } footer: {
                    Text("单位与默认城市在下次回到「今天」页时生效")
                }
                Section("每日穿搭提醒") {
                    HStack {
                        SettingIcon(emoji: "🕗", color: WBTheme.sun)
                        Stepper("推送时间:\(pushHour):00", value: $pushHour, in: 0...23)
                    }
                }
                Section {
                    HStack {
                        SettingIcon(emoji: "🐰", color: WBTheme.mint)
                        LabeledContent("版本", value: "0.7.0")
                    }
                }
            }
            .navigationTitle("设置")
        }
    }
}

struct SettingIcon: View {
    let emoji: String
    let color: Color

    var body: some View {
        Text(emoji)
            .font(.system(size: 14))
            .frame(width: 28, height: 28)
            .background(color, in: RoundedRectangle(cornerRadius: 9))
            .foregroundStyle(.white)
    }
}
