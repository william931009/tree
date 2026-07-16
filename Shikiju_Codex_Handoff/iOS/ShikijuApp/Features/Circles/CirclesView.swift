import SwiftUI

struct CirclesView: View {
    @EnvironmentObject private var store: AppStore
    @State private var selectedCircle = "全部"
    @State private var showComposer = false
    var body: some View {
        NavigationStack {
            List {
                Picker("樹圈", selection: $selectedCircle) { ForEach(["全部", "日常樹圈", "散步夥伴"], id: \.self) { Text($0) } }.pickerStyle(.segmented).listRowBackground(Color.clear)
                ForEach(store.posts.filter { selectedCircle == "全部" || $0.circle == selectedCircle }) { post in
                    NavigationLink(value: post.id) { PostRow(post: post) }.swipeActions { Button("檢舉", role: .destructive) { }; Button("封鎖") { }.tint(.orange) }
                }
            }.scrollContentBackground(.hidden).background(ShikijuTheme.background).navigationTitle("樹圈")
                .toolbar { Button { showComposer = true } label: { Label("新增貼文", systemImage: "square.and.pencil") } }
                .navigationDestination(for: UUID.self) { PostDetailView(postID: $0) }
                .sheet(isPresented: $showComposer) { PostComposerView() }
        }
    }
}

private struct PostRow: View {
    let post: CirclePost
    var body: some View { VStack(alignment: .leading, spacing: 8) { HStack { Text(post.author).font(.headline); Spacer(); Text(post.circle).font(.caption).foregroundStyle(.secondary) }; Text(post.body); HStack { Label("\(post.likes)", systemImage: post.isLiked ? "heart.fill" : "heart"); Label("\(post.comments.count)", systemImage: "bubble.right") }.font(.caption).foregroundStyle(ShikijuTheme.primary) }.padding(.vertical, 8) }
}

private struct PostDetailView: View {
    @EnvironmentObject private var store: AppStore
    let postID: UUID
    @State private var comment = ""
    @State private var notice: String?
    private var post: CirclePost? { store.posts.first { $0.id == postID } }
    var body: some View {
        List { if let post { Section { Text(post.body).font(.title3); Button { store.toggleLike(postID) } label: { Label(post.isLiked ? "已回應" : "送出回應", systemImage: post.isLiked ? "heart.fill" : "heart") } }; Section("留言") { ForEach(post.comments) { item in VStack(alignment: .leading) { Text(item.author).font(.caption.bold()); Text(item.body) } }; HStack { TextField("寫下友善留言", text: $comment); Button("送出") { store.addComment(comment, to: postID); comment = "" }.disabled(comment.trimmingCharacters(in: .whitespaces).isEmpty) } }; Section("社群安全") { Button("檢舉貼文", role: .destructive) { notice = "已收到檢舉，我們會進行審查。" }; Button("封鎖此使用者", role: .destructive) { notice = "已封鎖此使用者。" }; if post.isMine { Button("刪除自己的貼文", role: .destructive) { store.posts.removeAll { item in item.id == postID } } }; Link("聯絡客服", destination: URL(string: "mailto:support@shikiju.example")!) } } }
        .navigationTitle("貼文").alert("完成", isPresented: .init(get: { notice != nil }, set: { if !$0 { notice = nil } })) { Button("好") { notice = nil } } message: { Text(notice ?? "") }
    }
}

private struct PostComposerView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    var body: some View { NavigationStack { Form { TextField("分享一段生活…", text: $text, axis: .vertical).lineLimit(5...10); Text("只有按下發布後才會分享。送出後仍可刪除。") }.navigationTitle("新增貼文").toolbar { ToolbarItem(placement: .cancellationAction) { Button("取消") { dismiss() } }; ToolbarItem(placement: .confirmationAction) { Button("發布") { store.addPost(text); dismiss() }.disabled(text.trimmingCharacters(in: .whitespaces).isEmpty) } } } }
}
