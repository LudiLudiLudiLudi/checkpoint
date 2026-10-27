import CoreGraphics
import Foundation
// Finds the SideQuest95 panel by owner name, drags its title bar by (dx, dy). Prints before/after bounds.
func panelBounds() -> CGRect? {
    let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as! [[String: Any]]
    for w in list where (w[kCGWindowOwnerName as String] as? String) == "SideQuest 95" {
        if let b = w[kCGWindowBounds as String] as? [String: CGFloat] {
            return CGRect(x: b["X"]!, y: b["Y"]!, width: b["Width"]!, height: b["Height"]!)
        }
    }
    return nil
}
let dx = CGFloat(Double(CommandLine.arguments[1])!), dy = CGFloat(Double(CommandLine.arguments[2])!)
guard let b = panelBounds() else { print("NO PANEL"); exit(2) }
print("before \(b)")
let start = CGPoint(x: b.minX + 60, y: b.minY + 11) // title text area
let src = CGEventSource(stateID: .hidSystemState)
func post(_ t: CGEventType, _ p: CGPoint) {
    CGEvent(mouseEventSource: src, mouseType: t, mouseCursorPosition: p, mouseButton: .left)!.post(tap: .cghidEventTap)
    usleep(15000)
}
post(.mouseMoved, start)
post(.leftMouseDown, start)
for i in 1...20 { post(.leftMouseDragged, CGPoint(x: start.x + dx * CGFloat(i) / 20, y: start.y + dy * CGFloat(i) / 20)) }
post(.leftMouseUp, CGPoint(x: start.x + dx, y: start.y + dy))
usleep(900000)
print("after  \(panelBounds() ?? .zero)")
