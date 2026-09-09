import Foundation

enum AppLinks {
    static let website = URL(string: "https://afterglow-covers.akaethan.chatgpt.site/")!
    static let support = website.appending(path: "support/")
    static let privacy = website.appending(path: "privacy/")
    static let email = URL(string: "mailto:akaethanyt@gmail.com?subject=Afterglow%20Support")!
}
