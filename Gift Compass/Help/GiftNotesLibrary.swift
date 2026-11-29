import Combine
import Foundation

struct GiftNote: Codable, Identifiable, Equatable {
    let id: String
    let title: String
    let summary: String

    var symbol: String {
        switch id {
        case "people": return "person.crop.rectangle"
        case "ideas": return "lightbulb"
        case "history": return "gift"
        case "backup": return "externaldrive"
        case "occasions": return "calendar"
        default: return "book"
        }
    }

    static let builtIn: [Self] = [
        .init(id: "people", title: "Start with a person", summary: "Keep birthdays, sizes, favorite brands and wishlists in one profile."),
        .init(id: "ideas", title: "Keep the reason with the idea", summary: "Save a possible gift with a budget, store and a note about why it fits."),
        .init(id: "history", title: "Remember what you gave", summary: "Record an occasion, the recipient’s reaction and gifts to avoid repeating."),
        .init(id: "backup", title: "Take a copy with you", summary: "Choose the right export, save a full backup and restore it deliberately."),
        .init(id: "occasions", title: "Plan around the next occasion", summary: "Review upcoming birthdays and browse gifts by occasion."),
    ]
}

@MainActor
final class GiftNotesLibrary: ObservableObject {
    static let shared = GiftNotesLibrary()
    static let endpoint = URL(string: "https://giftforyou.cyou/gift-notes.php")!
    @Published private(set) var topics: [GiftNote]
    private let defaults: UserDefaults
    private let storageKey = "gift-for-you.help.topics.v1"
    private var loading = false
    private var refreshed = false

    private struct Reply: Decodable {
        struct Payload: Decodable { let topics: [GiftNote] }
        let success: Bool
        let app: String
        let data: Payload
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let saved = defaults.data(forKey: storageKey)
            .flatMap { try? JSONDecoder().decode([GiftNote].self, from: $0) } ?? []
        topics = Self.merge(saved)
    }

    static func guideURL(for topic: GiftNote) -> URL {
        endpoint.appending(queryItems: [
            .init(name: "type", value: "guide"), .init(name: "topic", value: topic.id)
        ])
    }

    func refresh(clientID: String, session: URLSession = .shared) {
        guard !loading, !refreshed else { return }
        loading = true
        var request = URLRequest(url: Self.endpoint.appending(queryItems: [.init(name: "type", value: "topics")]), timeoutInterval: 15)
        request.setValue(clientID, forHTTPHeaderField: "Client-Id")
        session.dataTask(with: request) { data, response, error in
            Task { @MainActor in
                self.loading = false
                guard error == nil, let response = response as? HTTPURLResponse,
                      (200..<300).contains(response.statusCode), let data,
                      let reply = try? JSONDecoder().decode(Reply.self, from: data),
                      reply.success, reply.app == "gift-for-you",
                      reply.data.topics.contains(where: { candidate in
                          GiftNote.builtIn.contains { $0.id == candidate.id }
                      }) else { return }
                self.topics = Self.merge(reply.data.topics)
                if let encoded = try? JSONEncoder().encode(self.topics) {
                    self.defaults.set(encoded, forKey: self.storageKey)
                }
                self.refreshed = true
            }
        }.resume()
    }

    private static func merge(_ received: [GiftNote]) -> [GiftNote] {
        GiftNote.builtIn.map { local in
            guard let remote = received.first(where: { $0.id == local.id }),
                  !remote.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                  !remote.summary.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return local }
            return remote
        }
    }
}
