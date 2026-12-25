import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: Store

    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("首頁", systemImage: "house.fill") }

            FavoritesView()
                .tabItem { Label("收藏", systemImage: "star.fill") }

            ReviewView()
                .tabItem { Label("複習", systemImage: "rectangle.stack.fill") }
                .badge(store.dueWords.count)

            SettingsView()
                .tabItem { Label("設置", systemImage: "gearshape.fill") }
        }
        .tint(.appAccent)
    }
}

/// 收藏頁
struct FavoritesView: View {
    @EnvironmentObject private var store: Store

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                if store.favoriteWords.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "star")
                            .font(.system(size: 44))
                            .foregroundStyle(Color.appAccent)
                        Text("還沒有收藏的單詞")
                            .foregroundStyle(.secondary)
                        Text("在照片裡點開單詞卡，點星星收藏")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                } else {
                    List {
                        ForEach(store.favoriteWords) { ref in
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(ref.word.english)
                                        .font(.headline)
                                    Text("\(ref.word.phonetic)  \(ref.word.chinese)")
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Button {
                                    SpeechSynthesizer.shared.speak(ref.word.english)
                                } label: {
                                    Image(systemName: "speaker.wave.2.fill")
                                        .foregroundStyle(Color.appAccent)
                                }
                                .buttonStyle(.plain)
                            }
                            .listRowBackground(Color.appCard)
                        }
                        .onDelete { offsets in
                            for index in offsets {
                                let ref = store.favoriteWords[index]
                                store.toggleFavorite(photoID: ref.photoID, wordID: ref.word.id)
                            }
                        }
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("收藏")
        }
    }
}
