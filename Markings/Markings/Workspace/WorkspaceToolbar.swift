//
//  WorkspaceToolbar.swift
//  Markings
//

import Foundation
import SwiftUI

/// The document window's toolbar.
///
/// A plain toolbar, deliberately. The customizable form (`.toolbar(id:)`) is
/// the one place this app has crashed inside SwiftUI's own code —
/// `AppKitToolbarStrategy.applyItemCustomizations` trapping on launch — and an
/// app that crashes is worse than one whose toolbar cannot be rearranged.
/// Everything here is also in the menu bar, with a keyboard shortcut.
///
/// Rules that still apply, each learned the hard way:
///
/// 1. It is attached to the **detail** view, not to the `NavigationSplitView`;
///    items declared on the split view land in its sidebar-width section and
///    all overflow.
/// 2. Every item is a `Button` or a `Menu` carrying a `Label`, so a window too
///    narrow to show them still lists them in the overflow menu. No `Picker`.
/// 3. One control per item, so nothing is a single wide slot that expands.
struct WorkspaceToolbar: ToolbarContent {

    var controller: EditorController
    @Binding var mode: WorkspaceMode
    @Binding var showInspector: Bool
    /// Formatting is meaningless in Read, so those items dim rather than
    /// disappear — what is unavailable stays visible.
    var isEditing: Bool

    var body: some ToolbarContent {
        ToolbarItem(placement: .automatic) { paragraphStyle }
        ToolbarItem(placement: .automatic) { command("Bold", "bold") { controller.toggleBold() } }
        ToolbarItem(placement: .automatic) { command("Italic", "italic") { controller.toggleItalic() } }
        ToolbarItem(placement: .automatic) { command("Link", "link") { controller.insertLink() } }
        ToolbarItem(placement: .automatic) { insert }
        ToolbarItem(placement: .automatic) { command("Bulleted List", "list.bullet") { controller.toggleBulletList() } }
        ToolbarItem(placement: .automatic) { command("Task List", "checklist") { controller.toggleTaskList() } }
        ToolbarItem(placement: .automatic) { viewMode }
        ToolbarItem(placement: .automatic) { inspector }
    }

    // MARK: - Items

    private var paragraphStyle: some View {
        Menu {
            styleItem(.body, "Body")
            Divider()
            ForEach(1...6, id: \.self) { level in
                styleItem(.heading(level), "Heading \(level)")
            }
            Divider()
            styleItem(.bulletList, "Bulleted List")
            styleItem(.numberedList, "Numbered List")
            styleItem(.taskList, "Task List")
            styleItem(.quote, "Block Quote")
        } label: {
            Label("Paragraph Style", systemImage: "textformat")
        }
        .disabled(!isEditing)
        .help("Paragraph style of the current line")
    }

    private var insert: some View {
        Menu {
            Button { controller.insertImage() } label: { Label("Image", systemImage: "photo") }
            Divider()
            Button { controller.insertTable() } label: { Label("Table", systemImage: "tablecells") }
            Button { controller.insertCodeBlock() } label: { Label("Code Block", systemImage: "curlybraces") }
            Button { controller.insertThematicBreak() } label: { Label("Divider", systemImage: "minus") }
        } label: {
            Label("Insert", systemImage: "plus")
        }
        .disabled(!isEditing)
        .help("Insert an image, table, code block or divider")
    }

    private var viewMode: some View {
        Menu {
            ForEach(WorkspaceMode.allCases) { item in
                Toggle(isOn: Binding(get: { mode == item }, set: { _ in mode = item })) {
                    Label(item.title, systemImage: item.symbolName)
                }
            }
        } label: {
            // The icon reports which view you are in, not just that a choice exists.
            Label("View", systemImage: mode.symbolName)
        }
        .help("Write, read, or both side by side")
    }

    private var inspector: some View {
        Button {
            showInspector.toggle()
        } label: {
            Label("Document Info", systemImage: "sidebar.right")
        }
        .help("Show or hide document information")
    }

    // MARK: - Helpers

    /// A checkable menu item that reports the caret's current style as well as
    /// setting it.
    private func styleItem(_ style: BlockStyle, _ title: String) -> some View {
        Toggle(title, isOn: Binding(
            get: { controller.blockStyle == style },
            set: { _ in controller.apply(style) }
        ))
    }

    private func command(_ title: String, _ symbol: String, action: @escaping () -> Void) -> some View {
        Button {
            action()
        } label: {
            Label(title, systemImage: symbol)
        }
        .help(title)
        .disabled(!isEditing)
    }
}
