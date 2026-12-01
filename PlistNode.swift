import Foundation

enum PlistType: String, CaseIterable, Identifiable {
    case dictionary = "Dictionary", array = "Array", string = "String"
    case number = "Number", boolean = "Boolean", date = "Date", data = "Data"
    var id: String { rawValue }
    var isContainer: Bool { self == .dictionary || self == .array }
}

struct PlistNode: Identifiable {
    var id = UUID()
    var key: String
    var type: PlistType
    var string = ""
    var bool = false
    var date = Date()
    var children: [PlistNode] = []

    // MARK: Foundation <-> node
    init(key: String, type: PlistType) { self.key = key; self.type = type }

    init(key: String, value: Any) {
        self.init(key: key, type: .string)
        switch value {
        case let v as Date: type = .date; date = v
        case let v as Data: type = .data; string = v.base64EncodedString()
        case let v as String: type = .string; string = v
        case let v as NSNumber:
            if CFGetTypeID(v) == CFBooleanGetTypeID() { type = .boolean; bool = v.boolValue }
            else { type = .number; string = v.stringValue }
        case let v as [String: Any]:
            type = .dictionary
            children = v.keys.sorted().map { PlistNode(key: $0, value: v[$0]!) }
        case let v as [Any]:
            type = .array
            children = v.enumerated().map { PlistNode(key: String($0.offset), value: $0.element) }
        default: type = .string; string = "\(value)"
        }
    }

    func toAny() -> Any {
        switch type {
        case .dictionary:
            var d = [String: Any]()
            for c in children { d[c.key] = c.toAny() }
            return d
        case .array: return children.map { $0.toAny() }
        case .string: return string
        case .number:
            if let i = Int(string) { return i }
            return Double(string) ?? 0
        case .boolean: return bool
        case .date: return date
        case .data: return Data(base64Encoded: string, options: .ignoreUnknownCharacters) ?? Data()
        }
    }

    // MARK: Editing helpers
    mutating func reindex() {
        guard type == .array else { return }
        for i in children.indices { children[i].key = String(i) }
    }

    var scalarString: String {
        switch type {
        case .string, .number, .data: return string
        case .boolean: return bool ? "true" : "false"
        case .date: return ISO8601DateFormatter().string(from: date)
        default: return ""
        }
    }

    mutating func convert(to t: PlistType) {
        guard t != type else { return }
        let old = scalarString, wasContainer = type.isContainer
        type = t
        switch t {
        case .dictionary, .array:
            if !wasContainer { children = [] }
            reindex()
        case .string: children = []; string = old
        case .number: children = []; string = Double(old) != nil ? old : "0"
        case .boolean: children = []; bool = ["true", "1", "yes"].contains(old.lowercased())
        case .date: children = []; date = Date()
        case .data: children = []; string = Data(old.utf8).base64EncodedString()
        }
    }

    // MARK: Builders for templates
    static func s(_ k: String, _ v: String) -> PlistNode { var n = PlistNode(key: k, type: .string); n.string = v; return n }
    static func b(_ k: String, _ v: Bool) -> PlistNode { var n = PlistNode(key: k, type: .boolean); n.bool = v; return n }
    static func i(_ k: String, _ v: Int) -> PlistNode { var n = PlistNode(key: k, type: .number); n.string = String(v); return n }
    static func d(_ k: String, _ c: [PlistNode]) -> PlistNode { var n = PlistNode(key: k, type: .dictionary); n.children = c; return n }
    static func a(_ k: String, _ c: [PlistNode]) -> PlistNode { var n = PlistNode(key: k, type: .array); n.children = c; n.reindex(); return n }
}
