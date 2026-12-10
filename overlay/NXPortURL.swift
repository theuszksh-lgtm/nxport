import Foundation

enum NXPortURL {
    static func install(_ input: String) -> URL? {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let source = URLComponents(string: trimmed), source.scheme?.lowercased() == "https",
              let host = source.host, !host.isEmpty, source.user == nil, source.password == nil,
              source.path.lowercased().hasSuffix(".ipa"), let remote = source.url else { return nil }
        var target = URLComponents()
        target.scheme = "sidestore"
        target.host = "install"
        target.queryItems = [URLQueryItem(name: "url", value: remote.absoluteString)]
        return target.url
    }
}
