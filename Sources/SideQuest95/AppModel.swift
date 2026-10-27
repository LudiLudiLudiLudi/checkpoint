import Foundation
import SideQuestCore

/// Observable wrapper around the Board: every change is saved (debounced, atomic).
@MainActor
final class AppModel: ObservableObject {
    @Published var board: Board {
        didSet {
            if board.settings.theme != oldValue.settings.theme { Theme.palette = .of(board.settings.theme) }
            if board != oldValue { scheduleSave() }
        }
    }
    @Published var editing = false
    /// Short-lived message in the status strip (finish quips).
    @Published var status: String?
    /// Sticky notice, e.g. after recovering from a corrupt save file.
    @Published var notice: String?

    let store: Store
    /// Set when the existing file couldn't be read: we never overwrite it.
    private(set) var saveBlocked = false
    private var saveWork: DispatchWorkItem?
    private var statusWork: DispatchWorkItem?

    init(store: Store) {
        self.store = store
        let (board, result) = store.load()
        self.board = board
        Theme.palette = .of(board.settings.theme)
        if case .recovered(let backup) = result {
            notice = "Save file was scrambled. Backup kept as \(backup.lastPathComponent). Fresh start."
        } else if case .unreadable(let why) = result {
            saveBlocked = true
            notice = "Can't read the save file (\(why)). Not saving, so nothing is overwritten."
        }
    }

    func finish(_ id: UUID) {
        board.finish(id)
        flash(Quips.finish.randomElement()!)
    }

    func flash(_ text: String) {
        status = text
        statusWork?.cancel()
        let w = DispatchWorkItem { [weak self] in self?.status = nil }
        statusWork = w
        DispatchQueue.main.asyncAfter(deadline: .now() + 4, execute: w)
    }

    private func scheduleSave() {
        saveWork?.cancel()
        let w = DispatchWorkItem { [weak self] in self?.saveNow() }
        saveWork = w
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4, execute: w)
    }

    func saveNow() {
        saveWork?.cancel()
        guard !saveBlocked else { return }
        do { try store.save(board) } catch { notice = "Couldn't save: \(error.localizedDescription)" }
    }
}
