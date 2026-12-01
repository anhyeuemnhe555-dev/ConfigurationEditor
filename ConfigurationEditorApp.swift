import SwiftUI

@main
struct ConfigurationEditorApp: App {
    var body: some Scene {
        DocumentGroup(newDocument: ConfigDocument()) { file in
            EditorView(document: file.$document)
        }
    }
}
