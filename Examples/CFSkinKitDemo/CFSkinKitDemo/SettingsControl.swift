import CFSkinKit
import UIKit

/// A segmented control for one setting. Segment titles are refreshed when the language changes.
final class SettingsControl<Value: Equatable>: UISegmentedControl {

    private let values: [Value]
    private let onSelect: (Value) -> Void

    /// - Parameters:
    ///   - values: The selectable values, one segment each.
    ///   - selected: The initially selected value.
    ///   - title: Returns the segment title of a value in the current language.
    ///   - onSelect: Called when the user picks a value.
    init(
        values: [Value],
        selected: Value,
        title: @escaping @MainActor (Value) -> String,
        onSelect: @escaping (Value) -> Void
    ) {
        self.values = values
        self.onSelect = onSelect
        super.init(frame: .zero)
        for index in values.indices {
            insertSegment(withTitle: nil, at: index, animated: false)
        }
        selectedSegmentIndex = values.firstIndex(of: selected) ?? 0
        addTarget(self, action: #selector(changed), for: .valueChanged)

        // Segment titles are not covered by a built-in method, so use onChange.
        skin.onChange(.language) { control in
            for (index, value) in values.enumerated() {
                control.setTitle(title(value), forSegmentAt: index)
            }
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    @objc private func changed() {
        onSelect(values[selectedSegmentIndex])
    }
}
