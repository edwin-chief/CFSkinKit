import CFSkinKit
import UIKit

/// Common UIKit components bound to CFSkinKit.
enum ControlsSection {

    @MainActor
    static func makeViews() -> [UIView] {
        // A configuration-based button: use `skin.configuration`, because these buttons ignore
        // `setTitleColor(_:for:)` and override `titleLabel.font`.
        let filled = UIButton(configuration: .filled())
        filled.skin.configuration
            .title(.button_filled)
            .subtitle(.button_filled_subtitle)
            .baseForegroundColor(.onAccent)
            .baseBackgroundColor(.accent)
            .titleFont(.body16M)
            .subtitleFont(.caption13)

        let toggle = UISwitch()
        toggle.isOn = true
        toggle.skin.onTintColor(.accent)

        let slider = UISlider()
        slider.value = 0.6
        slider.skin.minimumTrackTintColor(.accent).maximumTrackTintColor(.border)

        let progress = UIProgressView(progressViewStyle: .default)
        progress.progress = 0.4
        progress.skin.progressTintColor(.accent).trackTintColor(.border)

        let spinner = UIActivityIndicatorView(style: .medium)
        spinner.startAnimating()
        spinner.skin.color(.accent)

        let pages = UIPageControl()
        pages.numberOfPages = 4
        pages.skin.currentPageIndicatorTintColor(.accent).pageIndicatorTintColor(.border)

        let row = UIStackView(arrangedSubviews: [toggle, spinner, pages])
        row.alignment = .center
        row.distribution = .equalSpacing

        let searchBar = UISearchBar()
        searchBar.searchBarStyle = .minimal
        searchBar.skin
            .placeholder(.search_placeholder, color: .textSecondary, font: .body16)
            .textColor(.textPrimary)
            .font(.body16)

        return [filled, row, slider, progress, searchBar, GradientView()]
    }
}

/// A view drawing a gradient and a shape with standalone layers.
private final class GradientView: UIView {

    private let gradient = CAGradientLayer()
    private let ring = CAShapeLayer()

    init() {
        super.init(frame: .zero)
        heightAnchor.constraint(equalToConstant: 44).isActive = true
        layer.cornerRadius = 8
        layer.masksToBounds = true
        gradient.startPoint = CGPoint(x: 0, y: 0.5)
        gradient.endPoint = CGPoint(x: 1, y: 0.5)
        ring.lineWidth = 3
        layer.addSublayer(gradient)
        layer.addSublayer(ring)

        // CGColor-based layer properties are refreshed by CFSkinKit when the theme changes.
        gradient.skin.colors([.accent, .surface])
        ring.skin.strokeColor(.onAccent).fillColor(.accent)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradient.frame = bounds
        ring.path = UIBezierPath(ovalIn: CGRect(x: 12, y: 10, width: 24, height: 24)).cgPath
    }
}
