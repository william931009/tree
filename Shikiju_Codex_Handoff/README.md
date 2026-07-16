# 識樹 Shikiju — iOS MVP

以 SwiftUI 製作、可在 iOS 17 以上執行的 Mock Data MVP。產品核心循環為「生活 → 表達 → 回應 → 共同行動 → 共同記憶」。

## 已完成

- 五個主分頁：首頁、樹圈、共生樹、工具、我的
- MapKit 生活地圖與定位拒絕時的預設區域
- 暖語芽本地 Mock 流程：文字／照片／語音入口、草稿、調整、接話、分享、回憶卡
- 樹圈發文、留言、回應、檢舉、封鎖、刪除自己的貼文與客服入口
- 共生樹統計、回憶卡、年輪與三類任務
- 自主啟用的作息、平安、復健及健康支持工具
- 通知、可見度、權限狀態、資料匯出及刪除帳號入口
- 首頁內容、載入、空白與離線狀態；核心 `AppStore` 單元測試

## 建置與執行

需求：Xcode 16 以上、XcodeGen。若尚未安裝 XcodeGen：

```bash
brew install xcodegen
```

建立專案並在 Xcode 開啟：

```bash
cd iOS
xcodegen generate
open Shikiju.xcodeproj
```

在 Xcode 選擇 `Shikiju` scheme 與任一 iPhone Simulator，按 `⌘R` 執行；按 `⌘U` 執行單元測試。

也可由終端驗證（若 `xcode-select` 尚未指向完整 Xcode，使用 `DEVELOPER_DIR`）：

```bash
cd iOS
xcodegen generate
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer \
  xcodebuild -project Shikiju.xcodeproj -scheme Shikiju \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' test
```

## 專案結構

- `iOS/ShikijuApp/`：SwiftUI App、功能畫面、模型與 Mock store
- `iOS/ShikijuTests/`：核心狀態單元測試
- `docs/`：產品、UX、架構與隱私規格
- `api/openapi.yaml`、`database/schema.sql`、`backend/`：後續正式服務接線骨架

目前不呼叫真實 AI、醫療或定位後端，App 內不保存 API key。健康與安全功能是私人生活支持，不提供醫療診斷。
