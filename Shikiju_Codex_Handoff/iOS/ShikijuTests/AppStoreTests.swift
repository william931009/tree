import XCTest
@testable import Shikiju

@MainActor
final class AppStoreTests: XCTestCase {
    func testAddingPostTrimsAndInserts() {
        let store = AppStore()
        let count = store.posts.count
        store.addPost("  今天很好  ")
        XCTAssertEqual(store.posts.count, count + 1)
        XCTAssertEqual(store.posts.first?.body, "今天很好")
    }

    func testEmptyPostIsIgnored() {
        let store = AppStore()
        let count = store.posts.count
        store.addPost("   ")
        XCTAssertEqual(store.posts.count, count)
    }

    func testLikeCanToggleBack() {
        let store = AppStore()
        let post = store.posts[0]
        store.toggleLike(post.id)
        XCTAssertEqual(store.posts[0].likes, post.likes + 1)
        store.toggleLike(post.id)
        XCTAssertEqual(store.posts[0].likes, post.likes)
    }

    func testSavingMemoryUsesPrivateVisibility() {
        let store = AppStore()
        store.saveMemory(title: "片刻", body: "內容")
        XCTAssertEqual(store.memories.first?.visibility, "私人")
    }
}
