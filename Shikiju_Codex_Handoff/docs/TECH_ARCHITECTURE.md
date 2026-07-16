# 技術架構

## iOS
- SwiftUI + MVVM（可逐步改為 feature-based clean architecture）
- MapKit / CoreLocation
- PhotosUI / AVFoundation（之後加入）
- UserNotifications
- URLSession async/await
- Keychain 保存 token
- SwiftData 僅用於快取；伺服器資料以 API 為真相

## Backend
- Node.js 22 + TypeScript + Fastify/Express
- PostgreSQL
- Object Storage（S3/Supabase Storage）
- JWT 或 Sign in with Apple token exchange
- AI 僅由後端呼叫

## 模組邊界
- Auth
- Users & Privacy
- Places & Touchpoints
- Circles & Memberships
- Posts & Moderation
- Warm AI
- Memories
- Shared Tree Events
- Tasks
- Reminders & Safety

## 非功能需求
- API P95 < 800ms（AI 例外，採進度狀態）
- 所有敏感資料傳輸 TLS
- 位置只保存任務所需粗粒度／短期資料
- 日誌不得包含完整語音、AI 原文、健康數值或精準位置
