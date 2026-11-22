import AppKit
// Usage: swift scripts/contact_sheet_030.swift <themes dir> <shot name> <out.png> <theme,theme,...> [columns]
// Lays out one snapshot per theme in a labeled grid (for evidence; no window, no desktop access).
let args = CommandLine.arguments
let dir = args[1], shot = args[2], outPath = args[3]
let themes = args[4].split(separator: ",").map(String.init)
let cols = args.count > 5 ? Int(args[5])! : 4
let imgs = themes.map { NSImage(contentsOfFile: "\(dir)/\($0)/\(shot).png")! }
func px(_ i: NSImage) -> CGSize { let r = i.representations[0]; return CGSize(width: r.pixelsWide, height: r.pixelsHigh) }
let gap: CGFloat = 28, label: CGFloat = 26
let cellW = imgs.map { px($0).width }.max()!, cellH = imgs.map { px($0).height }.max()!
let rows = (imgs.count + cols - 1) / cols
let W = CGFloat(cols) * (cellW + gap) + gap, H = CGFloat(rows) * (cellH + gap + label) + gap
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(W), pixelsHigh: Int(H), bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
                           isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
NSColor(white: 0.93, alpha: 1).setFill(); NSRect(x: 0, y: 0, width: W, height: H).fill()
for (i, img) in imgs.enumerated() {
    let r = i / cols, c = i % cols
    let x = gap + CGFloat(c) * (cellW + gap)
    let top = H - gap - CGFloat(r) * (cellH + gap + label)
    (themes[i] as NSString).draw(at: NSPoint(x: x, y: top - 20),
                                 withAttributes: [.font: NSFont.boldSystemFont(ofSize: 18), .foregroundColor: NSColor.black])
    let s = px(img)
    img.draw(in: NSRect(x: x, y: top - label - s.height, width: s.width, height: s.height))
}
NSGraphicsContext.restoreGraphicsState()
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: outPath))
