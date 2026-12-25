import SwiftUI
import UIKit

struct HomeView: View {
    @EnvironmentObject private var store: Store

    @State private var showCamera = false
    @State private var showLibrary = false
    @State private var isProcessing = false
    @State private var errorMessage: String?
    @State private var hasAPIKey = !KeychainStore.loadAPIKey().isEmpty

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        if !hasAPIKey {
                            apiKeyBanner
                        }

                        if store.photos.isEmpty {
                            emptyState
                        } else {
                            Text("共 \(store.photos.count) 張照片 · \(store.totalWordCount) 個單詞")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            LazyVGrid(columns: columns, spacing: 12) {
                                ForEach(store.photos) { entry in
                                    NavigationLink {
                                        PhotoDetailView(photoID: entry.id)
                                    } label: {
                                        photoCell(entry)
                                    }
                                    .buttonStyle(.plain)
                                    .contextMenu {
                                        Button(role: .destructive) {
                                            store.deletePhoto(entry)
                                        } label: {
                                            Label("刪除照片", systemImage: "trash")
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding()
                }

                if isProcessing {
                    processingOverlay
                }
            }
            .navigationTitle("拍照學英語")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            showCamera = true
                        } label: {
                            Label("拍照", systemImage: "camera.fill")
                        }
                        .disabled(!UIImagePickerController.isSourceTypeAvailable(.camera))

                        Button {
                            showLibrary = true
                        } label: {
                            Label("從相冊選擇", systemImage: "photo.on.rectangle")
                        }
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(Color.appAccent)
                    }
                }
            }
            .sheet(isPresented: $showCamera) {
                ImagePicker(sourceType: .camera) { image in
                    process(image)
                }
                .ignoresSafeArea()
            }
            .sheet(isPresented: $showLibrary) {
                ImagePicker(sourceType: .photoLibrary) { image in
                    process(image)
                }
                .ignoresSafeArea()
            }
            .alert("出錯了", isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button("好", role: .cancel) {}
            } message: {
                Text(errorMessage ?? "")
            }
            .onAppear {
                hasAPIKey = !KeychainStore.loadAPIKey().isEmpty
            }
        }
    }

    private var apiKeyBanner: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("先填 Gemini API Key", systemImage: "key.fill")
                .font(.headline)
                .foregroundStyle(Color.appAccent)
            Text("AI 識別需要你自己的 Gemini API Key（免費）。到「設置」頁按說明獲取並填入。")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.appCard)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            Image(systemName: "camera.viewfinder")
                .font(.system(size: 56))
                .foregroundStyle(Color.appAccent)
            Text("拍一張身邊的照片")
                .font(.title3.bold())
            Text("AI 會把照片裡的物品標上英文單詞、音標和中文，點標籤就能聽發音、看例句、跟讀。")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            HStack(spacing: 12) {
                Button {
                    showCamera = true
                } label: {
                    Label("拍照", systemImage: "camera.fill")
                }
                .buttonStyle(.borderedProminent)
                .tint(.appAccent)
                .foregroundStyle(.black)
                .disabled(!UIImagePickerController.isSourceTypeAvailable(.camera))

                Button {
                    showLibrary = true
                } label: {
                    Label("選照片", systemImage: "photo.on.rectangle")
                }
                .buttonStyle(.bordered)
                .tint(.appAccent)
            }
        }
        .padding(.top, 60)
        .frame(maxWidth: .infinity)
    }

    private var processingOverlay: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()
            VStack(spacing: 14) {
                ProgressView()
                    .controlSize(.large)
                    .tint(.appAccent)
                Text("AI 正在識別照片…")
                    .foregroundStyle(.white)
            }
            .padding(28)
            .background(Color.appCard)
            .clipShape(RoundedRectangle(cornerRadius: 18))
        }
    }

    @ViewBuilder
    private func photoCell(_ entry: PhotoEntry) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            if let image = store.image(for: entry) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 150)
                    .frame(maxWidth: .infinity)
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            } else {
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.appCard)
                    .frame(height: 150)
                    .overlay {
                        Image(systemName: "photo")
                            .foregroundStyle(.secondary)
                    }
            }
            Text("\(entry.words.count) 個單詞")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }

    private func process(_ image: UIImage) {
        let apiKey = KeychainStore.loadAPIKey()
        guard !apiKey.isEmpty else {
            errorMessage = GeminiError.missingAPIKey.localizedDescription
            return
        }
        isProcessing = true
        Task {
            do {
                let words = try await GeminiService.recognize(image: image, apiKey: apiKey)
                if words.isEmpty {
                    errorMessage = "沒有識別到物品，換一張更清晰的照片試試。"
                } else {
                    store.addPhoto(image: image, words: words)
                }
            } catch {
                errorMessage = error.localizedDescription
            }
            isProcessing = false
        }
    }
}
