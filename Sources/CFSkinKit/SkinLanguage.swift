//
//  SkinLanguage.swift
//  CFSkinKit
//

import Foundation

/// A language supported by the app.
///
/// CFSkinKit does not define any language itself. Declare your own constants:
///
/// ```swift
/// extension SkinLanguage {
///     static let english = SkinLanguage(code: "en", displayName: "English")
///     static let simplifiedChinese = SkinLanguage(code: "zh-Hans", displayName: "简体中文")
/// }
/// ```
public struct SkinLanguage: Hashable, Sendable {
    /// The language code. Must match the `.lproj` folder name, for example `"en"` or `"zh-Hans"`.
    public let code: String
    /// The name shown to users, usually written in the language itself.
    public let displayName: String

    public init(code: String, displayName: String) {
        self.code = code
        self.displayName = displayName
    }
}
