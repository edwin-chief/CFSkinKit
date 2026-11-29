# Changelog

All notable changes to this project are documented in this file.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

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

[Unreleased]: https://github.com/edwin-chief/CFSkinKit/compare/0.1.0...HEAD
[0.1.0]: https://github.com/edwin-chief/CFSkinKit/releases/tag/0.1.0
