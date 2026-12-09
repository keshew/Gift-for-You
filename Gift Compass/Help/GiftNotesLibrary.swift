import Foundation

struct GiftNote: Codable, Identifiable, Equatable {
    let id: String
    let title: String
    let summary: String

    var steps: [String] {
        switch id {
        case "people": return [
            "Open People and add someone you buy gifts for.",
            "Save their birthday, sizes, favorite brands and any details you want to remember.",
            "Keep wishes and gift ideas in their profile so they are easy to find next time."
        ]
        case "ideas": return [
            "Add an idea to the person’s profile with a name, estimated price and store.",
            "Write down why the gift fits them, and add a photo if it helps.",
            "Review saved ideas before the next occasion and update their status as you plan."
        ]
        case "history": return [
            "Record a gift in the recipient’s profile after you give it.",
            "Add the occasion, price and their reaction while you still remember the details.",
            "Check past gifts before choosing another one to avoid unwanted repeats."
        ]
        case "backup": return [
            "Open Export in Settings and choose Backup to save a full copy. Use Data & Backup when you want to import a saved copy.",
            "Save a full backup in Files before changing devices or erasing local data.",
            "Keep a copy of your current data before importing a backup. Review the confirmation before restoring or erasing anything."
        ]
        case "occasions": return [
            "Add birthdays to your people profiles and review upcoming dates in Occasions.",
            "Browse gifts by occasion when you want to remember what you gave before.",
            "Enable birthday reminders in Settings if you want a local reminder the day before. Allow notifications in iOS Settings too."
        ]
        default: return []
        }
    }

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
