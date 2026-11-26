import AppKit

class ToolbarDelegate: JSDelegate, NSToolbarDelegate {
  override var viewName: String { "toolbar" }

  func toolbarAllowedItemIdentifiers(_ toolbar: NSToolbar) -> [NSToolbarItem.Identifier] {
    return try! self.handleDelegateInJS("toolbarAllowedItemIdentifiers:", [toolbar]) as [NSToolbarItem.Identifier]
  }

  func toolbarDefaultItemIdentifiers(_ toolbar: NSToolbar) -> [NSToolbarItem.Identifier] {
    return try! self.handleDelegateInJS("toolbarDefaultItemIdentifiers:", [toolbar]) as [NSToolbarItem.Identifier]
  }

  func toolbarSelectableItemIdentifiers(_ toolbar: NSToolbar) -> [NSToolbarItem.Identifier] {
    return try! self.handleDelegateInJS("toolbarSelectableItemIdentifiers:", [toolbar]) as [NSToolbarItem.Identifier]
  }

  func toolbarWillAddItem(_ notification: Notification) {
    try? self.handleDelegateInJS("toolbarWillAddItem:", [notification as Any]) as Any?
  }

  func toolbarDidRemoveItem(_ notification: Notification) {
    try? self.handleDelegateInJS("toolbarDidRemoveItem:", [notification as Any]) as Any?
  }

  func toolbar(_ toolbar: NSToolbar, itemForItemIdentifier itemIdentifier: NSToolbarItem.Identifier, willBeInsertedIntoToolbar flag: Bool) -> NSToolbarItem? {
    return try? self.handleDelegateInJS("toolbar:itemForItemIdentifier:willBeInsertedIntoToolbar:", [itemIdentifier as Any, flag, toolbar]) as NSToolbarItem?
  }
}
