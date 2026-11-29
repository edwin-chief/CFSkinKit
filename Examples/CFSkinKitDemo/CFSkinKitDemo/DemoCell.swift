import CFSkinKit
import UIKit

/// Static content is bound once in `init`; data is assigned in `configure(row:)`.
final class DemoCell: UITableViewCell {

    static let reuseIdentifier = "DemoCell"

    private let titleLabel = UILabel()
    private let valueLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        let stack = UIStackView(arrangedSubviews: [titleLabel, valueLabel])
        stack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor),
            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            stack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])

        contentView.skin.backgroundColor(.surface)
        titleLabel.skin.text(.list_row).textColor(.textPrimary).font(.body16)
        valueLabel.skin.textColor(.textSecondary).font(.mono14.fixed)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(row: Int) {
        valueLabel.text = "#\(row + 1)"
    }
}
