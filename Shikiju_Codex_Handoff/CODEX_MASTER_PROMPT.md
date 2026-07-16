# 可直接貼給 Codex 的主提示詞

請閱讀此資料夾內的 `AGENTS.md`、`docs/PRODUCT_SPEC_V2.md`、`docs/UX_AND_SCREEN_SPEC.md`、`docs/TECH_ARCHITECTURE.md`、`api/openapi.yaml`、`database/schema.sql`，並檢視 `reference/interface_images/` 的視覺參考。

你的任務是將識樹 Shikiju 製作成可在 Xcode 編譯及 iPhone Simulator 運作的 SwiftUI iOS MVP。

請先完成以下工作，不要一次串接真實 AI 或醫療資料：
1. 建立或修正 Xcode 專案結構。
2. 完成 Design System 與五個 Tab：首頁、樹圈、共生樹、工具、我的。
3. 使用 Mock Data 完成主要畫面與導覽流程。
4. MapKit 顯示示範生活觸點；沒有定位權限時使用預設區域。
5. 暖語芽以本地 Mock Service 模擬：照片／語音／文字輸入 → 暖語草稿 → 接話建議 → 回憶卡。
6. 樹圈支援貼文、留言、回應，並顯示檢舉、封鎖、刪除入口。
7. 共生樹依分享、回應、共同行動計算葉片、花朵、果實；年輪顯示長期記憶。
8. 工具頁包含作息提醒、平安確認、復健記錄、健康支持、隱私權限；預設皆為自主啟用。
9. 為核心 ViewModel 寫基本單元測試。
10. 每完成一階段就執行編譯／測試並修正，不要留下明顯 TODO 或不可操作按鈕。

嚴禁把產品重新做成小芽收集、角色養成、Buff 派遣或地圖 Boss 遊戲。地圖是生活情境入口，產品核心循環是：生活 → 表達 → 回應 → 共同行動 → 共同記憶。
