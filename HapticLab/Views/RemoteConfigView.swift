import SwiftUI

// MARK: - ViewModel

@MainActor
final class RemoteConfigViewModel: ObservableObject {
    @Published var baseURL = ""
    @Published var index: [HapticIndexEntry] = []
    @Published var isFetchingIndex = false
    @Published var indexError: String?

    @Published var selectedConfig: HapticConfig?
    @Published var isFetchingConfig = false
    @Published var configError: String?

    @Published var savedConfigs: [HapticConfig] = []
    @Published var showSavePrompt = false
    @Published var pendingConfig: HapticConfig?

    let player = HapticPlayer()
    private let fetcher = ConfigFetcher()

    init() {
        savedConfigs = ConfigStore.shared.load()
    }

    func fetchIndex() {
        guard !baseURL.isEmpty else { indexError = "请输入服务器地址"; return }
        isFetchingIndex = true
        indexError = nil
        Task {
            do {
                let idx = try await fetcher.fetchIndex(baseURL: baseURL)
                index = idx.configs
            } catch {
                indexError = error.localizedDescription
            }
            isFetchingIndex = false
        }
    }

    func fetchConfig(entry: HapticIndexEntry) {
        isFetchingConfig = true
        configError = nil
        Task {
            do {
                let config = try await fetcher.fetchConfig(baseURL: baseURL, path: entry.path)
                pendingConfig = config
                showSavePrompt = true
            } catch {
                configError = error.localizedDescription
            }
            isFetchingConfig = false
        }
    }

    func confirmLoad(save: Bool) {
        guard let config = pendingConfig else { return }
        if save {
            try? ConfigStore.shared.save(config)
            savedConfigs = ConfigStore.shared.load()
        }
        selectConfig(config)
        showSavePrompt = false
        pendingConfig = nil
    }

    func selectConfig(_ config: HapticConfig) {
        player.stop()
        selectedConfig = config
        player.load(config: config)
    }

    func deleteSaved(_ config: HapticConfig) {
        ConfigStore.shared.delete(config)
        savedConfigs = ConfigStore.shared.load()
        if selectedConfig?.name == config.name { selectedConfig = nil }
    }
}

// MARK: - Root view

struct RemoteConfigView: View {
    @StateObject private var vm = RemoteConfigViewModel()

    var body: some View {
        NavigationView {
            List {
                serverSection
                if !vm.index.isEmpty { indexSection }
                if !vm.savedConfigs.isEmpty { savedSection }
                if let config = vm.selectedConfig { playerSection(config: config) }
            }
            .navigationTitle("远程配置")
            .confirmationDialog(
                "是否保存到本地？",
                isPresented: $vm.showSavePrompt,
                titleVisibility: .visible
            ) {
                Button("保存并加载") { vm.confirmLoad(save: true) }
                Button("仅加载，不保存") { vm.confirmLoad(save: false) }
                Button("取消", role: .cancel) { vm.pendingConfig = nil }
            } message: {
                if let name = vm.pendingConfig?.name { Text(name) }
            }
        }
    }

    // MARK: Sections

    private var serverSection: some View {
        Section("服务器") {
            TextField("http://192.168.1.x:8000", text: $vm.baseURL)
                .keyboardType(.URL)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
            Button(action: vm.fetchIndex) {
                if vm.isFetchingIndex { ProgressView() } else { Text("获取列表") }
            }
            if let err = vm.indexError {
                Text(err).foregroundStyle(.red).font(.caption)
            }
        }
    }

    private var indexSection: some View {
        Section("服务器配置列表") {
            ForEach(vm.index) { entry in
                Button {
                    vm.fetchConfig(entry: entry)
                } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(entry.name).foregroundStyle(.primary)
                        Text(entry.description).font(.caption).foregroundStyle(.secondary)
                    }
                }
                .disabled(vm.isFetchingConfig)
            }
            if vm.isFetchingConfig { ProgressView() }
            if let err = vm.configError {
                Text(err).foregroundStyle(.red).font(.caption)
            }
        }
    }

    private var savedSection: some View {
        Section("本地已保存") {
            ForEach(vm.savedConfigs) { config in
                Button(config.name) { vm.selectConfig(config) }
                    .foregroundStyle(vm.selectedConfig?.name == config.name ? .blue : .primary)
                    .swipeActions {
                        Button("删除", role: .destructive) { vm.deleteSaved(config) }
                    }
            }
        }
    }

    private func playerSection(config: HapticConfig) -> some View {
        Section("播放 — \(config.name)") {
            ForEach(config.parameters.sorted(by: { $0.key < $1.key }), id: \.key) { key, def in
                ParameterSliderRow(
                    label: def.label,
                    key: key,
                    range: def.min...def.max,
                    value: Binding(
                        get: { vm.player.currentVariables[key] ?? def.default_ },
                        set: { vm.player.setVariable(key, value: $0) }
                    )
                )
            }

            Button(vm.player.isPlaying ? "停止" : "播放") {
                vm.player.togglePlay()
            }
            .frame(maxWidth: .infinity)
            .foregroundStyle(vm.player.isPlaying ? .red : .blue)

            if let err = vm.player.errorMessage {
                Text(err).foregroundStyle(.red).font(.caption)
            }
        }
    }
}

// MARK: - Slider row

struct ParameterSliderRow: View {
    let label: String
    let key: String
    let range: ClosedRange<Double>
    @Binding var value: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(label)
                Spacer()
                Text(String(format: "%.2f", value))
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            Slider(value: $value, in: range)
        }
        .padding(.vertical, 2)
    }
}
