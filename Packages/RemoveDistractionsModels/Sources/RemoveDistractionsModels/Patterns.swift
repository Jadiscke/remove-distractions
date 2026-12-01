import Foundation

enum Patterns {
    static let slug = #"^[a-z][a-z0-9-]{0,63}$"#
    static let displayName = #"^\S(?:.*\S)?$"#
    static let bundleID = #"^[A-Za-z][A-Za-z0-9-]*(?:\.[A-Za-z][A-Za-z0-9-]*)+$"#
    static let domain = #"^(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,63}$"#
    static let urlPrefix =
        #"^https?:\/\/(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,63}(?::[0-9]{1,5})?(?:\/[A-Za-z0-9._~!$&'()*+,;=:@%-]*)*(?:\?[A-Za-z0-9._~!$&'()*+,;=:@%\/?-]*)?$"#
    static let clockTime = #"^([01][0-9]|2[0-3]):[0-5][0-9]$"#

    static func matches(_ value: String, pattern: String, minLength: Int, maxLength: Int) -> Bool {
        guard value.count >= minLength, value.count <= maxLength else { return false }
        return value.range(of: pattern, options: .regularExpression) != nil
    }
}
