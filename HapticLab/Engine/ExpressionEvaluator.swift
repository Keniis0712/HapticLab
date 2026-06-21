import JavaScriptCore

final class ExpressionEvaluator {
    private let ctx = JSContext()!

    init() {
        // Expose clamp as it's not in JS by default
        let clamp: @convention(block) (Double, Double, Double) -> Double = { v, lo, hi in
            Swift.min(hi, Swift.max(lo, v))
        }
        ctx.setObject(clamp, forKeyedSubscript: "clamp" as NSString)
    }

    func evaluate(_ expr: ExpressionValue, variables: [String: Double]) -> Double {
        switch expr {
        case .literal(let d):
            return d
        case .expression(let src):
            for (k, v) in variables {
                ctx.setObject(v, forKeyedSubscript: k as NSString)
            }
            let result = ctx.evaluateScript(src)
            return result?.toDouble() ?? 0
        }
    }
}
