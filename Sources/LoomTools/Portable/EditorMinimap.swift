import CLoomBridge
import Foundation

enum EditorMinimap {
    static let defaultWidth: CGFloat = 68

    enum Role: UInt8 {
        case normal, keyword, view, string, comment
    }

    struct Raster {
        let lineCount: Int
        let logicalHeight: Int
        let pixelWidth: Int
        let pixelHeight: Int
        let scaleX: CGFloat
        let scaleY: CGFloat
        private let bars: [LoomCodeBar]

        init(text: String, boundsWidth: CGFloat) {
            let units = (text as NSString).units, made = loom_code_minimap(units, units.count, Double(boundsWidth)), handle = CodeHandle(made.bars)
            (lineCount, logicalHeight, pixelWidth, pixelHeight) = (made.lines, made.height, made.pixel_width, made.pixel_height)
            (scaleX, scaleY) = (CGFloat(made.scale_x), CGFloat(made.scale_y))
            bars = Array(LoomCodeBar(), room: made.bars.length) { bars in handle.use { loom_code_minimap_bars($0, &bars, made.bars.length) } }
        }

        func forEachRow(_ body: (CGRect, Role) -> Void) {
            for bar in bars { body(CGRect(bar.frame), Role(rawValue: bar.role) ?? .normal) }
        }
    }

    struct Layout {
        private let lines: Int
        private let width: Double
        private let height: Double
        let scaleY: CGFloat
        let contentHeight: CGFloat

        init(renderedLines: Int, bounds: CGSize) {
            (lines, width, height) = (max(0, renderedLines), Double(bounds.width), Double(bounds.height))
            let plan = loom_code_minimap_plan(lines, width, height)
            (scaleY, contentHeight) = (CGFloat(plan.scale_y), CGFloat(plan.height))
        }

        func diagnosticRect(line: Int) -> CGRect? {
            let mark = loom_code_minimap_mark(lines, width, height, line)
            return mark.height > 0 ? CGRect(mark) : nil
        }

        func sliderRect(documentHeight: CGFloat, visible: CGRect) -> CGRect {
            let seen = LoomCodeFrame(x: Double(visible.minX), y: Double(visible.minY), width: Double(visible.width), height: Double(visible.height))
            return CGRect(loom_code_minimap_slider(lines, width, height, Double(documentHeight), seen))
        }

        func scrollOffset(pointY: CGFloat, documentHeight: CGFloat, visibleHeight: CGFloat) -> CGFloat {
            CGFloat(loom_code_minimap_scroll(lines, width, height, Double(pointY), Double(documentHeight), Double(visibleHeight)))
        }
    }
}
