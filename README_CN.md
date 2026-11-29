# CFSkinKit

[![CI](https://github.com/edwin-chief/CFSkinKit/actions/workflows/ci.yml/badge.svg)](https://github.com/edwin-chief/CFSkinKit/actions/workflows/ci.yml)
![Platforms](https://img.shields.io/badge/platforms-iOS%2015%2B-blue)
![Swift](https://img.shields.io/badge/Swift-5.9%20%7C%206-orange)
![SPM](https://img.shields.io/badge/SPM-compatible-brightgreen)
[![License](https://img.shields.io/badge/license-MIT-lightgrey)](LICENSE)

[English](README.md) | 简体中文

在 UIKit 和 SwiftUI 中运行时切换**主题**、**语言**和**字号**。所有已绑定的视图当场更新:不用重建页面,不用写监听,不用写刷新代码。

```swift
titleLabel.skin
    .text(.welcome_title)      // 跟随 Skin.language
    .textColor(.textPrimary)   // 跟随 Skin.theme
    .font(.body16M)            // 跟随 Skin.fontSize

Skin.language = .simplifiedChinese   // 立即生效、自动持久化、自动更新
Skin.theme    = .dark
Skin.fontSize = .large
```

## 特性

- **一个入口**:`Skin` 上的三个设置,赋值即可。
- **即时更新**:当前页面、导航栈里暂时不可见的页面、复用的 Cell 都会更新。
- **代码里没有字符串**:颜色、图片、文案、字体都是用 [SwiftGen](https://github.com/SwiftGen/SwiftGen) 生成的强类型常量。资源被改名或删除时,引用处编译报错。
- **带类型的格式化参数**:`"%d 条未读"` 生成 `SkinText.unread_count(_: Int)`。
- **UIKit 与 SwiftUI** 共用同一套常量。
- **处理了 `CGColor`**:外观变化时,图层颜色会被重新解析。
- **生命周期安全**:绑定随视图释放,不会持有视图。
- **零依赖**,支持 Swift 6 语言模式。

## 环境要求

| | 最低版本 |
|---|---|
| iOS | 15.0 |
| Swift | 5.9(支持 Swift 6 语言模式) |
| Xcode | 15.0 |
| 代码生成 | [SwiftGen](https://github.com/SwiftGen/SwiftGen) 6.6+、Python 3 |

## 安装

### Swift Package Manager

Xcode 中选择 **File ▸ Add Package Dependencies…**,输入 `https://github.com/edwin-chief/CFSkinKit.git`。

或在 `Package.swift` 中:

```swift
dependencies: [
    .package(url: "https://github.com/edwin-chief/CFSkinKit.git", exact: "0.2.0")
]
```

## 快速上手

### 1. 生成常量

在资源旁边创建 `cfskin.json`(格式见[代码生成](#代码生成)):

```json
{
  "output": "MyApp/Generated",
  "colors": ["MyApp/Assets.xcassets"],
  "images": ["MyApp/Assets.xcassets"],
  "strings": { "directory": "MyApp", "languages": ["en", "zh-Hans"] },
  "fonts": { "tokens": "SkinFontTokens.yml" }
}
```

执行生成,并把 `Generated` 目录加入 target:

```bash
brew install swiftgen
path/to/CFSkinKit/Scripts/cfskin-gen --config cfskin.json
```

### 2. 配置一次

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

### 3. 绑定与切换

```swift
label.skin.text(.welcome_title).textColor(.textPrimary).font(.body16)

Skin.theme = .dark   // label 当场更新
```

## 用法

### 三个设置

| 设置 | 取值 | 影响 |
|------|------|------|
| `Skin.language` | 你定义的 `SkinLanguage` 常量 | 文案 |
| `Skin.theme` | `.system`、`.light`、`.dark` | 颜色、图片 |
| `Skin.fontSize` | `.small`(−2 pt)、`.regular`、`.large`(+2 pt) | 字体 |

设置用 `UserDefaults` 持久化,key 前缀为 `cfskin.`。首次启动时,语言按系统偏好语言匹配。

### 配置项

| 参数 | 默认值 | 说明 |
|------|--------|------|
| `languages` | 必填 | 支持的语言,`code` 与 `.lproj` 目录名一致 |
| `defaultLanguage` | 第一个语言 | 文案缺失时的回落语言 |
| `languageAliases` | `[:]` | 系统语言代码到支持语言的别名,例如 `["zh-HK": "zh-Hant"]` |
| `resourceBundle` | `.main` | xcassets 与 `.lproj` 所在 Bundle |
| `stringsTable` | `"Localizable"` | `.strings` 表名 |
| `storage` | `UserDefaultsSkinStorage()` | 持久化实现,单测可注入 |

### UIKit

每个方法会**立即赋值一次**,之后在它跟随的设置变化时再次赋值。同一属性重复绑定时,后设置的覆盖先设置的。绑定随对象释放。

| 类型 | 方法 |
|------|---------|
| `UIView` (所有视图) | `backgroundColor`, `tintColor`, `layer.borderColor`, `layer.backgroundColor`, `layer.shadowColor`, `onChange` |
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

progressLabel.skin.text(.unread_count(count))     // count 变化时重新绑定一次
priceLabel.skin.font(SkinFont.mono14.fixed)       // 固定字号,不跟随 Skin.fontSize
```

#### 基于 Configuration 的按钮

用 `UIButton(configuration:)` 创建的按钮会忽略 `setTitleColor(_:for:)`,也会覆盖 `titleLabel.font`。请通过 `skin.configuration` 绑定(先设置 configuration):

```swift
let button = UIButton(configuration: .filled())
button.skin.configuration
    .title(.button_continue)
    .baseForegroundColor(.onAccent)
    .baseBackgroundColor(.accent)
    .titleFont(.body16M)
```

这类按钮上 `title(_:for:)` 仍然有效,`font(_:)` 会自动改用 `titleTextAttributesTransformer`。

#### 导航栏与 TabBar

导航栏和 TabBar 的绑定写入它们的 `UIBarAppearance` 对象。始终更新 `standardAppearance`;`scrollEdgeAppearance` 和 compact 外观只有在你设置过时才更新。请先配置外观:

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

#### 自己创建的图层

`CALayer`、`CAShapeLayer`、`CAGradientLayer` 可以直接绑定,适合图表和渐变。图层没有 trait collection,颜色按 `Skin.theme` 解析(跟随系统时按屏幕外观)。视图自己的图层,优先用 `view.skin.layer`。

```swift
gradientLayer.skin.colors([.accent, .surface])
ringLayer.skin.strokeColor(.accent).fillColor(.clear)
```

#### 其他场景:`onChange`

```swift
label.skin.onChange([.language, .theme, .fontSize]) { label in
    label.attributedText = NSAttributedString(
        string: SkinText.greeting_name("Ann").resolved,
        attributes: [.foregroundColor: SkinColor.accent.resolved, .font: SkinFont.body16M.resolved]
    )
}
```

闭包立即执行一次,之后在指定设置变化时再执行。闭包参数就是对象本身,**不要在闭包里强引用这个对象或 `self`**。绑定以调用位置为标识,同一行代码重复执行只保留最后一次。

#### 复用的 Cell

绑定记录的是"如何取值",而不是值本身。静态内容在 `init` 里绑定一次,数据照常在 `configure(with:)` 里赋值:

```swift
override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
    super.init(style: style, reuseIdentifier: reuseIdentifier)
    contentView.skin.backgroundColor(.surface)
    nameLabel.skin.textColor(.textPrimary).font(.body16)   // 只绑定颜色和字体
}

func configure(with user: User) {
    nameLabel.text = user.name                              // 数据
}
```

同一属性不要既绑定又直接赋值,否则下次切换设置时,直接赋的值会被覆盖。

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

SwiftUI 不会重新计算值没有变化的视图,所以这些组件各自观察 `Skin.observable`。自定义视图直接观察它:

```swift
struct PriceView: View {
    @ObservedObject private var skin = Skin.observable
    var body: some View {
        Text(verbatim: SkinText.welcome_title.resolved)
            .foregroundColor(SkinColor.textPrimary.swiftUIColor)
    }
}
```

### 取值与监听变化

```swift
SkinColor.textPrimary.resolved            // UIColor(动态色)
SkinColor.textPrimary.cgColor(for: view)  // 按视图外观解析的 CGColor
SkinText.welcome_title.resolved           // 当前语言的 String
SkinText.welcome_title.resolved(in: .english)
SkinFont.body16.resolved                  // 已叠加字号档位的 UIFont
SkinImage.badge.resolved                  // UIImage?

Skin.changes                              // 合并后的事件,在视图更新之后发出
    .sink { change in if change.kinds.contains(.language) { reloadContent() } }
    .store(in: &cancellables)
```

同一个 runloop 内的多次设置会合并。需要同步生效时(例如单测里)调用 `Skin.flushPendingChanges()`。

## 代码生成

`Scripts/cfskin-gen` 用 `Templates/` 里的模板驱动 SwiftGen,并对生成结果做后处理。只依赖 Python 3 和 SwiftGen。

```bash
cfskin-gen --config cfskin.json           # 生成
cfskin-gen --config cfskin.json --check   # CI 用:已提交的生成物过期时失败
```

**脚本在哪里?** 它随包一起分发,版本与你依赖的版本一致:

- Swift Package:`.build/checkouts/CFSkinKit/Scripts/cfskin-gen`
- Xcode 工程:`<DerivedData>/<工程名>/SourcePackages/checkouts/CFSkinKit/Scripts/cfskin-gen`
- 或者克隆本仓库的同一个 tag。

请把生成物提交到 Git,这样构建和 CI 都不需要安装 SwiftGen。

### `cfskin.json`

路径相对于配置文件。除 `output` 外,其他配置都可以省略。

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

| 配置 | 说明 |
|------|------|
| `output` | `Skin*+Generated.swift` 的输出目录 |
| `accessLevel` | `internal`(默认)或 `public`(资源放在独立模块时使用) |
| `colors`、`images` | xcassets 列表 |
| `strings.directory` | 包含各 `*.lproj` 的目录 |
| `strings.languages` | 语言顺序,第一个语言提供文档注释。默认取全部 `.lproj` |
| `fonts.tokens` | 字体 token 清单(见下文) |
| `fonts.files` | 字体文件目录,用于校验 token 引用的字体确实存在 |
| `swiftgen.version` | 要求的 SwiftGen 版本(建议填写,保证不同机器生成结果一致) |

### 字体 token

```yaml
tokens:
  - { name: body16, size: 16 }                                     # 系统字体,regular
  - { name: body16M, size: 16, weight: medium }                    # 系统字体,medium
  - { name: price14, size: 14, weight: bold, font: Roboto-Bold }   # 自定义字体(PostScript 名)
```

`weight` 可选 `regular`(默认)、`medium`、`semibold`、`bold`、`black`。

### 命名规则

常量名与资源名或 key 完全一致,只把首字母改成小写。拿着 key 全局搜索就能找到对应常量:

| 资源 | 常量 |
|------|------|
| colorset `textPrimary` | `SkinColor.textPrimary` |
| imageset `badge` | `SkinImage.badge` |
| key `welcome_title` | `SkinText.welcome_title` |
| key `unread_count` = `"%d 条未读"` | `SkinText.unread_count(_ p1: Int)` |
| token `body16M` | `SkinFont.body16M` |

占位符映射:`%d`、`%i`、`%u` 等对应 `Int`,`%f`、`%e`、`%g` 对应 `Double`,`%@` 及其他对应 `String`。

### 生成时的检查

| 检查 | 结果 |
|------|------|
| 常量名冲突 | 失败 |
| 字体 token 引用的字体不在 `fonts.files` 中 | 失败 |
| 字体 token 重复、字重未知 | 失败 |
| key 不是合法标识符(含空格、换行等) | 跳过并告警 |
| 空的 imageset / colorset | 跳过并告警 |
| 同一 key 在各语言中的占位符不一致 | 告警 |
| 各语言缺失的 key 条数 | 提示 |

生成时合并所有语言的 key,只在一种语言里出现的 key 也会生成常量。运行时文案缺失,先回落到默认语言,再回落到 key 本身。

## 示例

`Examples/CFSkinKitDemo` 是可运行的示例 App,覆盖全部功能:设置切换、Label、按钮、输入框、带深色变体的图片、图层颜色、`onChange`、复用 Cell 和 SwiftUI。

```bash
open Examples/CFSkinKitDemo/CFSkinKitDemo.xcodeproj
```

## 实现原理

1. `view.skin.xxx(...)` 在视图的关联对象里保存一条绑定:它跟随哪个设置,以及如何写回值。绑定会先执行一次。
2. 一张弱引用表索引所有带绑定的对象。
3. 设置被赋值时记录变化。同一个 runloop 内的变化合并后,只重放跟随这些设置的绑定。
4. 颜色和字体的解析结果有缓存,一次重放中每个描述符只解析一次。

在模拟器上,1000 个视图、每个 3 条绑定的重放耗时小于一帧(16 ms),有单测覆盖。5000 个视图时,字号重放约 27 ms,大部分时间花在 UIKit 的 `UILabel.font` setter 上。

## 限制

0.x 版本聚焦核心功能,暂不支持:

- 浅色/深色之外的自定义主题(例如多套品牌配色)。
- String Catalog(`.xcstrings`)、复数(`.stringsdict`)、从右到左布局切换。
- 系统动态字号(Dynamic Type)。字号档位固定为 −2 / 0 / +2 pt。
- App Extension(库使用了 `UIApplication.shared`)以及 iOS 之外的平台。
- 多个独立实例:`Skin` 是全局的。

`Skin.theme` 会给所有 window 设置 `overrideUserInterfaceStyle`,没有使用 CFSkinKit 的视图也会受影响。切回 `.system` 时,只会清除 CFSkinKit 自己设置的覆盖。

欢迎提交 Issue 和 Pull Request,见 [CONTRIBUTING](CONTRIBUTING.md)。

## 许可证

CFSkinKit 基于 MIT 许可证开源,详见 [LICENSE](LICENSE)。
