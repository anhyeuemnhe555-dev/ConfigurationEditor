import SwiftUI
import UniformTypeIdentifiers

extension UTType {
    static let mobileConfig = UTType("com.apple.mobileconfig")
        ?? UTType(importedAs: "com.configurationeditor.mobileconfig", conformingTo: .propertyList)
    static let voiceControlCommands = UTType(importedAs: "com.configurationeditor.voicecontrolcommands",
                                             conformingTo: .propertyList)
}

struct ConfigDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.propertyList, .xml, .mobileConfig, .voiceControlCommands, .data] }
    static var writableContentTypes: [UTType] { [.propertyList, .mobileConfig, .voiceControlCommands] }

    var root: PlistNode
    var binary = false

    init() { root = Templates.blank }

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else { throw CocoaError(.fileReadCorruptFile) }
        let (node, isBinary) = try ConfigDocument.parse(data)
        root = node
        binary = isBinary
    }

    /// Đọc plist; với .mobileconfig đã ký (CMS) thì cắt phần XML ra (chữ ký sẽ mất khi lưu).
    static func parse(_ data: Data) throws -> (PlistNode, Bool) {
        var fmt = PropertyListSerialization.PropertyListFormat.xml
        do {
            let obj = try PropertyListSerialization.propertyList(from: data, options: [], format: &fmt)
            return (PlistNode(key: "Root", value: obj), fmt == .binary)
        } catch {
            if let s = data.range(of: Data("<?xml".utf8)),
               let e = data.range(of: Data("</plist>".utf8), options: .backwards) {
                let slice = data.subdata(in: s.lowerBound..<e.upperBound)
                let obj = try PropertyListSerialization.propertyList(from: slice, options: [], format: &fmt)
                return (PlistNode(key: "Root", value: obj), false)
            }
            throw error
        }
    }

    func serialized(binary: Bool? = nil) throws -> Data {
        try PropertyListSerialization.data(fromPropertyList: root.toAny(),
                                           format: (binary ?? self.binary) ? .binary : .xml, options: 0)
    }

    func xmlString() -> String {
        (try? String(decoding: serialized(binary: false), as: UTF8.self)) ?? ""
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        // .mobileconfig / .voicecontrolcommands luôn là XML để dễ kiểm tra
        let useBinary = binary && configuration.contentType == .propertyList
        return FileWrapper(regularFileWithContents: try serialized(binary: useBinary))
    }
}
