import CLoomBridge
import Foundation

struct LineOffsetIndex {
    private var handle = CodeHandle(loom_code_lines_new())

    private var state: LoomCodeLineState { handle.use(loom_code_lines_state) }
    var lineCount: Int { state.count }
    var totalLength: Int { state.length }
    var mayContainNonASCII: Bool { state.non_ascii }
    var starts: [Int] { (1...lineCount).map(offset(forLine:)) }

    mutating func change<R>(_ call: (UInt64) -> R) -> R { handle.change(call) }

    mutating func rebuild(_ text: String) {
        let units = (text as NSString).units
        change { loom_code_lines_rebuild($0, units, units.count) }
    }

    mutating func applyEdit(range: NSRange, replacement: String, newLength: Int) -> Bool {
        let units = Array(replacement.utf16)
        return change { loom_code_lines_edit($0, range.location, range.length, units, units.count, newLength) }
    }

    func line(forOffset offset: Int) -> Int { handle.use { loom_code_lines_line($0, offset) } }
    func offset(forLine line: Int) -> Int { handle.use { loom_code_lines_start($0, line) } }

    func lineAndColumn(forOffset offset: Int) -> (line: Int, column: Int) {
        let line = line(forOffset: offset)
        return (line, max(1, offset - self.offset(forLine: line) + 1))
    }
}
