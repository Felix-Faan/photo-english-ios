import SwiftUI

@main
struct PhotoEnglishApp: App {
    @StateObject private var store = Store()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .preferredColorScheme(.dark)
        }
    }
}

extension Color {
    /// 深色近黑綠背景
    static let appBackground = Color(red: 0.051, green: 0.071, blue: 0.047) // #0d120c
    /// 黃綠主色
    static let appAccent = Color(red: 0.784, green: 0.839, blue: 0.290) // #c8d64a
    /// 卡片背景
    static let appCard = Color(red: 0.102, green: 0.129, blue: 0.094)
}
