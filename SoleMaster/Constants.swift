import Foundation

enum Constants {
    /// Числовий ID з App Store Connect, напр. "1234567890".
    /// Поки nil, кнопку «Share app» приховано.
    static let appStoreID: String? = nil

    static let supportEmail = "santosrafael200160@gmail.com"

    static var supportURL: URL? { URL(string: "mailto:\(supportEmail)") }

    static var appURL: URL? {
        appStoreID.flatMap { URL(string: "https://apps.apple.com/app/id\($0)") }
    }

    static var shareItems: [Any] {
        guard let appURL else { return [] }
        return ["Find joy in everyday moments with Sole Master:", appURL]
    }
}
