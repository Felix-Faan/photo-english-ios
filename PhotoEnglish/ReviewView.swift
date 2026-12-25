import SwiftUI

/// 間隔複習：看中文想英文，翻卡後自評認識 / 不認識
struct ReviewView: View {
    @EnvironmentObject private var store: Store

    @State private var queue: [WordRef] = []
    @State private var currentIndex = 0
    @State private var showAnswer = false
    @State private var finishedCount = 0

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()

                if queue.isEmpty {
                    emptyState
                } else if currentIndex >= queue.count {
                    doneState
                } else {
                    reviewCard(queue[currentIndex])
                }
            }
            .navigationTitle("複習")
            .onAppear { reloadIfNeeded() }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 48))
                .foregroundStyle(Color.appAccent)
            Text(store.totalWordCount == 0 ? "還沒有單詞可複習" : "今天的複習都完成了")
                .font(.title3.bold())
            Text(store.totalWordCount == 0
                 ? "先去首頁拍一張照片，AI 標註的單詞會自動進複習池。"
                 : "到期的單詞都複習完了，明天再來。")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
    }

    private var doneState: some View {
        VStack(spacing: 12) {
            Image(systemName: "party.popper.fill")
                .font(.system(size: 48))
                .foregroundStyle(Color.appAccent)
            Text("本輪複習完成")
                .font(.title3.bold())
            Text("共複習 \(finishedCount) 個單詞")
                .foregroundStyle(.secondary)
            Button("再來一輪") {
                queue = store.dueWords
                currentIndex = 0
                finishedCount = 0
                showAnswer = false
            }
            .buttonStyle(.borderedProminent)
            .tint(.appAccent)
            .foregroundStyle(.black)
        }
    }

    @ViewBuilder
    private func reviewCard(_ ref: WordRef) -> some View {
        VStack(spacing: 20) {
            Text("\(currentIndex + 1) / \(queue.count)")
                .font(.footnote)
                .foregroundStyle(.secondary)

            VStack(spacing: 14) {
                Text(ref.word.chinese)
                    .font(.largeTitle.bold())

                if showAnswer {
                    Text(ref.word.english)
                        .font(.title.bold())
                        .foregroundStyle(Color.appAccent)
                    Text(ref.word.phonetic)
                        .foregroundStyle(.secondary)
                    Text(ref.word.example)
                        .font(.subheadline)
                        .multilineTextAlignment(.center)
                    Text(ref.word.exampleChinese)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    Button {
                        SpeechSynthesizer.shared.speak(ref.word.english)
                    } label: {
                        Label("聽發音", systemImage: "speaker.wave.2.fill")
                    }
                    .tint(.appAccent)
                } else {
                    Text("想一想這個詞的英文…")
                        .foregroundStyle(.secondary)
                }
            }
            .padding(28)
            .frame(maxWidth: .infinity)
            .background(Color.appCard)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .padding(.horizontal)

            if showAnswer {
                HStack(spacing: 16) {
                    Button {
                        grade(ref, known: false)
                    } label: {
                        Label("不認識", systemImage: "xmark.circle.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .tint(.red)

                    Button {
                        grade(ref, known: true)
                    } label: {
                        Label("認識", systemImage: "checkmark.circle.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.appAccent)
                    .foregroundStyle(.black)
                }
                .padding(.horizontal)
            } else {
                Button("看答案") {
                    showAnswer = true
                }
                .buttonStyle(.borderedProminent)
                .tint(.appAccent)
                .foregroundStyle(.black)
            }

            Spacer()
        }
        .padding(.top, 24)
    }

    private func reloadIfNeeded() {
        if queue.isEmpty || currentIndex >= queue.count {
            queue = store.dueWords
            currentIndex = 0
            finishedCount = 0
            showAnswer = false
        }
    }

    private func grade(_ ref: WordRef, known: Bool) {
        store.gradeReview(photoID: ref.photoID, wordID: ref.word.id, known: known)
        finishedCount += 1
        currentIndex += 1
        showAnswer = false
    }
}
