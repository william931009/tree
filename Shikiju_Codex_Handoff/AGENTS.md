# Codex execution instructions — 識樹 Shikiju

你正在接手一個準備製作為 iOS App 的產品專案。

## 唯一優先順序
1. 以 `docs/PRODUCT_SPEC_V2.md` 為最高產品真相。
2. 以 `docs/UX_AND_SCREEN_SPEC.md` 與 `reference/interface_images/` 作為介面方向。
3. `reference/original/識樹_Shikiju_產品系統規劃書_舊版參考.docx` 是舊版歷史文件，只能參考背景，不得恢復已被新版移除的「小芽收集、Buff、派遣、Boss、樹幣主循環」。
4. 所有人都是平等的「樹友」，不得切成長者端／子女端／照護者端。
5. 健康與安全功能屬於使用者自主啟用、預設私人、非醫療診斷。

## 執行目標
建立可編譯、可在 iPhone Simulator 執行的 SwiftUI iOS MVP，先使用 Mock Data，架構要能後續接 API。

## MVP 順序
1. App Shell、TabView、Design System
2. 首頁／生活地圖
3. 暖語芽 AI 模擬流程
4. 樹圈貼文、留言、回應、檢舉／封鎖入口
5. 共生樹與回憶卡
6. 任務中心
7. 生活工具與隱私權限
8. 後端 API 與資料庫接線

## 技術限制
- iOS：Swift 6、SwiftUI、NavigationStack、MapKit、async/await。
- 最低部署版本建議 iOS 17。
- 前端不得保存 AI API Key。
- 所有網路、定位、相機、麥克風、通知權限都要有可測試的拒絕狀態。
- 社群功能必須保留檢舉、封鎖、刪除帳號的介面與 API 預留。
- 不使用醫療診斷字眼，不承諾跌倒偵測準確性。

## 完成定義
- `xcodebuild` 可成功編譯。
- 首次啟動不崩潰。
- 五個主分頁能導覽。
- Mock Data 狀態、空狀態、載入狀態與錯誤狀態存在。
- README 有清楚的建置與執行步驟。
