import Foundation

// Can decode from either a JSON number or a string expression
enum ExpressionValue: Codable {
    case literal(Double)
    case expression(String)

    init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        if let d = try? c.decode(Double.self) {
            self = .literal(d)
        } else {
            self = .expression(try c.decode(String.self))
        }
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        switch self {
        case .literal(let d): try c.encode(d)
        case .expression(let s): try c.encode(s)
        }
    }
}
