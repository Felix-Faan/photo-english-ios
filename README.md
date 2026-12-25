# 拍照學英語（PhotoEnglish）iOS 項目

拍下身邊的物品，AI 在照片上標註英文單詞、音標、中文釋義和例句；
點標籤聽發音、看例句、跟讀打分；收藏單詞並用間隔重複複習。

- SwiftUI，iOS 17+，無第三方依賴
- Bundle ID：`com.felix.photoenglish`（可改，見下）
- AI 識別：Google Gemini API，Key 由使用者在 App 設置頁填入，存 iPhone Keychain
- 數據全部存本機（Documents 目錄），無自有服務器

## 功能

- 首頁：照片列表（本地持久化）、拍照 / 相冊選圖、長按刪除
- AI 識別：Gemini 返回單詞 + 音標 + 中文 + 例句 + 座標，標籤疊加在照片上
- 照片詳情：「貼卡 / 只看圓點」自測切換，點標籤彈單詞卡
- 單詞卡：發音（TTS）、例句發音、收藏、刪除、跟讀（語音識別打分）
- 收藏頁、複習頁（認識拉長間隔 / 不認識 10 分鐘後再來）
- 設置頁：填 API Key、改模型名、查看數據統計

## 用 Xcode 打開

1. 需要一台 Mac，安裝 Xcode 15 或更新版本（App Store 免費下載）。
2. 解壓 zip，雙擊 `PhotoEnglish.xcodeproj` 打開。
3. 左側選中項目 → 選 `PhotoEnglish` target → `Signing & Capabilities`：
   - 勾選 `Automatically manage signing`
   - `Team` 選你的 Apple ID（沒有就點 `Add an Account…` 登入免費 Apple ID）
   - 如提示 Bundle ID 被占用，把 `Bundle Identifier` 改成你自己的，
     例如 `com.你的名字.photoenglish`（全域唯一即可）
4. 頂部設備選你的 iPhone（用數據線連接，手機上點「信任」），
   或選一個 iOS 17+ 模擬器（模擬器沒有相機，只能用相冊選圖測試）。
5. 按 `Cmd + R` 運行。第一次裝到真機，手機上要去
   「設置 → 通用 → VPN 與設備管理」信任你的開發者證書。

## 免費 Apple ID 打包裝自己手機（7 天重簽）

- 免費 Apple ID 簽名的 App 有效期 **7 天**，到期打不開，
  重新連 Mac 用 Xcode 按一次 `Cmd + R` 即可續期，數據不會丟。
- 免費帳號同時最多裝 3 個自簽 App、每 7 天最多註冊 10 個 App ID。
- 想導出 IPA 文件：`Product → Archive` 後在 Organizer 裡 `Distribute App`，
  免費帳號只能選開發（Development）導出，裝到已註冊的自己設備上，
  不能分發給別人長期使用。

## 填 Gemini API Key

App 本身不內置任何 Key，每個使用者填自己的：

1. 瀏覽器打開 https://aistudio.google.com/apikey ，用 Google 帳號登入。
2. 點「Create API key」，複製生成的 key。
3. 在 App「設置」頁貼上，點「保存 API Key」（存 Keychain）。
4. 回首頁拍照或選照片即可識別。免費層有每日配額，日常學習夠用。
5. 默認模型 `gemini-2.5-flash`；如遇配額/下線，可在設置頁改成
   `gemini-flash-lite-latest` 等可用模型名。

注意：照片會發送到 Google Gemini API 進行識別，這一點上架時要在
隱私政策和 App Store 隱私標籤裡如實申報。

## 上架 App Store 還差什麼

1. **Apple Developer Program 會員**：每年 99 美元，實名註冊。
2. **簽名與上傳**：用付費團隊簽名，`Product → Archive → Distribute App → App Store Connect`。
3. **App Store Connect 資料**：App 名稱、副標題、描述、關鍵詞、
   支援網址、隱私政策網址（必須公開可訪問）、年齡分級、類別（教育）。
4. **截圖**：6.7 吋和 6.5 吋 iPhone 截圖（可用模擬器截），建議做宣傳圖。
5. **隱私申報**：申報照片會發送給 Google Gemini 處理；
   相機/相冊/麥克風/語音識別權限用途說明已寫在項目 build settings 裡。
6. **審核注意**：
   - 審核員沒有你的 Gemini Key，要在審核備註裡說明如何獲取免費 Key，
     或提供一個測試 Key（注意配額與濫用風險），否則可能因「無法體驗核心功能」被拒。
   - 若做付費/訂閱，必須走 Apple 內購（IAP），並在 App 內提供恢復購買。
   - 圖標目前是佔位圖，上架前建議換成正式設計（1024×1024 PNG，
     替換 `Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png`）。
7. **備案**：不想上架公開商店，可用 TestFlight 分發給最多 10,000 名測試者，
   同樣需要付費開發者帳號。

## 項目結構

```
PhotoEnglish.xcodeproj/     Xcode 項目（含共享 scheme）
PhotoEnglish/
  PhotoEnglishApp.swift     App 入口與主題色
  Models.swift              單詞 / 照片數據模型
  Store.swift               本地持久化 + Keychain 存 Key
  GeminiService.swift       Gemini API 識別
  SpeechService.swift       TTS 發音 + 跟讀語音識別
  ImagePicker.swift         相機 / 相冊選圖
  ContentView.swift         Tab 框架 + 收藏頁
  HomeView.swift            首頁照片列表
  PhotoDetailView.swift     照片標籤詳情（貼卡/圓點）
  WordCardView.swift        單詞卡 + 跟讀
  ReviewView.swift          間隔複習
  SettingsView.swift        API Key / 模型設置
  Assets.xcassets/          App 圖標
```

權限說明（相機、相冊、麥克風、語音識別）通過 build settings 的
`INFOPLIST_KEY_*` 注入 Info.plist（`GENERATE_INFOPLIST_FILE = YES`），
改文案在 Xcode 的 target → Info 頁籤或 project.pbxproj 裡改。

## 已知事項

- 本項目在 Linux 上編寫，**未經 Xcode 編譯驗證**；第一次打開如遇
  編譯錯誤，把錯誤截圖發回來即可修。
- 跟讀評分是詞彙重合度的簡版算法，不是專業發音評測。
- AI 標註座標由模型估計，偶有偏移，屬正常現象。

<!-- build retrigger: runner capacity failure on run 3, retry -->
<!-- retrigger 2 -->
<!-- retrigger 3: 2026-12-25 23:36 CST -->
<!-- retrigger 4: 2026-12-25 23:51 CST -->
