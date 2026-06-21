import CoreHaptics

final class PatternBuilder {
    private let evaluator = ExpressionEvaluator()

    func build(config: HapticConfig, variables: [String: Double]) throws -> CHHapticPattern {
        var events: [CHHapticEvent] = []

        for event in config.pattern {
            let time = evaluator.evaluate(event.time, variables: variables)
            let intensity = evaluator.evaluate(event.intensity, variables: variables)
            let sharpness = evaluator.evaluate(event.sharpness, variables: variables)

            let params: [CHHapticEventParameter] = [
                .init(parameterID: .hapticIntensity, value: Float(intensity.clamped(0, 1))),
                .init(parameterID: .hapticSharpness, value: Float(sharpness.clamped(0, 1)))
            ]

            switch event.type {
            case .transient:
                events.append(CHHapticEvent(eventType: .hapticTransient,
                                            parameters: params,
                                            relativeTime: time))
            case .continuous:
                let duration = event.duration.map { evaluator.evaluate($0, variables: variables) } ?? 0.5
                events.append(CHHapticEvent(eventType: .hapticContinuous,
                                            parameters: params,
                                            relativeTime: time,
                                            duration: duration))
            }
        }

        return try CHHapticPattern(events: events, parameters: [])
    }
}

private extension Double {
    func clamped(_ lo: Double, _ hi: Double) -> Double {
        Swift.min(hi, Swift.max(lo, self))
    }
}
