import Foundation
import CoreLocation

enum MockData {
    static let touchpoints = [
        LifeTouchpoint(id: UUID(), name: "中正公園", category: "公園", coordinate: .init(latitude: 25.0330, longitude: 121.5654), prompt: "今天的天氣讓你想到哪一次散步？", distance: "步行 6 分鐘", taskTitle: "拍一張喜歡的樹影"),
        LifeTouchpoint(id: UUID(), name: "社區活動中心", category: "社區", coordinate: .init(latitude: 25.0350, longitude: 121.5680), prompt: "有沒有一件事想邀請樹友一起完成？", distance: "步行 10 分鐘", taskTitle: "看看本週社區活動"),
        LifeTouchpoint(id: UUID(), name: "巷口小花園", category: "綠地", coordinate: .init(latitude: 25.0318, longitude: 121.5618), prompt: "最近有哪一種顏色讓你覺得舒服？", distance: "步行 4 分鐘", taskTitle: nil)
    ]
    static let route = LifeRoute(
        id: UUID(),
        name: "今日綠意散步",
        summary: "一段約 20 分鐘、可以隨時停下的生活路線",
        touchpointIDs: touchpoints.map(\.id)
    )
    static let comments = [PostComment(id: UUID(), author: "阿光", body: "光線真的很溫暖，謝謝你分享。")]
    static let posts = [
        CirclePost(id: UUID(), author: "小樹", circle: "日常樹圈", body: "今天在公園看到很漂亮的光，想和大家分享。", likes: 18, comments: comments, isMine: true),
        CirclePost(id: UUID(), author: "阿光", circle: "散步夥伴", body: "週末有人想一起走十分鐘嗎？", likes: 12, comments: [], isMine: false)
    ]
    static let memories = [
        MemoryCard(id: UUID(), title: "一起吃飯的午後", date: .now.addingTimeInterval(-86_400), body: "那天大家聊了很久，也約好下次再一起吃飯。", participants: ["小樹", "阿光"], visibility: "僅參與者"),
        MemoryCard(id: UUID(), title: "公園散步", date: .now.addingTimeInterval(-604_800), body: "我們在樹蔭下慢慢走完一圈。", participants: ["小樹", "美芳"], visibility: "樹圈可見")
    ]
    static let tasks = [
        LifeTask(id: UUID(), title: "寫下一件今天的小事", detail: "用文字、照片或聲音留下生活", kind: .personal),
        LifeTask(id: UUID(), title: "週末一起走十分鐘", detail: "和樹友約一段舒服的散步", kind: .circle),
        LifeTask(id: UUID(), title: "社區花圃整理", detail: "週六 09:00，社區活動中心集合", kind: .community)
    ]
}
