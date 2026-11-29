# Changelog

All notable changes to this project are documented in this file.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.2.0] - 2026-11-29

### Added

- `UIButton.Configuration` bindings through `button.skin.configuration`: `title`, `subtitle`,
  `baseForegroundColor`, `baseBackgroundColor`, `image`, `titleFont`, `subtitleFont`.
- `UINavigationBar` appearance bindings: `barBackgroundColor`, `barShadowColor`, `titleColor`, `titleFont`,
  `largeTitleColor`, `largeTitleFont`.
- `UITabBar` appearance bindings: `barBackgroundColor`, `barShadowColor`, `itemTitleColor(_:for:)`,
  `itemTitleFont(_:for:)`, `itemIconColor(_:for:)`, `unselectedItemTintColor`.
- `UIBarItem.image`, `UITabBarItem.selectedImage` / `badgeColor`, `UIBarButtonItem.tintColor`.
- `UITableView.separatorColor` / `sectionIndexColor` / `backgroundViewColor`, `UICollectionView.backgroundViewColor`.
- `UISegmentedControl`: segment titles and images, `selectedSegmentTintColor`, title color and font per state.
- `UISearchBar`: placeholder, text color, font, search field background, `barTintColor`.
- `UITextField.placeholder(_:color:font:)` for a styled placeholder.
- `UISwitch`, `UISlider`, `UIProgressView`, `UIActivityIndicatorView`, `UIPageControl` colors.
- `UIRefreshControl.title(_:color:font:)`.
- `UILabel.highlightedTextColor` / `shadowColor`, `UIButton.backgroundImage(_:for:)`, `UIImageView.highlightedImage`.
- Bindings on layers you own: `CALayer` colors, `CAShapeLayer.fillColor` / `strokeColor`, `CAGradientLayer.colors`.
- `SkinColor.cgColor` and `Skin.effectiveTraitCollection()` to resolve colors outside of a view.

### Changed

- The performance test only asserts its one-frame budget when `CFSKIN_PERF_ASSERT=1` is set; CI reports
  failing tests as annotations.

### Fixed

- `UIButton` `font(_:)` now works for configuration-based buttons (applied through `titleTextAttributesTransformer`).

## [0.1.0] - 2026-11-29

### Added

- `Skin` entry point with three persisted settings: `language`, `theme`, `fontSize`.
- Descriptors: `SkinColor`, `SkinImage`, `SkinText` (typed format arguments), `SkinFont` (weights, `.fixed`).
- UIKit bindings through `object.skin` for `UIView`, `UILabel`, `UIButton`, `UITextField`, `UITextView`,
  `UIImageView`, `UINavigationItem`, `UIBarItem`, layer colors, and `onChange` for everything else.
- SwiftUI helpers: `SkinLabel`, `SkinImageView`, `skinForeground`, `skinBackground`, `skinFont`.
- `Skin.changes` publisher and `Skin.observable`.
- `cfskin-gen` code generator (SwiftGen templates and post-processing) configured by `cfskin.json`,
  with a `--check` mode for CI.
- Example app, DocC documentation and CI.

[Unreleased]: https://github.com/edwin-chief/CFSkinKit/compare/0.2.0...HEAD
[0.2.0]: https://github.com/edwin-chief/CFSkinKit/compare/0.1.0...0.2.0
[0.1.0]: https://github.com/edwin-chief/CFSkinKit/releases/tag/0.1.0
