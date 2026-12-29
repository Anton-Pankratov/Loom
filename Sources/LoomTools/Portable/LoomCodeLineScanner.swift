import CLoomBridge
import Foundation
import LoomBridge

enum LoomCodeInlineColor: Equatable {
    case token(String)
    case hex(String)
}

enum LoomCodeLineScanner {
    static func colorTokens(in line: String, limit: Int = 3) -> [LoomCodeInlineColor] {
        words(in: line, images: false, limit: limit).map { $0.hasPrefix("#") ? .hex($0) : .token($0) }
    }

    static func imageCalls(in line: String, limit: Int = 2) -> [String] { words(in: line, images: true, limit: limit) }

    private static func words(in line: String, images: Bool, limit: Int) -> [String] {
        let units = (line as NSString).units, words = loom_code_line_words(images, units, units.count, max(0, limit))
        guard words.length > 0 else { return [] }
        return (try? words.bytes())?.split(separator: 10).map { String(decoding: $0, as: UTF8.self) } ?? []
    }
}
