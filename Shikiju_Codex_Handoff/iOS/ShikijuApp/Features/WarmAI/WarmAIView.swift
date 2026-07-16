import SwiftUI

struct WarmAIView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var input: String
    @State private var draft = ""
    @State private var source = "文字"
    @State private var isGenerating = false

    init(initialPrompt: String = "") { _input = State(initialValue: initialPrompt) }

    var body: some View {
        Form {
            Section("選擇輸入") { Picker("輸入方式", selection: $source) { Label("文字", systemImage: "text.cursor").tag("文字"); Label("照片", systemImage: "photo").tag("照片"); Label("語音", systemImage: "mic").tag("語音") }.pickerStyle(.segmented); TextField("輸入一段想法", text: $input, axis: .vertical).lineLimit(3...6) }
            Section { Button { generate() } label: { if isGenerating { ProgressView() } else { Label("產生暖語草稿", systemImage: "sparkles") } }.disabled(isGenerating) }
            if !draft.isEmpty {
                Section("AI 建議，可自行編輯") { TextEditor(text: $draft).frame(minHeight: 120); HStack { Button("更自然") { draft += " 想聽聽你的感受。" }; Button("更簡短") { draft = String(draft.prefix(42)) } } }
                Section("接話建議") { Button("你今天也有遇到類似的事情嗎？") { draft += " 你今天也有遇到類似的事情嗎？" }; Button("下次我們可以一起完成。") { draft += " 下次我們可以一起完成。" } }
                Section { Button { store.saveMemory(title: "今天的生活片刻", body: draft); dismiss() } label: { Label("存成回憶卡", systemImage: "bookmark") }; Button("分享至樹圈") { store.addPost(draft); dismiss() } }
            }
            Section { Text("暖語芽不會自動傳送，也不會捏造回憶；送出前由你決定內容。") }.font(.footnote).foregroundStyle(.secondary)
        }.navigationTitle("暖語芽 AI").navigationBarTitleDisplayMode(.inline).toolbar { ToolbarItem(placement: .cancellationAction) { Button("關閉") { dismiss() } } }
    }
    private func generate() { isGenerating = true; Task { try? await Task.sleep(for: .milliseconds(450)); draft = input.isEmpty ? "今天有一件小事想和你分享。" : "我想和你分享：\(input)"; isGenerating = false } }
}
