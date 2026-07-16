import Foundation

@MainActor
final class AppStore: ObservableObject {
    enum TreeCareAction: String { case water = "澆水", fertilize = "施肥" }

    @Published var posts = MockData.posts
    @Published var memories = MockData.memories
    @Published var tasks = MockData.tasks
    @Published var savedMessage: String?
    @Published var visitedTouchpointIDs: Set<UUID> = []
    @Published var isSignedIn: Bool
    @Published var userName = "林小樹"
    @Published var wateredToday = false
    @Published var fertilizedToday = false
    @Published var treeMessage = "今天可以從分享或回應開始照顧這棵樹。"
    @Published var authError: String?

    private let defaults = UserDefaults.standard

    init() {
        isSignedIn = UserDefaults.standard.bool(forKey: "isSignedIn")
        userName = UserDefaults.standard.string(forKey: "userName") ?? "林小樹"
    }

    func toggleLike(_ id: UUID) {
        guard let index = posts.firstIndex(where: { $0.id == id }) else { return }
        posts[index].isLiked.toggle()
        posts[index].likes += posts[index].isLiked ? 1 : -1
    }

    func addComment(_ text: String, to id: UUID) {
        let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty, let index = posts.firstIndex(where: { $0.id == id }) else { return }
        posts[index].comments.append(.init(id: UUID(), author: "林小樹", body: clean))
    }

    func addPost(_ text: String) {
        let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        posts.insert(.init(id: UUID(), author: "林小樹", circle: "日常樹圈", body: clean, likes: 0, comments: [], isMine: true), at: 0)
    }

    func saveMemory(title: String, body: String) {
        memories.insert(.init(id: UUID(), title: title, date: .now, body: body, participants: ["林小樹"], visibility: "私人"), at: 0)
        savedMessage = "已存成回憶卡"
    }

    func toggleTask(_ id: UUID) {
        guard let index = tasks.firstIndex(where: { $0.id == id }) else { return }
        tasks[index].isCompleted.toggle()
    }

    func toggleVisited(_ id: UUID) {
        if visitedTouchpointIDs.contains(id) {
            visitedTouchpointIDs.remove(id)
        } else {
            visitedTouchpointIDs.insert(id)
        }
    }

    func signInDemo(name: String = "林小樹") {
        userName = name
        isSignedIn = true
        defaults.set(true, forKey: "isSignedIn")
        defaults.set(name, forKey: "userName")
    }

    func register(email: String, password: String, name: String) -> Bool {
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard cleanEmail.contains("@"), password.count >= 6, !name.trimmingCharacters(in: .whitespaces).isEmpty else {
            authError = "請輸入有效 Email、名字與至少 6 個字元的密碼。"
            return false
        }
        defaults.set(password, forKey: "account.password.\(cleanEmail)")
        defaults.set(name, forKey: "account.name.\(cleanEmail)")
        defaults.set(cleanEmail, forKey: "currentEmail")
        signInDemo(name: name)
        return true
    }

    func signIn(email: String, password: String) -> Bool {
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard defaults.string(forKey: "account.password.\(cleanEmail)") == password else {
            authError = "Email 或密碼不正確；若尚未建立帳號，請先註冊。"
            return false
        }
        defaults.set(cleanEmail, forKey: "currentEmail")
        signInDemo(name: defaults.string(forKey: "account.name.\(cleanEmail)") ?? "樹友")
        return true
    }

    func signOut() {
        isSignedIn = false
        defaults.set(false, forKey: "isSignedIn")
    }

    func careForTree(_ action: TreeCareAction) {
        switch action {
        case .water:
            wateredToday = true
            treeMessage = "澆水完成。分享一段生活，會讓共生樹長出新葉。"
        case .fertilize:
            fertilizedToday = true
            treeMessage = "施肥完成。回應一位樹友，會讓共生樹開花。"
        }
    }
}
