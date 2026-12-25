import SwiftUI

struct WordCardView: View {
    @EnvironmentObject private var store: Store
    @Environment(\.dismiss) private var dismiss

    let photoID: UUID
    let word: WordItem

    @StateObject private var recognizer = SpeechRecognizer()
    @State private var isFavorite: Bool
    @State private var followScore: Int?

    init(photoID: UUID, word: WordItem) {
        self.photoID = photoID
        self.word = word
        _isFavorite = State(initialValue: word.isFavorite)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        header
                        exampleSection
                        followReadSection
                        deleteButton
                    }
                    .padding()
                }
            }
            .navigationTitle("單詞卡")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") { dismiss() }
                }
            }
            .onDisappear {
                recognizer.stopRecording()
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(word.english)
                    .font(.largeTitle.bold())
                Button {
                    SpeechSynthesizer.shared.speak(word.english)
                } label: {
                    Image(systemName: "speaker.wave.2.fill")
                        .font(.title2)
                        .foregroundStyle(Color.appAccent)
                }
                Spacer()
                Button {
                    isFavorite.toggle()
                    store.toggleFavorite(photoID: photoID, wordID: word.id)
                } label: {
                    Image(systemName: isFavorite ? "star.fill" : "star")
                        .font(.title2)
                        .foregroundStyle(isFavorite ? Color.appAccent : .secondary)
                }
            }
            Text(word.phonetic)
                .font(.title3)
                .foregroundStyle(.secondary)
            Text(word.chinese)
                .font(.title3)
        }
    }

    private var exampleSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("例句")
                .font(.headline)
                .foregroundStyle(Color.appAccent)
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(word.example)
                    Text(word.exampleChinese)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button {
                    SpeechSynthesizer.shared.speak(word.example)
                } label: {
                    Image(systemName: "play.circle.fill")
                        .font(.title2)
                        .foregroundStyle(Color.appAccent)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.appCard)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var followReadSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("跟讀練習")
                .font(.headline)
                .foregroundStyle(Color.appAccent)
            Text("點麥克風，讀出：\(word.english)")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            HStack(spacing: 14) {
                Button {
                    Task {
                        if recognizer.isRecording {
                            recognizer.stopRecording()
                            followScore = SpeechRecognizer.score(
                                transcript: recognizer.transcript,
                                target: word.english
                            )
                        } else {
                            followScore = nil
                            if await recognizer.requestAuthorization() {
                                recognizer.startRecording()
                            }
                        }
                    }
                } label: {
                    Label(
                        recognizer.isRecording ? "停止" : "開始跟讀",
                        systemImage: recognizer.isRecording ? "stop.circle.fill" : "mic.circle.fill"
                    )
                    .font(.headline)
                }
                .buttonStyle(.borderedProminent)
                .tint(recognizer.isRecording ? .red : .appAccent)
                .foregroundStyle(.black)

                if let followScore {
                    Text("得分 \(followScore)")
                        .font(.title3.bold())
                        .foregroundStyle(followScore >= 80 ? Color.appAccent : .orange)
                }
            }

            if !recognizer.transcript.isEmpty {
                Text("識別到：\(recognizer.transcript)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            if let error = recognizer.errorMessage {
                Text(error)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.appCard)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var deleteButton: some View {
        Button(role: .destructive) {
            store.deleteWord(photoID: photoID, wordID: word.id)
            dismiss()
        } label: {
            Label("刪除這個單詞", systemImage: "trash")
        }
    }
}
