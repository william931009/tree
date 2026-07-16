import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var store: AppStore
    @State private var notifications = false
    @State private var visibility = "私人"
    @State private var showDelete = false
    @State private var message: String?
    var body: some View {
        NavigationStack { Form {
            Section("個人資料") { Label("林小樹", systemImage: "person.crop.circle.fill"); Text("所有人都是平等的樹友").foregroundStyle(.secondary) }
            Section("我的樹圈") { Label("日常樹圈", systemImage: "person.3"); Label("散步夥伴", systemImage: "figure.walk") }
            Section("通知與資料") { Toggle("允許 App 內提醒", isOn: $notifications); Picker("預設可見度", selection: $visibility) { Text("私人").tag("私人"); Text("指定樹友").tag("指定樹友"); Text("樹圈").tag("樹圈") }; Button("匯出我的資料") { message = "資料匯出申請已建立。" } }
            Section("權限狀態") { Label("位置：未授權（使用預設區域）", systemImage: "location.slash"); Label("相機／照片：需要時詢問", systemImage: "photo"); Label("麥克風：需要時詢問", systemImage: "mic.slash") }
            Section { Button("刪除帳號", role: .destructive) { showDelete = true } }
            Section { Button("登出") { store.signOut() } }
        }.navigationTitle("我的")
            .confirmationDialog("確定要刪除帳號？", isPresented: $showDelete, titleVisibility: .visible) { Button("永久刪除帳號", role: .destructive) { message = "這是示範流程；正式版會再次驗證身分後刪除。" }; Button("取消", role: .cancel) { } } message: { Text("正式流程會再次驗證身分，並說明資料刪除時程。") }
            .alert("提示", isPresented: .init(get: { message != nil }, set: { if !$0 { message = nil } })) { Button("好") { message = nil } } message: { Text(message ?? "") }
        }
    }
}
