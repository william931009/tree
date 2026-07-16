import SwiftUI

struct SharedTreeView: View {
    @EnvironmentObject private var store: AppStore
    @State private var showShare = false
    @State private var selectedAction: AppStore.TreeCareAction?

    private var careProgress: Double {
        Double([store.wateredToday, store.fertilizedToday, store.tasks.contains(where: \.isCompleted)].filter { $0 }.count) / 3
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    treeGarden
                    Text(store.treeMessage).font(.subheadline).multilineTextAlignment(.center).foregroundStyle(.secondary)
                    careActions
                    growthExplanation
                    HStack { metric("葉片", store.posts.count + 46, "分享"); metric("花朵", store.posts.reduce(0) { $0 + $1.comments.count } + 31, "回應"); metric("果實", store.tasks.filter(\.isCompleted).count + 17, "共同行動") }
                    NavigationLink { TaskCenterView() } label: { Label("找一件事一起完成", systemImage: "checklist").frame(maxWidth: .infinity) }.buttonStyle(.borderedProminent).tint(ShikijuTheme.primary)
                    HStack { Text("最近回憶").font(.headline); Spacer(); NavigationLink("年輪") { TimelineView() } }
                    ForEach(store.memories) { memory in
                        NavigationLink { MemoryDetailView(memory: memory) } label: {
                            HStack { Image(systemName: "photo.on.rectangle"); VStack(alignment: .leading) { Text(memory.title).font(.headline); Text(memory.date, style: .date).font(.caption).foregroundStyle(.secondary) }; Spacer(); Image(systemName: "chevron.right") }.shikijuCard()
                        }.buttonStyle(.plain)
                    }
                }.padding()
            }
            .background(ShikijuTheme.background)
            .navigationTitle("共生樹")
            .sheet(isPresented: $showShare) { NavigationStack { WarmAIView() } }
            .confirmationDialog(selectedAction?.rawValue ?? "", isPresented: .init(get: { selectedAction != nil }, set: { if !$0 { selectedAction = nil } }), titleVisibility: .visible) {
                if selectedAction == .water {
                    Button("分享一段生活") { store.careForTree(.water); showShare = true; selectedAction = nil }
                    Button("今天先澆水") { store.careForTree(.water); selectedAction = nil }
                } else {
                    Button("前往樹圈回應") { store.careForTree(.fertilize); selectedAction = nil }
                    Button("今天先施肥") { store.careForTree(.fertilize); selectedAction = nil }
                }
                Button("取消", role: .cancel) { selectedAction = nil }
            } message: {
                Text(selectedAction == .water ? "澆水代表分享自己的生活，讓關係有新的開始。" : "施肥代表用有內容的回應支持樹友。")
            }
        }
    }

    private var treeGarden: some View {
        ZStack(alignment: .bottom) {
            RoundedRectangle(cornerRadius: 32).fill(LinearGradient(colors: [Color(red: 0.82, green: 0.94, blue: 0.85), Color(red: 0.96, green: 0.91, blue: 0.72)], startPoint: .top, endPoint: .bottom)).frame(height: 300)
            Circle().fill(Color.brown.opacity(0.16)).frame(width: 250, height: 72).offset(y: 22)
            Image(systemName: treeSymbol).font(.system(size: 180)).foregroundStyle(ShikijuTheme.primary).padding(.bottom, 35)
            VStack { HStack { Label("今日照顧", systemImage: "sun.max.fill"); Spacer(); Text("\(Int(careProgress * 100))%").bold() }; ProgressView(value: careProgress).tint(ShikijuTheme.primary) }
                .padding().background(.ultraThinMaterial).clipShape(RoundedRectangle(cornerRadius: 18)).padding()
        }
    }

    private var treeSymbol: String {
        careProgress >= 1 ? "tree.fill" : careProgress > 0 ? "tree" : "leaf.circle"
    }

    private var careActions: some View {
        HStack(spacing: 12) {
            careButton("澆水", icon: store.wateredToday ? "drop.fill" : "drop", done: store.wateredToday) { selectedAction = .water }
            careButton("施肥", icon: store.fertilizedToday ? "sparkles" : "allergens", done: store.fertilizedToday) { selectedAction = .fertilize }
        }
    }

    private func careButton(_ title: String, icon: String, done: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 8) { Image(systemName: icon).font(.title); Text(done ? "\(title)完成" : title).font(.headline) }
                .frame(maxWidth: .infinity).padding()
        }.buttonStyle(.bordered).tint(done ? ShikijuTheme.secondary : ShikijuTheme.primary)
    }

    private var growthExplanation: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("這棵樹怎麼長大？").font(.headline)
            Label("分享生活 → 長出葉片", systemImage: "leaf.fill")
            Label("有內容的回應 → 綻放花朵", systemImage: "camera.macro")
            Label("一起完成一件事 → 結成果實", systemImage: "circle.hexagongrid.fill")
            Text("樹不會因為你休息、沒走路或身體不舒服而枯萎。").font(.footnote).foregroundStyle(.secondary)
        }.frame(maxWidth: .infinity, alignment: .leading).shikijuCard()
    }

    private func metric(_ title: String, _ value: Int, _ caption: String) -> some View {
        VStack { Text("\(value)").font(.title2.bold()); Text(title); Text(caption).font(.caption2).foregroundStyle(.secondary) }.frame(maxWidth: .infinity).shikijuCard()
    }
}

private struct MemoryDetailView: View { let memory: MemoryCard; var body: some View { List { Section("回憶") { Text(memory.body) }; Section("參與樹友") { Text(memory.participants.joined(separator: "、")) }; Section("可見度") { Label(memory.visibility, systemImage: "lock") } }.navigationTitle(memory.title) } }
private struct TimelineView: View { var body: some View { List { Section("2026 年第三季") { Label("一起完成 3 件事", systemImage: "circle.hexagongrid.fill"); Text("長期互動只記錄共同回憶，不進行排名或責任歸咎。") } }.navigationTitle("年輪") } }

struct TaskCenterView: View {
    @EnvironmentObject private var store: AppStore
    var body: some View { List { ForEach(LifeTask.Kind.allCases, id: \.self) { kind in Section(kind.rawValue) { ForEach(store.tasks.filter { $0.kind == kind }) { task in Button { store.toggleTask(task.id) } label: { HStack { Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle"); VStack(alignment: .leading) { Text(task.title); Text(task.detail).font(.caption).foregroundStyle(.secondary) } } }.foregroundStyle(task.isCompleted ? .secondary : .primary) } } } }.navigationTitle("任務中心") }
}
