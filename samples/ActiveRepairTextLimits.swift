// Excerpt from fixin for iOS's private source, shown for illustration. Trimmed in places.
// © 2026 AM Solutions, LLC. All rights reserved; see LICENSE in the repository root.

    // A Live Activity fails to start or update over 4 KB, title and all, and
    // people can type anything into a step. These leave room however it encodes:
    // far more text than the card can draw, in any language.
    static let stepTextLimit = 1_200
    static let titleLimit = 240

    /// Cut to fit in bytes, not characters, because one emoji can be 25 of them.
    static func clipped(_ text: String, toBytes limit: Int) -> String {
        guard text.utf8.count > limit else { return text }
        let ellipsis = "…"
        var clipped = ""
        var used = ellipsis.utf8.count
        for character in text {
            used += character.utf8.count
            guard used <= limit else { break }
            clipped.append(character)
        }
        return clipped + ellipsis
    }
