import Foundation
let remote = "https://example.org/game.ipa?token=a%2Bb&x=2"
let url = NXPortURL.install(remote)!
let parts = URLComponents(url: url, resolvingAgainstBaseURL: false)!
precondition(parts.scheme == "sidestore" && parts.host == "install")
precondition(parts.queryItems?.first?.value == remote)
for invalid in ["http://example.org/game.ipa", "file:///a.ipa", "https://user:pass@example.org/a.ipa", "https://example.org/a.zip", "", "sidestore://install"] {
    precondition(NXPortURL.install(invalid) == nil, invalid)
}
precondition(NXPortURL.install(" https://example.org/A.IPA ") != nil)
print("8 URL tests passed")
