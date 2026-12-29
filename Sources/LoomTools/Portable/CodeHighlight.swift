import CLoomBridge
import Foundation

public struct LoomCodeDiagnostic: Equatable {
    public let line: Int
    public let column: Int
    public let message: String
    public let isError: Bool

    public init(line: Int, column: Int, message: String, isError: Bool = true) {
        self.line = line
        self.column = column
        self.message = message
        self.isError = isError
    }
}

public struct LoomCodeToken: Equatable {
    public enum Kind: String, CaseIterable {
        case keyword, view, string, number, comment, symbol, enumCase, binding, interpolation
        case library, member, state, key, literal
    }

    public let kind: Kind
    public let range: NSRange
}

extension LoomCodeToken {
    static func classify(_ text: String, syntax: CodeTyping.Syntax, libraries: Set<String>) -> [LoomCodeToken] {
        CodeTokenPages(text, syntax: syntax, libraries: libraries).tokens()
    }

    fileprivate static let kinds = Kind.allCases

    fileprivate static func read(_ guess: Int, _ fill: (inout [LoomCodeColour]) -> Int) -> [LoomCodeToken] {
        var count = 0
        let found = Array(LoomCodeColour(), room: guess) { tokens in
            count = fill(&tokens)
            return min(count, guess)
        }
        return count > guess ? read(count, fill) : found.map { LoomCodeToken(kind: kinds[Int($0.kind)], range: NSRange($0.range)) }
    }
}

private extension Set<String> {
    var listed: String { joined(separator: "\n") }
}

struct CodeTokenPages {
    private var handle: CodeHandle

    init(_ text: String = "", syntax: CodeTyping.Syntax = .plain, libraries: Set<String> = []) {
        let units = Array(text.utf16), names = libraries.listed
        handle = CodeHandle(loom_code_tokens_new(units, units.count, syntax.rawValue, names, names.utf8.count))
    }

    init(_ buffer: CodeBuffer, syntax: CodeTyping.Syntax, libraries: Set<String>) {
        let names = libraries.listed
        handle = CodeHandle(buffer.use { loom_code_tokens_buffer($0, syntax.rawValue, names, names.utf8.count) })
    }

    func tokens() -> [LoomCodeToken] { tokens(in: 0..<Int.max) }

    func tokens(in range: Range<Int>) -> [LoomCodeToken] {
        handle.use { id in LoomCodeToken.read(min(range.count, 256)) { loom_code_tokens_in(id, range.lowerBound, range.upperBound, &$0, $0.count) } }
    }

    func kind(at offset: Int) -> LoomCodeToken.Kind? {
        let kind = handle.use { loom_code_tokens_kind($0, offset) }
        return kind < 0 ? nil : LoomCodeToken.kinds[Int(kind)]
    }

    mutating func replace(_ change: CodeChange, in buffer: CodeBuffer) {
        handle.change { id in buffer.use { loom_code_tokens_replace(id, $0, change.bridged) } }
    }
}

struct CodeRepaint: Equatable {
    let range: NSRange
    let tokens: [LoomCodeToken]
}

struct CodeHighlight {
    private var handle = CodeHandle(loom_code_highlight_new())

    mutating func noteEdit(_ range: NSRange, changeInLength delta: Int, syntax: CodeTyping.Syntax) {
        handle.change { loom_code_highlight_note($0, range.location, range.length, delta, syntax.rawValue) }
    }

    mutating func discardEdits() { handle.change(loom_code_highlight_discard) }

    mutating func repaintAll(_ source: String, length: Int, syntax: CodeTyping.Syntax, libraries: Set<String>) -> CodeRepaint {
        let units = (source as NSString).units(NSRange(location: 0, length: length)), names = libraries.listed
        let repaint = handle.change { loom_code_highlight_all($0, units, units.count, syntax.rawValue, names, names.utf8.count) }
        return painted(repaint) ?? CodeRepaint(range: NSRange(location: 0, length: length), tokens: [])
    }

    mutating func repaintEdit(_ source: @autoclosure () -> String, length: Int, syntax: CodeTyping.Syntax, libraries: Set<String>) -> CodeRepaint? {
        guard syntax == .loom, let edit = change(source, length: length) else { return nil }
        let names = libraries.listed
        let repaint = handle.change { loom_code_highlight_edit($0, edit.change, edit.units, edit.units.count, syntax.rawValue, names, names.utf8.count) }
        return painted(repaint)
    }

    mutating func repaintJSONEdit(_ source: @autoclosure () -> String, length: Int, syntax: CodeTyping.Syntax, lines: inout LineOffsetIndex) -> CodeRepaint? {
        guard syntax == .json, let edit = change(source, length: length) else { return nil }
        let repaint = lines.change { lines in handle.change { loom_code_highlight_json($0, lines, edit.change, edit.units, edit.units.count, syntax.rawValue) } }
        return painted(repaint)
    }

    private func painted(_ repaint: LoomCodeRepaint) -> CodeRepaint? {
        guard repaint.present else { return nil }
        return CodeRepaint(range: NSRange(repaint.range), tokens: handle.use { id in
            LoomCodeToken.read(repaint.count) { loom_code_highlight_tokens(id, &$0, $0.count) }
        })
    }

    private func change(_ source: () -> String, length: Int) -> (change: LoomCodeChange, units: [UInt16])? {
        let change = handle.use { loom_code_highlight_change($0, length) }
        guard change.present else { return nil }
        return (change, (source() as NSString).units(NSRange(location: change.location, length: change.inserted)))
    }
}
