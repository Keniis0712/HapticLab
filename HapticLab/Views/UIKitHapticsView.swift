import SwiftUI
import CoreHaptics

struct UIKitHapticsView: View {
    var body: some View {
        NavigationView {
            List {
                Section("Impact") {
                    ForEach(impacts, id: \.label) { item in
                        Button(item.label) { item.generator.impactOccurred() }
                    }
                }
                Section("Notification") {
                    Button("Success")  { notify(.success) }
                    Button("Warning")  { notify(.warning) }
                    Button("Error")    { notify(.error) }
                }
                Section("Selection") {
                    Button("Selection Changed") {
                        UISelectionFeedbackGenerator().selectionChanged()
                    }
                }
            }
            .navigationTitle("基础震动")
        }
    }

    private var impacts: [(label: String, generator: UIImpactFeedbackGenerator)] {
        [
            ("Light",  UIImpactFeedbackGenerator(style: .light)),
            ("Medium", UIImpactFeedbackGenerator(style: .medium)),
            ("Heavy",  UIImpactFeedbackGenerator(style: .heavy)),
            ("Rigid",  UIImpactFeedbackGenerator(style: .rigid)),
            ("Soft",   UIImpactFeedbackGenerator(style: .soft)),
        ]
    }

    private func notify(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        UINotificationFeedbackGenerator().notificationOccurred(type)
    }
}
