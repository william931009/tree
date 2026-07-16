import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            HomeView().tabItem { Label("首頁", systemImage: "map.fill") }
            CirclesView().tabItem { Label("樹圈", systemImage: "person.3.fill") }
            SharedTreeView().tabItem { Label("共生樹", systemImage: "leaf.fill") }
            ToolsView().tabItem { Label("工具", systemImage: "heart.text.square.fill") }
            ProfileView().tabItem { Label("我的", systemImage: "person.crop.circle") }
        }
        .tint(ShikijuTheme.primary)
    }
}
