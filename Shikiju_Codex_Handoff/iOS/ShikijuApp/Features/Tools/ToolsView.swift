import SwiftUI

struct ToolsView: View {
    @State private var enabled: Set<String> = []
    @State private var checkedIn = false
    private let tools = [("作息提醒", "clock", "在你選擇的時間提醒"), ("平安確認", "heart.circle", "主動向指定聯絡人報平安"), ("復健記錄", "figure.walk", "記錄自己完成的活動"), ("健康支持", "cross.case", "私人生活紀錄，不做診斷")]
    var body: some View {
        NavigationStack { List {
            Section { Text("所有工具預設關閉、資料預設私人，可隨時撤回。") }
            Section("我的生活工具") { ForEach(tools, id: \.0) { item in NavigationLink { ToolDetailView(title: item.0, description: item.2, isEnabled: binding(item.0)) } label: { Label { VStack(alignment: .leading) { Text(item.0); Text(item.2).font(.caption).foregroundStyle(.secondary) } } icon: { Image(systemName: item.1).foregroundStyle(ShikijuTheme.primary) } } } }
            Section("快速行動") { Button { checkedIn = true } label: { Label(checkedIn ? "今天已報平安" : "一鍵報平安", systemImage: checkedIn ? "checkmark.circle.fill" : "hand.wave") }.disabled(checkedIn) }
            Section { NavigationLink { TaskCenterView() } label: { Label("任務中心", systemImage: "checklist") } }
        }.navigationTitle("工具") }
    }
    private func binding(_ key: String) -> Binding<Bool> { .init(get: { enabled.contains(key) }, set: { if $0 { enabled.insert(key) } else { enabled.remove(key) } }) }
}

private struct ToolDetailView: View {
    let title: String; let description: String; @Binding var isEnabled: Bool
    var body: some View { Form { Section { Text(description) }; Section("自主設定") { Toggle("啟用此工具", isOn: $isEnabled); Label("資料預設僅自己可見", systemImage: "lock.fill") }; Section("重要說明") { Text("此功能提供生活紀錄與聯絡流程，不進行醫療診斷或風險預測。") } }.navigationTitle(title) }
}
