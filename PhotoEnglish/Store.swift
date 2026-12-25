import Foundation
import UIKit
import Security

/// 本地數據存儲：照片文件 + JSON 元數據，全部存在 App 的 Documents 目錄
@MainActor
final class Store: ObservableObject {
    @Published var photos: [PhotoEntry] = []

    private var documentsURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    private var dataFileURL: URL {
        documentsURL.appendingPathComponent("photoenglish-data.json")
    }

    init() {
        load()
    }

    // MARK: - 讀寫

    private func load() {
        guard let data = try? Data(contentsOf: dataFileURL) else { return }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        if let decoded = try? decoder.decode([PhotoEntry].self, from: data) {
            photos = decoded
        }
    }

    private func save() {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted]
        if let data = try? encoder.encode(photos) {
            try? data.write(to: dataFileURL, options: .atomic)
        }
    }

    func imageURL(for entry: PhotoEntry) -> URL {
        documentsURL.appendingPathComponent(entry.imageFilename)
    }

    func image(for entry: PhotoEntry) -> UIImage? {
        UIImage(contentsOfFile: imageURL(for: entry).path)
    }

    // MARK: - 照片增刪

    @discardableResult
    func addPhoto(image: UIImage, words: [WordItem]) -> PhotoEntry? {
        guard let data = image.jpegData(compressionQuality: 0.85) else { return nil }
        let filename = UUID().uuidString + ".jpg"
        let url = documentsURL.appendingPathComponent(filename)
        do {
            try data.write(to: url, options: .atomic)
        } catch {
            return nil
        }
        let entry = PhotoEntry(imageFilename: filename, words: words)
        photos.insert(entry, at: 0)
        save()
        return entry
    }

    func deletePhoto(_ entry: PhotoEntry) {
        try? FileManager.default.removeItem(at: imageURL(for: entry))
        photos.removeAll { $0.id == entry.id }
        save()
    }

    func photo(withID id: UUID) -> PhotoEntry? {
        photos.first { $0.id == id }
    }

    // MARK: - 單詞操作

    func toggleFavorite(photoID: UUID, wordID: UUID) {
        updateWord(photoID: photoID, wordID: wordID) { $0.isFavorite.toggle() }
    }

    func deleteWord(photoID: UUID, wordID: UUID) {
        guard let pIndex = photos.firstIndex(where: { $0.id == photoID }) else { return }
        photos[pIndex].words.removeAll { $0.id == wordID }
        save()
    }

    func updateWord(photoID: UUID, wordID: UUID, mutate: (inout WordItem) -> Void) {
        guard let pIndex = photos.firstIndex(where: { $0.id == photoID }),
              let wIndex = photos[pIndex].words.firstIndex(where: { $0.id == wordID }) else { return }
        mutate(&photos[pIndex].words[wIndex])
        save()
    }

    var favoriteWords: [WordRef] {
        photos.flatMap { entry in
            entry.words.filter { $0.isFavorite }.map { WordRef(photoID: entry.id, word: $0) }
        }
    }

    /// 到期需要複習的單詞（全部單詞都進複習池）
    var dueWords: [WordRef] {
        let now = Date()
        return photos.flatMap { entry in
            entry.words.filter { $0.nextReview <= now }.map { WordRef(photoID: entry.id, word: $0) }
        }
        .sorted { $0.word.nextReview < $1.word.nextReview }
    }

    var totalWordCount: Int {
        photos.reduce(0) { $0 + $1.words.count }
    }

    /// 複習打分：認識 → 間隔拉長；不認識 → 10 分鐘後再來
    func gradeReview(photoID: UUID, wordID: UUID, known: Bool) {
        updateWord(photoID: photoID, wordID: wordID) { word in
            if known {
                word.reviewIntervalDays = min(max(word.reviewIntervalDays * 2.5, 1), 90)
                word.nextReview = Date().addingTimeInterval(word.reviewIntervalDays * 24 * 3600)
            } else {
                word.reviewIntervalDays = 1
                word.nextReview = Date().addingTimeInterval(10 * 60)
            }
        }
    }
}

/// Gemini API Key 存 Keychain（不存 UserDefaults 明文）
enum KeychainStore {
    private static let service = "com.felix.photoenglish"
    private static let account = "gemini-api-key"

    static func saveAPIKey(_ key: String) {
        let trimmed = key.trimmingCharacters(in: .whitespacesAndNewlines)
        deleteAPIKey()
        guard !trimmed.isEmpty, let data = trimmed.data(using: .utf8) else { return }
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock
        ]
        SecItemAdd(query as CFDictionary, nil)
    }

    static func loadAPIKey() -> String {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        guard status == errSecSuccess, let data = item as? Data,
              let key = String(data: data, encoding: .utf8) else { return "" }
        return key
    }

    static func deleteAPIKey() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        SecItemDelete(query as CFDictionary)
    }
}
