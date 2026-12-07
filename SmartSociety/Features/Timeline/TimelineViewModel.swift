import Foundation

struct TimelineFeedItem: Codable {
    let feedId: String
    let authorName: String
    let authorUnit: String
    let postText: String
    let postImageUrl: String?
    let likesCount: Int
    let commentsCount: Int
    let timestamp: String
    var isLikedByMe: Bool
    
    enum CodingKeys: String, CodingKey {
        case feedId = "feed_id"
        case authorName = "user_name"
        case authorUnit = "user_unit"
        case postText = "feed_description"
        case postImageUrl = "feed_image"
        case likesCount = "like_count"
        case commentsCount = "comment_count"
        case timestamp = "created_at"
        case isLikedByMe = "is_liked"
    }
}

final class TimelineViewModel: BaseViewModel {
    
    private(set) var feeds: [TimelineFeedItem] = []
    var onFeedsUpdated: (() -> Void)?
    
    func fetchTimelineFeeds() {
        setState(.loading)
        
        // Mock / API call
        self.feeds = [
            TimelineFeedItem(feedId: "1", authorName: "Society Management", authorUnit: "Committee", postText: "Diwali Celebration party starts this Saturday at 7:00 PM in the Clubhouse Lawn! Everyone is invited with family.", postImageUrl: nil, likesCount: 42, commentsCount: 9, timestamp: "2 hours ago", isLikedByMe: true),
            TimelineFeedItem(feedId: "2", authorName: "Dr. Arvind Mehta", authorUnit: "Block B-101", postText: "Found a set of Honda car keys near Tower A elevator lobby. Please collect from security guard room.", postImageUrl: nil, likesCount: 8, commentsCount: 2, timestamp: "5 hours ago", isLikedByMe: false)
        ]
        
        setState(.success)
        onFeedsUpdated?()
    }
    
    func toggleLike(feedId: String) {
        if let index = feeds.firstIndex(where: { $0.feedId == feedId }) {
            var item = feeds[index]
            item.isLikedByMe.toggle()
            feeds[index] = item
            onFeedsUpdated?()
        }
    }
}
