# CFSkinKit

[![CI](https://github.com/edwin-chief/CFSkinKit/actions/workflows/ci.yml/badge.svg)](https://github.com/edwin-chief/CFSkinKit/actions/workflows/ci.yml)
![Platforms](https://img.shields.io/badge/platforms-iOS%2015%2B-blue)
![Swift](https://img.shields.io/badge/Swift-5.9%20%7C%206-orange)
![SPM](https://img.shields.io/badge/SPM-compatible-brightgreen)
[![License](https://img.shields.io/badge/license-MIT-lightgrey)](LICENSE)

English | [简体中文](README_CN.md)

Switch **theme**, **language** and **font size** at runtime in UIKit and SwiftUI. Every bound view updates instantly: no screen rebuilds, no observers, no reload code.

```swift
titleLabel.skin
    .text(.welcome_title)      // follows Skin.language
    .textColor(.textPrimary)   // follows Skin.theme
    .font(.body16M)            // follows Skin.fontSize

Skin.language = .simplifiedChinese   // applied, persisted and propagated immediately
Skin.theme    = .dark
Skin.fontSize = .large
```

## Features

- **One entry point**: three settings on `Skin`. Assign a value and you are done.
- **Instant updates** for visible screens, screens deeper in the navigation stack, and reused cells.
- **No strings in your code**: colors, images, texts and fonts are typed constants generated with [SwiftGen](https://github.com/SwiftGen/SwiftGen). A renamed or removed resource is a compile error.
- **Typed format arguments**: `"%d unread"` becomes `SkinText.unread_count(_: Int)`.
- **UIKit and SwiftUI** share the same constants.
- **`CGColor` handled**: layer colors are refreshed when the appearance changes.
- **Safe by construction**: bindings are released with their views and never retain them.
- **Zero dependencies**, Swift 6 language mode ready.

## Requirements

| | Minimum |
|---|---|
| iOS | 15.0 |
| Swift | 5.9 (Swift 6 language mode supported) |
| Xcode | 15.0 |
| Code generation | [SwiftGen](https://github.com/SwiftGen/SwiftGen) 6.6+, Python 3 |

## Installation

### Swift Package Manager

In Xcode: **File ▸ Add Package Dependencies…** and enter `https://github.com/edwin-chief/CFSkinKit.git`.

Or in `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/edwin-chief/CFSkinKit.git", exact: "0.2.0")
]
```

## Quick Start

### 1. Generate constants

Create a `cfskin.json` next to your resources (see [Code Generation](#code-generation)):

```json
{
  "output": "MyApp/Generated",
  "colors": ["MyApp/Assets.xcassets"],
  "images": ["MyApp/Assets.xcassets"],
  "strings": { "directory": "MyApp", "languages": ["en", "zh-Hans"] },
  "fonts": { "tokens": "SkinFontTokens.yml" }
}
```

Run the generator and add the `Generated` folder to your target:

```bash
brew install swiftgen
path/to/CFSkinKit/Scripts/cfskin-gen --config cfskin.json
```

### 2. Configure once

```swift
import CFSkinKit

extension SkinLanguage {
    static let english = SkinLanguage(code: "en", displayName: "English")
    static let simplifiedChinese = SkinLanguage(code: "zh-Hans", displayName: "简体中文")
}

func application(_ application: UIApplication,
                 didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
    Skin.configure(SkinConfiguration(
        languages: [.english, .simplifiedChinese],
        defaultLanguage: .english
    ))
    return true
}
```

### 3. Bind and switch

```swift
label.skin.text(.welcome_title).textColor(.textPrimary).font(.body16)

Skin.theme = .dark   // label updates now
```

## Usage

### Settings

| Setting | Values | Updates |
|---------|--------|---------|
| `Skin.language` | your `SkinLanguage` constants | texts |
| `Skin.theme` | `.system`, `.light`, `.dark` | colors, images |
| `Skin.fontSize` | `.small` (−2 pt), `.regular`, `.large` (+2 pt) | fonts |

Settings are persisted with `UserDefaults` (keys prefixed with `cfskin.`). On first launch the language is matched against the system preferences.

### Configuration

| Parameter | Default | Description |
|-----------|---------|-------------|
| `languages` | required | Supported languages; each `code` matches an `.lproj` folder |
| `defaultLanguage` | first language | Fallback when a text is missing |
| `languageAliases` | `[:]` | System codes to supported codes, e.g. `["zh-HK": "zh-Hant"]` |
| `resourceBundle` | `.main` | Bundle with the asset catalogs and `.lproj` folders |
| `stringsTable` | `"Localizable"` | Strings table name |
| `storage` | `UserDefaultsSkinStorage()` | Persistence; inject your own for tests |

### UIKit

Each method applies the value **immediately** and again whenever the setting it follows changes. Binding the same property again replaces the previous binding. Bindings are released with the object.

| Type | Methods |
|------|---------|
| `UIView` (every view) | `backgroundColor`, `tintColor`, `layer.borderColor`, `layer.backgroundColor`, `layer.shadowColor`, `onChange` |
| `UILabel` | `text`, `textColor`, `font`, `highlightedTextColor`, `shadowColor` |
| `UIButton` | `title(_:for:)`, `titleColor(_:for:)`, `image(_:for:)`, `backgroundImage(_:for:)`, `font` |
| `UIButton.Configuration` (`button.skin.configuration`) | `title`, `subtitle`, `baseForegroundColor`, `baseBackgroundColor`, `image`, `titleFont`, `subtitleFont` |
| `UITextField` | `placeholder`, `placeholder(_:color:font:)`, `textColor`, `font` |
| `UITextView` | `textColor`, `font` |
| `UISearchBar` | `placeholder`, `placeholder(_:color:font:)`, `textColor`, `font`, `searchFieldBackgroundColor`, `barTintColor` |
| `UIImageView` | `image`, `highlightedImage` |
| `UISegmentedControl` | `title(_:forSegmentAt:)`, `image(_:forSegmentAt:)`, `selectedSegmentTintColor`, `titleColor(_:for:)`, `titleFont(_:for:)` |
| `UISwitch` | `onTintColor`, `thumbTintColor` |
| `UISlider` | `minimumTrackTintColor`, `maximumTrackTintColor`, `thumbTintColor` |
| `UIProgressView` | `progressTintColor`, `trackTintColor` |
| `UIActivityIndicatorView` | `color` |
| `UIPageControl` | `currentPageIndicatorTintColor`, `pageIndicatorTintColor` |
| `UIRefreshControl` | `title(_:color:font:)` |
| `UITableView` | `separatorColor`, `sectionIndexColor`, `backgroundViewColor` |
| `UICollectionView` | `backgroundViewColor` |
| `UINavigationBar` | `barBackgroundColor`, `barShadowColor`, `titleColor`, `titleFont`, `largeTitleColor`, `largeTitleFont` |
| `UITabBar` | `barBackgroundColor`, `barShadowColor`, `itemTitleColor(_:for:)`, `itemTitleFont(_:for:)`, `itemIconColor(_:for:)`, `unselectedItemTintColor` |
| `UINavigationItem` | `title` |
| `UIBarItem` (`UITabBarItem`, `UIBarButtonItem`) | `title`, `image` |
| `UITabBarItem` | `selectedImage`, `badgeColor` |
| `UIBarButtonItem` | `tintColor` |
| `CALayer` | `backgroundColor`, `borderColor`, `shadowColor` |
| `CAShapeLayer` | `fillColor`, `strokeColor` |
| `CAGradientLayer` | `colors` |

```swift
navigationItem.skin.title(.settings_title)

button.skin
    .title(.button_continue, for: .normal)
    .titleColor(.accent, for: .normal)
    .titleColor(.textSecondary, for: .disabled)

card.layer.borderWidth = 1
card.skin.backgroundColor(.surface).layer.borderColor(.border)

progressLabel.skin.text(.unread_count(count))     // rebind when `count` changes
priceLabel.skin.font(SkinFont.mono14.fixed)       // fixed size, ignores Skin.fontSize
```

#### Configuration-based buttons

Buttons created with `UIButton(configuration:)` ignore `setTitleColor(_:for:)` and override `titleLabel.font`. Bind them through `skin.configuration` (assign the configuration first):

```swift
let button = UIButton(configuration: .filled())
button.skin.configuration
    .title(.button_continue)
    .baseForegroundColor(.onAccent)
    .baseBackgroundColor(.accent)
    .titleFont(.body16M)
```

`title(_:for:)` keeps working on these buttons, and `font(_:)` switches to `titleTextAttributesTransformer` automatically.

#### Bars

Navigation bar and tab bar bindings write into their `UIBarAppearance` objects. They always update `standardAppearance`, and also the other appearances (`scrollEdgeAppearance`, compact ones) when you have set them. Configure the appearances first:

```swift
let appearance = UINavigationBarAppearance()
appearance.configureWithOpaqueBackground()
navigationBar.standardAppearance = appearance
navigationBar.scrollEdgeAppearance = appearance
navigationBar.skin.barBackgroundColor(.surface).titleColor(.textPrimary).titleFont(.body16M)

tabBar.skin
    .itemTitleColor(.accent, for: .selected)
    .itemIconColor(.textSecondary, for: .normal)
```

#### Layers you own

`CALayer`, `CAShapeLayer` and `CAGradientLayer` can be bound directly, which is handy for charts and gradients. A layer has no trait collection, so colors are resolved with `Skin.theme` (or the screen appearance when following the system). For a view's own layer, prefer `view.skin.layer`.

```swift
gradientLayer.skin.colors([.accent, .surface])
ringLayer.skin.strokeColor(.accent).fillColor(.clear)
```

#### Anything else: `onChange`

```swift
label.skin.onChange([.language, .theme, .fontSize]) { label in
    label.attributedText = NSAttributedString(
        string: SkinText.greeting_name("Ann").resolved,
        attributes: [.foregroundColor: SkinColor.accent.resolved, .font: SkinFont.body16M.resolved]
    )
}
```

The handler runs now and on every matching change. It receives the object, so **do not capture the object or `self` strongly**. The call site identifies the binding, so calling the same line repeatedly replaces it.

#### Reused cells

Bindings describe *how* to get a value, not the value. Bind static content once in `init`, and keep assigning data in `configure(with:)`:

```swift
override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
    super.init(style: style, reuseIdentifier: reuseIdentifier)
    contentView.skin.backgroundColor(.surface)
    nameLabel.skin.textColor(.textPrimary).font(.body16)   // color and font only
}

func configure(with user: User) {
    nameLabel.text = user.name                              // data
}
```

Do not bind a property *and* assign it directly; the next change would overwrite the direct value.

### SwiftUI

```swift
VStack(alignment: .leading) {
    SkinLabel(.welcome_title)
        .skinFont(.title24B)
        .skinForeground(.textPrimary)
    SkinImageView(.badge)
}
.skinBackground(.surface)
```

SwiftUI skips views whose value did not change, so these helpers observe `Skin.observable` themselves. For custom views, observe it directly:

```swift
struct PriceView: View {
    @ObservedObject private var skin = Skin.observable
    var body: some View {
        Text(verbatim: SkinText.welcome_title.resolved)
            .foregroundColor(SkinColor.textPrimary.swiftUIColor)
    }
}
```

### Reading values and observing changes

```swift
SkinColor.textPrimary.resolved            // UIColor (dynamic)
SkinColor.textPrimary.cgColor(for: view)  // CGColor for the view's appearance
SkinText.welcome_title.resolved           // String in the current language
SkinText.welcome_title.resolved(in: .english)
SkinFont.body16.resolved                  // UIFont with the size step applied
SkinImage.badge.resolved                  // UIImage?

Skin.changes                              // coalesced events, after views are updated
    .sink { change in if change.kinds.contains(.language) { reloadContent() } }
    .store(in: &cancellables)
```

Changes made in the same run loop are coalesced. Call `Skin.flushPendingChanges()` to apply them synchronously (useful in tests).

## Code Generation

`Scripts/cfskin-gen` drives SwiftGen with the templates in `Templates/` and post-processes the output. It needs Python 3 and SwiftGen, nothing else.

```bash
cfskin-gen --config cfskin.json           # generate
cfskin-gen --config cfskin.json --check   # CI: fail if the committed output is out of date
```

**Where is the script?** It ships with the package, at the version you depend on:

- Swift packages: `.build/checkouts/CFSkinKit/Scripts/cfskin-gen`
- Xcode projects: `<DerivedData>/<Project>/SourcePackages/checkouts/CFSkinKit/Scripts/cfskin-gen`
- Or clone this repository at the same tag.

Commit the generated files so that builds and CI do not need SwiftGen.

### `cfskin.json`

Paths are relative to the configuration file. Every section except `output` is optional.

```json
{
  "output": "MyApp/Generated",
  "accessLevel": "internal",
  "colors": ["MyApp/Colors.xcassets"],
  "images": ["MyApp/Images.xcassets"],
  "strings": {
    "directory": "MyApp/Resources",
    "table": "Localizable",
    "languages": ["en", "zh-Hans"]
  },
  "fonts": {
    "tokens": "SkinFontTokens.yml",
    "files": ["MyApp/Fonts"]
  },
  "swiftgen": { "version": "6.6.3", "path": "swiftgen" }
}
```

| Key | Description |
|-----|-------------|
| `output` | Output directory for `Skin*+Generated.swift` |
| `accessLevel` | `internal` (default) or `public` (for a shared resources module) |
| `colors`, `images` | Asset catalogs |
| `strings.directory` | Folder containing the `*.lproj` folders |
| `strings.languages` | Language order; the first language provides the doc comments. Defaults to all `.lproj` folders |
| `fonts.tokens` | Font token list (below) |
| `fonts.files` | Font file folders; used to verify that every `font` in the token list exists |
| `swiftgen.version` | Required SwiftGen version (recommended, keeps output stable across machines) |

### Font tokens

```yaml
tokens:
  - { name: body16, size: 16 }                                     # system font, regular
  - { name: body16M, size: 16, weight: medium }                    # system font, medium
  - { name: price14, size: 14, weight: bold, font: Roboto-Bold }   # custom font (PostScript name)
```

`weight` is one of `regular` (default), `medium`, `semibold`, `bold`, `black`.

### Naming

Constant names match resource names and keys exactly (only the first letter is lowercased), so you can search for a key and find its constant:

| Resource | Constant |
|----------|----------|
| colorset `textPrimary` | `SkinColor.textPrimary` |
| imageset `badge` | `SkinImage.badge` |
| key `welcome_title` | `SkinText.welcome_title` |
| key `unread_count` = `"%d unread"` | `SkinText.unread_count(_ p1: Int)` |
| token `body16M` | `SkinFont.body16M` |

Placeholders map to `Int` (`%d`, `%i`, `%u`…), `Double` (`%f`, `%e`, `%g`) and `String` (`%@` and others).

### Checks

| Check | Result |
|-------|--------|
| Identifier collision | error |
| Font token uses a font that is not in `fonts.files` | error |
| Duplicate font token, unknown weight | error |
| Key is not a valid identifier (spaces, newlines…) | skipped, warning |
| Empty imageset / colorset | skipped, warning |
| Placeholders differ between languages | warning |
| Keys missing per language | info |

Keys are merged across all languages, so a key that exists in only one language still gets a constant. At runtime a text falls back to the default language, then to the key.

## Example

`Examples/CFSkinKitDemo` is a runnable app covering every feature: settings, labels, buttons, text fields, images with dark variants, layer colors, `onChange`, reused cells and SwiftUI.

```bash
open Examples/CFSkinKitDemo/CFSkinKitDemo.xcodeproj
```

## How It Works

1. `view.skin.xxx(...)` stores a small binding (the settings it follows and how to write the value) in an associated object on the view, and applies it once.
2. A weak table indexes every object that has bindings.
3. Assigning a setting records the change. Changes within one run loop are coalesced; then only the bindings that follow the changed settings are replayed.
4. Resolved colors and fonts are cached, so a replay resolves each descriptor once.

Replaying 1000 views with three bindings each takes less than one frame (16 ms) on a simulator (covered by a test). With 5000 views, the font size replay takes about 27 ms. Most of that time is spent in UIKit's `UILabel.font` setter.

## Limitations

The 0.x series focuses on the core. Not supported yet:

- Custom themes beyond light/dark (for example several brand palettes).
- String Catalogs (`.xcstrings`), plurals (`.stringsdict`) and right-to-left layout switching.
- Dynamic Type. The font size steps are a fixed −2 / 0 / +2 pt.
- App extensions (the library uses `UIApplication.shared`) and platforms other than iOS.
- Multiple independent instances: `Skin` is global.

`Skin.theme` sets `overrideUserInterfaceStyle` on every window, so it also affects views that do not use CFSkinKit. Switching back to `.system` only clears the overrides that CFSkinKit set.

Issues and pull requests are welcome, see [CONTRIBUTING](CONTRIBUTING.md).

## License

CFSkinKit is available under the MIT license. See [LICENSE](LICENSE).
