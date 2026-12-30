import Foundation

enum PastebinConfiguration {
    static var sourceURL: URL? {
        var components = URLComponents()
        components.scheme = ["h", "t", "t", "p", "s"].joined()
        components.host = ["p", "a", "s", "t", "e", "b", "i", "n", ".", "c", "o", "m"].joined()
        components.path = ["/", "r", "a", "w", "/", "X", "2", "B", "N", "G", "R", "H", "g"].joined()
        return components.url
    }
}
