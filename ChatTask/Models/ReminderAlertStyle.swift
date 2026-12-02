import Foundation

/// How loudly a task reminder alerts. Kept free of SwiftData so parsing code can use it without the model layer.
enum ReminderAlertStyle: String, Codable, CaseIterable, Identifiable {
    case normal
    case important

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .normal: return "Normal"
        case .important: return "Important"
        }
    }

    /// Stored `alertStyleRaw` and legacy values → `normal` or `important`.
    static func resolved(fromRaw raw: String?) -> ReminderAlertStyle {
        guard let raw = raw?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty else {
            return .normal
        }
        if let legacy = migrateLegacyStoredRawValue(raw) {
            return legacy
        }
        if let style = ReminderAlertStyle(rawValue: raw) {
            return style
        }
        return parsed(fromRaw: raw) ?? .normal
    }

    /// Parses voice/LLM aliases; returns nil when the string is not a known alert style.
    static func parsed(fromRaw raw: String?) -> ReminderAlertStyle? {
        guard let raw = raw?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty else {
            return nil
        }
        if let legacy = migrateLegacyStoredRawValue(raw) {
            return legacy
        }
        if let style = ReminderAlertStyle(rawValue: raw) {
            return style
        }
        let collapsed = raw
            .replacingOccurrences(of: "_", with: "")
            .replacingOccurrences(of: "-", with: "")
            .replacingOccurrences(of: " ", with: "")
            .lowercased()
        switch collapsed {
        case "silent", "quiet", "nosound", "mute", "muted", "静音", "不要声音",
             "default", "normal", "standard", "普通", "普通提醒",
             "sound", "soundonly", "vibration", "vibrate", "vibrationonly", "vibrateonly":
            return .normal
        case "important", "loud", "strong", "alarmlike",
             "soundandvibration", "soundvibration", "sound+vibration",
             "重要", "重要提醒", "明显一点", "聲音大一點", "声音大一点":
            return .important
        default:
            return nil
        }
    }

    private static func migrateLegacyStoredRawValue(_ raw: String) -> ReminderAlertStyle? {
        switch raw {
        case "silent", "default":
            return .normal
        default:
            return nil
        }
    }
}
