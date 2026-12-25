import Foundation

/// 一個被 AI 標註出來的單詞
struct WordItem: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var english: String
    var phonetic: String
    var chinese: String
    var example: String
    var exampleChinese: String
    /// 歸一化座標 0...1，原點在照片左上角
    var x: Double
    var y: Double
    var isFavorite: Bool = false
    var createdAt: Date = Date()
    /// 下次複習時間
    var nextReview: Date = Date()
    /// 當前複習間隔（天）
    var reviewIntervalDays: Double = 1
}

/// 一張已識別的照片
struct PhotoEntry: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    /// Documents 目錄下的圖片文件名
    var imageFilename: String
    var createdAt: Date = Date()
    var words: [WordItem] = []
}

/// 跨照片引用一個單詞（收藏 / 複習頁用）
struct WordRef: Identifiable {
    var photoID: UUID
    var word: WordItem
    var id: UUID { word.id }
}
