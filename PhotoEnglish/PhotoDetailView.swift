import SwiftUI
import UIKit

struct PhotoDetailView: View {
    @EnvironmentObject private var store: Store
    @Environment(\.dismiss) private var dismiss

    let photoID: UUID
    @State private var dotsOnly = false
    @State private var selectedWord: WordItem?

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()

            if let entry = store.photo(withID: photoID), let image = store.image(for: entry) {
                VStack(spacing: 14) {
                    Picker("顯示模式", selection: $dotsOnly) {
                        Text("貼卡").tag(false)
                        Text("只看圓點").tag(true)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)

                    if dotsOnly {
                        Text("自測模式：看圓點回想單詞，點圓點看答案")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }

                    photoWithLabels(entry: entry, image: image)

                    Text("點標籤看單詞卡 · 共 \(entry.words.count) 個單詞")
                        .font(.footnote)
                        .foregroundStyle(.secondary)

                    Spacer()
                }
                .padding(.top, 8)
            } else {
                Text("照片不存在或已被刪除")
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("照片單詞")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(role: .destructive) {
                    if let entry = store.photo(withID: photoID) {
                        store.deletePhoto(entry)
                    }
                    dismiss()
                } label: {
                    Image(systemName: "trash")
                }
            }
        }
        .sheet(item: $selectedWord) { word in
            WordCardView(photoID: photoID, word: word)
                .environmentObject(store)
                .presentationDetents([.medium, .large])
        }
    }

    @ViewBuilder
    private func photoWithLabels(entry: PhotoEntry, image: UIImage) -> some View {
        GeometryReader { geometry in
            let imageSize = image.size
            let aspect = imageSize.height / max(imageSize.width, 1)
            let width = geometry.size.width
            let height = min(width * aspect, geometry.size.height)
            let displayWidth = height / max(aspect, 0.01)
            let offsetX = (width - displayWidth) / 2

            ZStack(alignment: .topLeading) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: displayWidth, height: height)
                    .offset(x: offsetX)
                    .clipShape(RoundedRectangle(cornerRadius: 14))

                ForEach(entry.words) { word in
                    label(for: word)
                        .position(
                            x: offsetX + word.x * displayWidth,
                            y: word.y * height
                        )
                }
            }
            .frame(width: width, height: height)
        }
        .aspectRatio(image.size.width / max(image.size.height, 1), contentMode: .fit)
        .padding(.horizontal)
    }

    @ViewBuilder
    private func label(for word: WordItem) -> some View {
        Button {
            selectedWord = word
        } label: {
            if dotsOnly {
                Circle()
                    .fill(Color.appAccent)
                    .frame(width: 18, height: 18)
                    .overlay(Circle().stroke(Color.black.opacity(0.6), lineWidth: 1.5))
                    .shadow(radius: 3)
            } else {
                HStack(spacing: 5) {
                    Circle()
                        .fill(Color.appAccent)
                        .frame(width: 8, height: 8)
                    VStack(alignment: .leading, spacing: 0) {
                        Text(word.english)
                            .font(.caption.bold())
                            .foregroundStyle(.white)
                        Text(word.phonetic)
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.75))
                    }
                    Image(systemName: "speaker.wave.2.fill")
                        .font(.caption2)
                        .foregroundStyle(Color.appAccent)
                }
                .padding(.horizontal, 9)
                .padding(.vertical, 6)
                .background(Color.black.opacity(0.72))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.appAccent.opacity(0.55), lineWidth: 1)
                )
            }
        }
        .buttonStyle(.plain)
    }
}
