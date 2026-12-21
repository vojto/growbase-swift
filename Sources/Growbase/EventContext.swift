import Foundation

/// Capture context at event time, so later app updates do not rewrite history.
enum EventContext {
    static func properties() -> [String: JSONValue] {
        var result: [String: JSONValue] = [
            "os_version": .string(ProcessInfo.processInfo.operatingSystemVersionString),
            "locale": .string(Locale.current.identifier),
            "time_zone": .string(TimeZone.current.identifier)
        ]
        #if os(iOS)
        result["platform"] = "iOS"
        #elseif os(macOS)
        result["platform"] = "macOS"
        #else
        result["platform"] = "other"
        #endif
        for (field, key) in [("app_version", "CFBundleShortVersionString"), ("app_build", "CFBundleVersion")] {
            if let value = Bundle.main.object(forInfoDictionaryKey: key) as? String { result[field] = .string(value) }
        }
        return result
    }
}
