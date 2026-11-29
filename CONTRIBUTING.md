# Contributing

Thanks for your interest in CFSkinKit. Bug reports, ideas and pull requests are welcome.

## Reporting issues

Please include the CFSkinKit, iOS and Xcode versions, what you expected, what happened,
and ideally a minimal snippet or a change to the example app that reproduces it.

## Development

```bash
git clone https://github.com/edwin-chief/CFSkinKit.git
cd CFSkinKit
open Package.swift                       # library and tests
open Examples/CFSkinKitDemo/CFSkinKitDemo.xcodeproj
```

Run the tests:

```bash
xcodebuild test -scheme CFSkinKit -destination 'platform=iOS Simulator,name=iPhone 16'
```

The performance test prints replay durations. To also assert the one-frame budget (on a developer machine,
not on shared CI runners):

```bash
TEST_RUNNER_CFSKIN_PERF_ASSERT=1 xcodebuild test -scheme CFSkinKit -destination 'platform=iOS Simulator,name=iPhone 16'
```

The code generator needs SwiftGen (`brew install swiftgen`) and Python 3:

```bash
python3 -m unittest discover -s Tests/Generator -v
Scripts/cfskin-gen --config Examples/CFSkinKitDemo/cfskin.json --check
```

## Pull requests

- Keep changes focused; one topic per pull request.
- Add or update tests for behavior changes.
- Document public API with `///` comments; it appears in the DocC documentation.
- The library must keep building in Swift 6 language mode without warnings, and must not gain dependencies.
- If you change a template or `cfskin-gen`, regenerate the example (`Scripts/cfskin-gen --config Examples/CFSkinKitDemo/cfskin.json`) and commit the result.
- Add an entry under `[Unreleased]` in `CHANGELOG.md`.

## Adding support for a UIKit property

Add a `SkinProxy+YourType.swift` file in `Sources/CFSkinKit/UIKit/`, following the existing ones:

```swift
public extension SkinProxy where Base: UIStepper {
    /// Binds `tintColor` of the increment and decrement images.
    @discardableResult
    func stepperTint(_ color: SkinColor) -> SkinProxy<Base> {
        bind(SkinBindingID("stepperTint"), .theme) { $0.tintColor = color.resolved }
    }
}
```

The second argument is the setting the property follows (`.theme`, `.language` or `.fontSize`).

## Code of conduct

Be respectful and constructive. Harassment of any kind is not tolerated.
