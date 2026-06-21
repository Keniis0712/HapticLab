import Foundation

// MARK: - Top level config loaded from server

struct HapticConfig: Codable, Identifiable {
    var id: String { name }
    let name: String
    let parameters: [String: ParameterDef]
    let loop: Bool
    let pattern: [PatternEvent]
}

struct ParameterDef: Codable {
    let default_: Double
    let min: Double
    let max: Double
    let label: String

    enum CodingKeys: String, CodingKey {
        case default_ = "default"
        case min, max, label
    }
}

struct PatternEvent: Codable {
    let time: ExpressionValue
    let type: EventType
    let duration: ExpressionValue?
    let intensity: ExpressionValue
    let sharpness: ExpressionValue

    enum EventType: String, Codable {
        case transient, continuous
    }
}
