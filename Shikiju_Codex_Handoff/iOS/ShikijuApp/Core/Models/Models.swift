import Foundation
import CoreLocation

struct LifeTouchpoint: Identifiable, Hashable {
    let id: UUID
    let name: String
    let category: String
    let coordinate: CLLocationCoordinate2D
    let prompt: String
    let distance: String
    let taskTitle: String?

    static func == (lhs: Self, rhs: Self) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

enum NearbyPlaceKind: String, CaseIterable {
    case park = "公園"
    case station = "車站"
    case seniorCare = "長照據點"
    case library = "圖書館"
    case community = "社區中心"

    var searchQuery: String {
        switch self {
        case .park: "公園"
        case .station: "捷運站 OR 火車站"
        case .seniorCare: "養老院 OR 長照中心 OR 日照中心"
        case .library: "圖書館"
        case .community: "社區活動中心"
        }
    }

    var taskTitle: String {
        switch self {
        case .park: "拍下今天最喜歡的一棵樹"
        case .station: "記錄一段今天的移動與目的地"
        case .seniorCare: "留下一句關心或詢問公開活動"
        case .library: "找一本想和樹友分享的書"
        case .community: "看看近期可以共同參與的活動"
        }
    }

    var prompt: String {
        switch self {
        case .park: "這片綠意讓你想到誰或哪一段回憶？"
        case .station: "今天要去哪裡？有沒有一個人想和他分享旅程？"
        case .seniorCare: "有沒有一句溫暖的問候想送給身邊的人？"
        case .library: "最近有什麼故事或知識想和樹友交換？"
        case .community: "有沒有一件事想邀請附近的樹友一起完成？"
        }
    }
}

struct LifeRoute: Identifiable, Hashable {
    let id: UUID
    let name: String
    let summary: String
    let touchpointIDs: [UUID]
}

struct CirclePost: Identifiable, Hashable {
    let id: UUID
    let author: String
    let circle: String
    var body: String
    var likes: Int
    var comments: [PostComment]
    var isLiked = false
    let isMine: Bool
}

struct PostComment: Identifiable, Hashable {
    let id: UUID
    let author: String
    let body: String
}

struct MemoryCard: Identifiable, Hashable {
    let id: UUID
    let title: String
    let date: Date
    let body: String
    let participants: [String]
    let visibility: String
}

struct LifeTask: Identifiable, Hashable {
    enum Kind: String, CaseIterable { case personal = "個人", circle = "樹圈", community = "社區" }
    let id: UUID
    let title: String
    let detail: String
    let kind: Kind
    var isCompleted = false
}

enum ContentState: String, CaseIterable, Identifiable {
    case content = "有內容", loading = "載入中", empty = "空狀態", offline = "離線"
    var id: String { rawValue }
}
