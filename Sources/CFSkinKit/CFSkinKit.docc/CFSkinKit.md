# ``CFSkinKit``

Theme, language and font size switching for UIKit and SwiftUI, applied instantly to every bound view.

## Overview

CFSkinKit binds view properties to *descriptors* (``SkinColor``, ``SkinText``, ``SkinFont``, ``SkinImage``)
instead of plain values. When one of the three settings of ``Skin`` changes, every live binding resolves
its descriptor again and writes the new value back. Screens do not need to be rebuilt, and no observer
code is needed.

```swift
titleLabel.skin
    .text(.welcome_title)      // follows Skin.language
    .textColor(.textPrimary)   // follows Skin.theme
    .font(.body16M)            // follows Skin.fontSize

Skin.language = .simplifiedChinese
Skin.theme = .dark
Skin.fontSize = .large
```

Descriptor constants are generated from your asset catalogs, strings files and a font token list by
`cfskin-gen`, a SwiftGen-based tool shipped with the package, so no resource name is written as a string.

## Topics

### Essentials

- ``Skin``
- ``SkinConfiguration``
- ``SkinLanguage``
- ``SkinTheme``
- ``SkinFontSize``

### Resources

- ``SkinColor``
- ``SkinText``
- ``SkinTextArgument``
- ``SkinFont``
- ``SkinImage``

### UIKit

- ``SkinCompatible``
- ``SkinProxy``
- ``SkinLayerProxy``
- ``SkinButtonConfigurationProxy``

### SwiftUI

- ``SkinLabel``
- ``SkinImageView``
- ``SkinObservable``

### Observing Changes

- ``SkinChange``
- ``SkinChangeKind``

### Persistence

- ``SkinStorage``
- ``UserDefaultsSkinStorage``
