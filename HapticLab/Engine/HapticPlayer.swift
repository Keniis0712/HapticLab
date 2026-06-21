import CoreHaptics
import Combine

@MainActor
final class HapticPlayer: ObservableObject {
    @Published var isPlaying = false
    @Published var errorMessage: String?
    @Published private(set) var currentVariables: [String: Double] = [:]

    private var engine: CHHapticEngine?
    private var player: CHHapticAdvancedPatternPlayer?
    private let builder = PatternBuilder()
    private var config: HapticConfig?
    private var rebuildTask: Task<Void, Never>?

    func load(config: HapticConfig) {
        stop()
        self.config = config
        currentVariables = config.parameters.mapValues { $0.default_ }
        prepareEngine()
    }

    func setVariable(_ key: String, value: Double) {
        currentVariables[key] = value
        guard isPlaying else { return }
        rebuildTask?.cancel()
        rebuildTask = Task {
            try? await Task.sleep(nanoseconds: 80_000_000)
            guard !Task.isCancelled else { return }
            restartPlayback()
        }
    }

    func togglePlay() {
        isPlaying ? stop() : play()
    }

    func play() {
        guard let config else { return }
        do {
            try engine?.start()
            let pattern = try builder.build(config: config, variables: currentVariables)
            player = try engine?.makeAdvancedPlayer(with: pattern)
            player?.loopEnabled = config.loop
            player?.completionHandler = { [weak self] _ in
                Task { @MainActor [weak self] in
                    if self?.config?.loop == false { self?.isPlaying = false }
                }
            }
            try player?.start(atTime: CHHapticTimeImmediate)
            isPlaying = true
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func stop() {
        try? player?.stop(atTime: CHHapticTimeImmediate)
        isPlaying = false
    }

    private func restartPlayback() {
        stop()
        play()
    }

    private func prepareEngine() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else {
            errorMessage = "此设备不支持 CoreHaptics"
            return
        }
        do {
            let e = try CHHapticEngine()
            e.resetHandler = { [weak self] in self?.prepareEngine() }
            e.stoppedHandler = { [weak self] _ in self?.isPlaying = false }
            engine = e
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
