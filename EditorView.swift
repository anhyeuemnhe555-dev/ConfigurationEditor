import SwiftUI
import UniformTypeIdentifiers

struct EditorView: View {
    @Binding var document: ConfigDocument
    @State private var showSource = false
    @State private var exporting = false
    @State private var exportDoc = ConfigDocument()
    @State private var exportType: UTType = .propertyList
    @State private var exportName = "Configuration"

    private var hasPayloads: Bool {
        document.root.children.contains { $0.key == "PayloadContent" && $0.type == .array }
    }

    var body: some View {
        NavigationStack {
            NodeListView(node: $document.root, title: "Configuration Editor")
                .toolbar {
                    ToolbarItemGroup(placement: .navigationBarLeading) {
                        Button { showSource = true } label: { Image(systemName: "chevron.left.forwardslash.chevron.right") }
                        templatesMenu
                    }
                    ToolbarItem(placement: .bottomBar) { exportMenu }
                }
        }
        .fileExporter(isPresented: $exporting, document: exportDoc,
                      contentType: exportType, defaultFilename: exportName) { _ in }
        .sheet(isPresented: $showSource) { SourceView(document: $document) }
    }

    private var templatesMenu: some View {
        Menu {
            Section("Tạo mới từ mẫu") {
                Button("Plist trống") { document.root = Templates.blank }
                Button("Configuration Profile (.mobileconfig)") { document.root = Templates.profile }
                Button("Voice Control Commands") { document.root = Templates.voiceCommands }
            }
            if hasPayloads {
                Section("Thêm payload") {
                    Button("Wi-Fi") { addPayload(Templates.wifiPayload()) }
                    Button("Web Clip") { addPayload(Templates.webClipPayload()) }
                }
            }
        } label: { Image(systemName: "doc.badge.plus") }
    }

    private var exportMenu: some View {
        Menu {
            Button("Xuất .mobileconfig") { export(.mobileConfig, binary: false, name: "Profile") }
            Button("Xuất .voicecontrolcommands") { export(.voiceControlCommands, binary: false, name: "Commands") }
            Button("Xuất .plist (XML)") { export(.propertyList, binary: false, name: "Configuration") }
            Button("Xuất .plist (Binary)") { export(.propertyList, binary: true, name: "Configuration") }
        } label: { Label("Xuất file", systemImage: "square.and.arrow.up") }
    }

    private func export(_ type: UTType, binary: Bool, name: String) {
        var copy = document
        copy.binary = binary
        exportDoc = copy
        exportType = type
        exportName = name
        exporting = true
    }

    private func addPayload(_ payload: PlistNode) {
        guard let idx = document.root.children.firstIndex(where: { $0.key == "PayloadContent" }) else { return }
        document.root.children[idx].children.append(payload)
        document.root.children[idx].reindex()
    }
}

// MARK: - Danh sách node (đệ quy)

struct NodeListView: View {
    @Binding var node: PlistNode
    var title: String
    @State private var renameID: UUID?
    @State private var newKey = ""

    private var isDict: Bool { node.type == .dictionary }

    var body: some View {
        List {
            ForEach($node.children) { $child in
                row($child)
            }
            .onDelete { node.children.remove(atOffsets: $0); node.reindex() }
            .onMove { node.children.move(fromOffsets: $0, toOffset: $1); node.reindex() }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                EditButton()
                Menu {
                    ForEach(PlistType.allCases) { t in Button(t.rawValue) { add(t) } }
                } label: { Image(systemName: "plus") }
            }
        }
        .alert("Đổi tên key", isPresented: Binding(get: { renameID != nil }, set: { if !$0 { renameID = nil } })) {
            TextField("Key", text: $newKey)
            Button("Lưu") {
                if let i = node.children.firstIndex(where: { $0.id == renameID }) { node.children[i].key = newKey }
                renameID = nil
            }
            Button("Hủy", role: .cancel) { renameID = nil }
        }
    }

    @ViewBuilder private func row(_ child: Binding<PlistNode>) -> some View {
        if child.wrappedValue.type.isContainer {
            NavigationLink {
                NodeListView(node: child, title: child.wrappedValue.key.isEmpty ? "(item)" : child.wrappedValue.key)
            } label: {
                VStack(alignment: .leading, spacing: 2) {
                    Text(isDict ? child.wrappedValue.key : "[\(child.wrappedValue.key)]").font(.body.monospaced())
                    Text("\(child.wrappedValue.type.rawValue) · \(child.wrappedValue.children.count) mục")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            .contextMenu { menu(child) }
        } else {
            ScalarRow(node: child, keyEditable: isDict).contextMenu { menu(child) }
        }
    }

    @ViewBuilder private func menu(_ child: Binding<PlistNode>) -> some View {
        if isDict {
            Button { newKey = child.wrappedValue.key; renameID = child.wrappedValue.id } label: {
                Label("Đổi tên key", systemImage: "pencil")
            }
        }
        Menu("Đổi kiểu") {
            ForEach(PlistType.allCases) { t in Button(t.rawValue) { child.wrappedValue.convert(to: t) } }
        }
    }

    private func add(_ t: PlistType) {
        var key = String(node.children.count)
        if isDict {
            var n = 1; key = "NewKey"
            while node.children.contains(where: { $0.key == key }) { n += 1; key = "NewKey\(n)" }
        }
        var item = PlistNode(key: key, type: t)
        if t == .number { item.string = "0" }
        node.children.append(item)
    }
}

// MARK: - Dòng giá trị đơn

struct ScalarRow: View {
    @Binding var node: PlistNode
    var keyEditable: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                if keyEditable {
                    TextField("key", text: $node.key)
                        .font(.body.monospaced())
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                } else {
                    Text("[\(node.key)]").font(.body.monospaced()).foregroundStyle(.secondary)
                }
                Spacer()
                Text(node.type.rawValue).font(.caption2).foregroundStyle(.secondary)
            }
            editor
        }
    }

    @ViewBuilder private var editor: some View {
        switch node.type {
        case .string:
            TextField("Giá trị", text: $node.string).textInputAutocapitalization(.never).autocorrectionDisabled()
        case .number:
            TextField("0", text: $node.string).keyboardType(.numbersAndPunctuation)
        case .data:
            TextField("Base64", text: $node.string).font(.footnote.monospaced())
                .textInputAutocapitalization(.never).autocorrectionDisabled()
        case .boolean:
            Toggle(node.bool ? "true" : "false", isOn: $node.bool)
        case .date:
            DatePicker("", selection: $node.date).labelsHidden()
        default: EmptyView()
        }
    }
}

// MARK: - Xem / sửa mã nguồn XML

struct SourceView: View {
    @Binding var document: ConfigDocument
    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    @State private var error: String?

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                TextEditor(text: $text)
                    .font(.system(.footnote, design: .monospaced))
                    .textInputAutocapitalization(.never).autocorrectionDisabled()
                if let error { Text(error).font(.caption).foregroundColor(.red).padding(8) }
            }
            .navigationTitle("Mã nguồn XML")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Đóng") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Áp dụng") {
                        do {
                            let (node, _) = try ConfigDocument.parse(Data(text.utf8))
                            document.root = node
                            dismiss()
                        } catch { self.error = error.localizedDescription }
                    }
                }
            }
        }
        .onAppear { text = document.xmlString() }
    }
}
