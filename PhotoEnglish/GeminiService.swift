import Foundation
import UIKit

enum GeminiError: LocalizedError {
    case missingAPIKey
    case invalidImage
    case httpError(Int, String)
    case badResponse(String)

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "還沒有填 Gemini API Key。請到「設置」頁填入後再試。"
        case .invalidImage:
            return "圖片處理失敗，請換一張照片試試。"
        case .httpError(let code, let message):
            return "Gemini 請求失敗（HTTP \(code)）：\(message)"
        case .badResponse(let message):
            return "Gemini 返回內容無法解析：\(message)"
        }
    }
}

/// 調用 Google Gemini API 識別照片中的物品
enum GeminiService {
    /// 模型名可在設置頁修改，默認用免費層可用的 flash-lite
    static var modelName: String {
        let saved = UserDefaults.standard.string(forKey: "gemini-model") ?? ""
        return saved.isEmpty ? "gemini-2.5-flash" : saved
    }

    private struct RecognizedWordDTO: Decodable {
        var english: String
        var phonetic: String
        var chinese: String
        var example: String
        var exampleChinese: String
        var x: Double
        var y: Double
    }

    static func recognize(image: UIImage, apiKey: String) async throws -> [WordItem] {
        let key = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !key.isEmpty else { throw GeminiError.missingAPIKey }

        let resized = resize(image, maxDimension: 1280)
        guard let jpeg = resized.jpegData(compressionQuality: 0.7) else {
            throw GeminiError.invalidImage
        }

        let prompt = """
        你是一個英語教學助手。請識別這張照片中最多 12 個清晰可見的日常物品，\
        為每個物品給出英文單詞、國際音標（IPA，帶斜線）、中文釋義、一個簡單英文例句、例句中文翻譯，\
        以及物品中心點在照片中的歸一化座標 x 和 y（0 到 1，原點左上角）。
        只返回 JSON 數組，不要任何其他文字，格式如下：
        [{"english":"apple","phonetic":"/ˈæp.əl/","chinese":"蘋果","example":"I eat an apple every day.","exampleChinese":"我每天吃一個蘋果。","x":0.5,"y":0.4}]
        """

        let body: [String: Any] = [
            "contents": [[
                "parts": [
                    ["text": prompt],
                    ["inlineData": [
                        "mimeType": "image/jpeg",
                        "data": jpeg.base64EncodedString()
                    ]]
                ]
            ]],
            "generationConfig": [
                "responseMimeType": "application/json",
                "temperature": 0.2
            ]
        ]

        let urlString = "https://generativelanguage.googleapis.com/v1beta/models/\(modelName):generateContent"
        guard let url = URL(string: urlString) else {
            throw GeminiError.badResponse("模型名不合法：\(modelName)")
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(key, forHTTPHeaderField: "x-goog-api-key")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        request.timeoutInterval = 60

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw GeminiError.badResponse("沒有收到 HTTP 響應")
        }
        guard http.statusCode == 200 else {
            let text = String(data: data, encoding: .utf8) ?? ""
            throw GeminiError.httpError(http.statusCode, String(text.prefix(300)))
        }

        // 解析 candidates[0].content.parts[*].text
        guard let root = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let candidates = root["candidates"] as? [[String: Any]],
              let first = candidates.first,
              let content = first["content"] as? [String: Any],
              let parts = content["parts"] as? [[String: Any]] else {
            throw GeminiError.badResponse("響應結構不符合預期")
        }
        let text = parts.compactMap { $0["text"] as? String }.joined()
        let cleaned = text
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard let jsonData = cleaned.data(using: .utf8) else {
            throw GeminiError.badResponse("返回文本為空")
        }
        let dtos: [RecognizedWordDTO]
        do {
            dtos = try JSONDecoder().decode([RecognizedWordDTO].self, from: jsonData)
        } catch {
            throw GeminiError.badResponse("JSON 解碼失敗：\(error.localizedDescription)")
        }

        return dtos.map { dto in
            WordItem(
                english: dto.english,
                phonetic: dto.phonetic,
                chinese: dto.chinese,
                example: dto.example,
                exampleChinese: dto.exampleChinese,
                x: min(max(dto.x, 0.02), 0.98),
                y: min(max(dto.y, 0.02), 0.98)
            )
        }
    }

    private static func resize(_ image: UIImage, maxDimension: CGFloat) -> UIImage {
        let size = image.size
        let longest = max(size.width, size.height)
        guard longest > maxDimension else { return image }
        let scale = maxDimension / longest
        let newSize = CGSize(width: size.width * scale, height: size.height * scale)
        let renderer = UIGraphicsImageRenderer(size: newSize)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }
    }
}
