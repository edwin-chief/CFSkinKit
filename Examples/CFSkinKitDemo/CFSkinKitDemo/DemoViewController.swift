import CFSkinKit
import Combine
import SwiftUI
import UIKit

final class DemoViewController: UIViewController {

    private let scrollView = UIScrollView()
    private let stack = UIStackView()
    private let tableView = UITableView(frame: .zero, style: .plain)
    private var cancellables = Set<AnyCancellable>()

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.skin.title(.demo_title)
        view.skin.backgroundColor(.background)
        setupLayout()
        setupRefreshControl()
        stack.addArrangedSubview(makeSection(.settings_section, makeSettings()))
        stack.addArrangedSubview(makeSection(.samples_section, makeSamples()))
        stack.addArrangedSubview(makeSection(.controls_section, ControlsSection.makeViews()))
        stack.addArrangedSubview(makeSection(.list_section, [makeList()]))
        stack.addArrangedSubview(makeSection(.swiftui_section, [makeSwiftUI()]))

        // Observe changes when something besides the views has to react.
        Skin.changes
            .sink { change in print("CFSkinKit change:", change.kinds.rawValue, "revision:", change.revision) }
            .store(in: &cancellables)
    }

    // MARK: - Settings

    private func makeSettings() -> [UIView] {
        // Language names are shown in their own language, so they are not localized.
        let language = SettingsControl(
            values: Skin.availableLanguages,
            selected: Skin.language,
            title: { $0.displayName },
            onSelect: { Skin.language = $0 }
        )

        let theme = SettingsControl(
            values: SkinTheme.allCases,
            selected: Skin.theme,
            title: { theme in
                switch theme {
                case .system: return SkinText.theme_system.resolved
                case .light: return SkinText.theme_light.resolved
                case .dark: return SkinText.theme_dark.resolved
                }
            },
            onSelect: { Skin.theme = $0 }
        )

        let fontSize = SettingsControl(
            values: SkinFontSize.allCases,
            selected: Skin.fontSize,
            title: { size in
                switch size {
                case .small: return SkinText.font_small.resolved
                case .regular: return SkinText.font_regular.resolved
                case .large: return SkinText.font_large.resolved
                }
            },
            onSelect: { Skin.fontSize = $0 }
        )

        return [
            makeRow(.setting_language, language),
            makeRow(.setting_theme, theme),
            makeRow(.setting_font_size, fontSize)
        ]
    }

    // MARK: - Samples

    private func makeSamples() -> [UIView] {
        let title = UILabel()
        title.numberOfLines = 0
        title.skin.text(.welcome_title).textColor(.textPrimary).font(.title24B)

        let subtitle = UILabel()
        subtitle.numberOfLines = 0
        subtitle.skin.text(.welcome_subtitle).textColor(.textSecondary).font(.body16)

        let unread = UILabel()
        unread.skin.text(.unread_count(3)).textColor(.accent).font(.body16M)

        let field = UITextField()
        field.borderStyle = .roundedRect
        field.skin.placeholder(.search_placeholder).textColor(.textPrimary).font(.body16)

        let button = UIButton(type: .system)
        button.skin.title(.button_continue).titleColor(.accent).font(.body16M)

        let badge = UIImageView()
        badge.contentMode = .scaleAspectFit
        badge.heightAnchor.constraint(equalToConstant: 32).isActive = true
        badge.skin.image(.badge)

        // CGColor does not follow the appearance by itself; the layer binding refreshes it.
        let outlined = UILabel()
        outlined.numberOfLines = 0
        outlined.layer.borderWidth = 1
        outlined.layer.cornerRadius = 8
        outlined.skin.text(.fixed_font_note).textColor(.textSecondary).font(.caption13.fixed)
        outlined.skin.layer.borderColor(.border)

        // Anything not covered by a built-in method: onChange.
        let attributed = UILabel()
        attributed.skin.onChange([.language, .theme, .fontSize]) { label in
            label.attributedText = NSAttributedString(
                string: SkinText.greeting_name("UIKit").resolved,
                attributes: [
                    .foregroundColor: SkinColor.accent.resolved,
                    .font: SkinFont.body16M.resolved,
                    .underlineStyle: NSUnderlineStyle.single.rawValue
                ]
            )
        }

        return [title, subtitle, unread, field, button, badge, outlined, attributed]
    }

    private func makeList() -> UIView {
        tableView.register(DemoCell.self, forCellReuseIdentifier: DemoCell.reuseIdentifier)
        tableView.dataSource = self
        tableView.isScrollEnabled = false
        tableView.heightAnchor.constraint(equalToConstant: 220).isActive = true
        tableView.skin.backgroundColor(.surface).separatorColor(.border)
        return tableView
    }

    private func makeSwiftUI() -> UIView {
        let host = UIHostingController(rootView: SwiftUIDemoView())
        addChild(host)
        host.view.backgroundColor = .clear
        host.didMove(toParent: self)
        return host.view
    }

    private func setupRefreshControl() {
        let refresh = UIRefreshControl()
        refresh.skin.title(.pull_to_refresh, color: .textSecondary, font: .caption13).tintColor(.accent)
        refresh.addAction(UIAction { [weak refresh] _ in
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) { refresh?.endRefreshing() }
        }, for: .valueChanged)
        scrollView.refreshControl = refresh
    }

    // MARK: - Layout

    private func setupLayout() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.spacing = 20
        view.addSubview(scrollView)
        scrollView.addSubview(stack)
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            stack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 16),
            stack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -24),
            stack.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -16)
        ])
    }

    private func makeSection(_ title: SkinText, _ views: [UIView]) -> UIView {
        let header = UILabel()
        header.skin.text(title).textColor(.textSecondary).font(.caption13)

        let body = UIStackView(arrangedSubviews: views)
        body.axis = .vertical
        body.spacing = 12
        body.isLayoutMarginsRelativeArrangement = true
        body.layoutMargins = UIEdgeInsets(top: 12, left: 12, bottom: 12, right: 12)
        body.layer.cornerRadius = 12
        body.skin.backgroundColor(.surface)

        let section = UIStackView(arrangedSubviews: [header, body])
        section.axis = .vertical
        section.spacing = 6
        return section
    }

    private func makeRow(_ title: SkinText, _ control: UIView) -> UIView {
        let label = UILabel()
        label.setContentHuggingPriority(.required, for: .horizontal)
        label.skin.text(title).textColor(.textPrimary).font(.body16)
        let row = UIStackView(arrangedSubviews: [label, control])
        row.spacing = 12
        row.alignment = .center
        return row
    }
}

// MARK: - UITableViewDataSource

extension DemoViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { 5 }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: DemoCell.reuseIdentifier, for: indexPath)
        (cell as? DemoCell)?.configure(row: indexPath.row)
        return cell
    }
}
