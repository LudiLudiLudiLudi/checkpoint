import CoreGraphics

/// Pure panel-placement math, kept free of AppKit so it can be unit-tested.
/// All rects are in AppKit screen coordinates (origin bottom-left).
public enum PanelGeometry {
    public static let margin: CGFloat = 8
    public static let snapDistance: CGFloat = 18

    /// Keeps the panel fully inside `visible` (which already excludes Dock and menu bar).
    public static func clamp(_ frame: CGRect, to visible: CGRect) -> CGRect {
        var f = frame
        f.size.width = min(f.width, visible.width)
        f.size.height = min(f.height, visible.height)
        f.origin.x = min(max(f.minX, visible.minX), visible.maxX - f.width)
        f.origin.y = min(max(f.minY, visible.minY), visible.maxY - f.height)
        return f
    }

    /// Gentle edge snap: if an edge is within `snapDistance` of the visible frame edge,
    /// pull it to `margin` from that edge. Otherwise leave it where the user dropped it.
    public static func snap(_ frame: CGRect, to visible: CGRect) -> CGRect {
        var f = clamp(frame, to: visible)
        if f.minX - visible.minX < snapDistance { f.origin.x = visible.minX + margin }
        else if visible.maxX - f.maxX < snapDistance { f.origin.x = visible.maxX - margin - f.width }
        if f.minY - visible.minY < snapDistance { f.origin.y = visible.minY + margin }
        else if visible.maxY - f.maxY < snapDistance { f.origin.y = visible.maxY - margin - f.height }
        return clamp(f, to: visible)
    }

    /// Index of the screen showing most of `frame`, or nil if it's on none (lost panel).
    public static func bestScreen(for frame: CGRect, visibleFrames: [CGRect]) -> Int? {
        var best: (Int, CGFloat)?
        for (i, v) in visibleFrames.enumerated() {
            let r = frame.intersection(v)
            guard !r.isNull, r.width > 0, r.height > 0 else { continue }
            let area = r.width * r.height
            if best == nil || area > best!.1 { best = (i, area) }
        }
        return best?.0
    }

    /// True when too little of the panel is visible to grab it (less than 40x24 pt).
    public static func isLost(_ frame: CGRect, visibleFrames: [CGRect]) -> Bool {
        !visibleFrames.contains { v in
            let r = frame.intersection(v)
            return !r.isNull && r.width >= 40 && r.height >= 24
        }
    }

    public static func position(of frame: CGRect, in visible: CGRect) -> SavedPosition {
        SavedPosition(dx: Double(frame.minX - visible.minX), dyTop: Double(visible.maxY - frame.maxY))
    }

    /// Rebuilds a frame from a saved position on a (possibly resized) screen, clamped.
    public static func frame(size: CGSize, at p: SavedPosition, in visible: CGRect) -> CGRect {
        let r = CGRect(x: visible.minX + CGFloat(p.dx), y: visible.maxY - CGFloat(p.dyTop) - size.height,
                       width: size.width, height: size.height)
        return clamp(r, to: visible)
    }

    /// Default spot: top-right corner of the visible area.
    public static func defaultFrame(size: CGSize, in visible: CGRect) -> CGRect {
        clamp(CGRect(x: visible.maxX - margin - size.width, y: visible.maxY - margin - size.height,
                     width: size.width, height: size.height), to: visible)
    }

    /// Resize but keep the top-left corner fixed (AppKit grows windows from the bottom-left).
    public static func resize(_ frame: CGRect, to size: CGSize) -> CGRect {
        CGRect(x: frame.minX, y: frame.maxY - size.height, width: size.width, height: size.height)
    }
}
