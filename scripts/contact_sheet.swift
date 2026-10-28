import AppKit
let dir = CommandLine.arguments[1], outPath = CommandLine.arguments[2]
let themes = ["minesweeper", "rts", "lan", "y2k"], shots = ["cards", "compact-hebrew", "edit"]
let imgs = themes.map { t in shots.map { NSImage(contentsOfFile: "\(dir)/\(t)/\($0).png")! } }
func px(_ i: NSImage) -> CGSize { let r = i.representations[0]; return CGSize(width: r.pixelsWide, height: r.pixelsHigh) }
let gap: CGFloat = 24
let colW = (0..<3).map { c in imgs.map { px($0[c]).width }.max()! }
let rowH = imgs.map { $0.map { px($0).height }.max()! }
let W = colW.reduce(0, +) + gap * 4, H = rowH.reduce(0, +) + gap * 5
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(W), pixelsHigh: Int(H), bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
NSColor(white: 0.93, alpha: 1).setFill(); NSRect(x: 0, y: 0, width: W, height: H).fill()
var y = H - gap
for (r, row) in imgs.enumerated() {
    y -= rowH[r]; var x = gap
    for (c, img) in row.enumerated() {
        let s = px(img); img.draw(in: NSRect(x: x, y: y + rowH[r] - s.height, width: s.width, height: s.height))
        x += colW[c] + gap
    }
    y -= gap
}
NSGraphicsContext.restoreGraphicsState()
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: outPath))
