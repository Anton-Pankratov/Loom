import CLoomBridge
import Foundation
import LoomBridge

extension LoomSyntax {
    public static func tokens(_ source: String) -> [LoomToken] {
        let bytes = Array(source.utf8)
        guard let words = try? loom_compiler_highlight(0, bytes, bytes.count).numbers(), words.count >= 3 else { return [] }
        return stride(from: 3, to: words.count - 2, by: 3).compactMap { at in
            LoomToken.Kind(rawValue: words[at]).map { LoomToken(kind: $0, range: NSRange(location: Int(words[at + 1]), length: Int(words[at + 2]))) }
        }
    }
}

public enum LoomFormatter {
    public static func format(_ source: String, indent: String = "    ") -> String { format(source, indent: indent, trackingLine: 1).text }

    package static func format(_ source: String, indent: String = "    ", trackingLine: Int) -> (text: String, line: Int) {
        guard let length = UInt32(exactly: indent.utf8.count), let line = UInt64(exactly: trackingLine) else { return (source, trackingLine) }
        let bytes = [0, 8, 16, 24].map { UInt8(truncatingIfNeeded: length >> $0) } + indent.utf8 + source.utf8
        guard let reply = try? loom_compiler_format(line, bytes, bytes.count).bytes(), let newline = reply.firstIndex(of: 10),
              let moved = Int(String(decoding: reply[..<newline], as: UTF8.self)) else { return (source, trackingLine) }
        return (String(decoding: reply[(newline + 1)...], as: UTF8.self), moved)
    }
}
