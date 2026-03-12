import Foundation

/// Represents the available tones/moods for message rewriting.
/// Each mood carries a display name, emoji, and system prompt for the AI.
enum Mood: String, CaseIterable, Identifiable {
    case professional
    case friendly
    case funny
    case romantic
    case flirty
    case polite
    case shortAndCrisp
    case assertive

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .professional: return "Professional"
        case .friendly: return "Friendly"
        case .funny: return "Funny"
        case .romantic: return "Romantic"
        case .flirty: return "Flirty"
        case .polite: return "Polite"
        case .shortAndCrisp: return "Short & Crisp"
        case .assertive: return "Assertive"
        }
    }

    var emoji: String {
        switch self {
        case .professional: return "💼"
        case .friendly: return "😊"
        case .funny: return "😂"
        case .romantic: return "❤️"
        case .flirty: return "😏"
        case .polite: return "🙏"
        case .shortAndCrisp: return "⚡"
        case .assertive: return "💪"
        }
    }

    var systemPrompt: String {
        switch self {
        case .professional:
            return "Rewrite the following message in a professional and formal tone. Keep the original meaning and context intact. Be concise and business-appropriate."
        case .friendly:
            return "Rewrite the following message in a warm, friendly, and approachable tone. Keep the original meaning and context intact. Sound natural and personable."
        case .funny:
            return "Rewrite the following message in a humorous and witty tone. Keep the original meaning and context intact. Add light humor without being offensive."
        case .romantic:
            return "Rewrite the following message in a romantic and affectionate tone. Keep the original meaning and context intact. Be sweet and heartfelt."
        case .flirty:
            return "Rewrite the following message in a playful and flirty tone. Keep the original meaning and context intact. Be charming and subtly suggestive without being inappropriate."
        case .polite:
            return "Rewrite the following message in a very polite and courteous tone. Keep the original meaning and context intact. Be respectful and considerate."
        case .shortAndCrisp:
            return "Rewrite the following message to be as short and concise as possible. Keep the original meaning intact. Remove all unnecessary words. Be direct."
        case .assertive:
            return "Rewrite the following message in a confident and assertive tone. Keep the original meaning and context intact. Be direct, clear, and commanding without being aggressive."
        }
    }
}
