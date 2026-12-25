import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: Store

    @State private var apiKeyInput: String = ""
    @State private var modelInput: String = ""
    @State private var savedMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SecureField("貼入 Gemini API Key", text: $apiKeyInput)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    Button("保存 API Key") {
                        KeychainStore.saveAPIKey(apiKeyInput)
                        savedMessage = apiKeyInput.trimmingCharacters(in: .whitespaces).isEmpty
                            ? "已清除 API Key"
                            : "已保存到 Keychain"
                    }
                    if let savedMessage {
                        Text(savedMessage)
                            .font(.footnote)
                            .foregroundStyle(Color.appAccent)
                    }
                } header: {
                    Text("Gemini API Key")
                } footer: {
                    Text("Key 只存在你手機的 Keychain 裡，不會上傳到任何服務器（調用 Gemini 時除外）。")
                }

                Section("如何獲取免費 API Key") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("1. 用瀏覽器打開 Google AI Studio（aistudio.google.com）")
                        Text("2. 用 Google 帳號登入，點左側「Get API key」")
                        Text("3. 點「Create API key」，複製生成的 key")
                        Text("4. 回到這裡貼上並保存")
                        Text("免費層有每日配額，日常拍照學習夠用；不要把 key 分享給別人。")
                            .foregroundStyle(.secondary)
                    }
                    .font(.subheadline)
                    Link("打開 Google AI Studio", destination: URL(string: "https://aistudio.google.com/apikey")!)
                }

                Section {
                    TextField("gemini-2.5-flash", text: $modelInput)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    Button("保存模型名") {
                        UserDefaults.standard.set(
                            modelInput.trimmingCharacters(in: .whitespaces),
                            forKey: "gemini-model"
                        )
                        savedMessage = "模型名已保存"
                    }
                } header: {
                    Text("模型（高級）")
                } footer: {
                    Text("默認 gemini-2.5-flash。如遇配額或模型下線，可改成 gemini-flash-lite-latest 等可用模型。")
                }

                Section("數據") {
                    LabeledContent("照片", value: "\(store.photos.count) 張")
                    LabeledContent("單詞", value: "\(store.totalWordCount) 個")
                    LabeledContent("收藏", value: "\(store.favoriteWords.count) 個")
                    Text("所有照片和單詞只存在本機，刪除 App 會一併刪除。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("關於") {
                    LabeledContent("版本", value: "1.0")
                    Text("拍照學英語：拍下身邊物品，AI 標註英文單詞，點讀、跟讀、間隔複習。")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.appBackground)
            .navigationTitle("設置")
            .onAppear {
                apiKeyInput = KeychainStore.loadAPIKey()
                modelInput = UserDefaults.standard.string(forKey: "gemini-model") ?? ""
            }
        }
    }
}
