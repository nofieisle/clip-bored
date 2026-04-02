# Repository Guidelines

## Project Structure & Module Organization

- `ClipBored/`: macOS app source. Key areas include UI (`ChooserView.swift`, `StatusMenuController.swift`), app lifecycle (`AppDelegate.swift`, `ClipBoredApp.swift`), and services such as clipboard/history/login-item handling.
- `ClipBored/Resources/Info.plist`: app bundle metadata for Xcode builds.
- `ClipBoredTests/`: unit tests using Swift Testing.
- `Config/`: shared Xcode build settings (`Base.xcconfig`, `Debug.xcconfig`, `Release.xcconfig`).
- `ClipBored.xcodeproj/`: Xcode project for signed `.app` builds.
- `scripts/`: helper scripts for project generation, app builds, and install steps.
- `docs/`: design notes and planning docs.

## Build, Test, and Development Commands

- `swift build --scratch-path "$PWD/.scratch-build/build"`: build the app with local scratch output.
- `swift test --scratch-path "$PWD/.scratch-build/test"`: run the test suite.
- `swift run`: launch the development build from SwiftPM.
- `ruby scripts/generate-xcodeproj.rb`: regenerate `ClipBored.xcodeproj` after structure changes.
- `scripts/build-app.sh`: build `dist/ClipBored.app` with `xcodebuild` when full Xcode is available.
- `scripts/install-app.sh`: copy the built app into `~/Applications/ClipBored.app`.

## Coding Style & Naming Conventions

- Use Swift 6 style and existing project patterns: 4-space indentation, `UpperCamelCase` for types, `lowerCamelCase` for methods/properties.
- Keep files focused on one primary type or service.
- Prefer small, explicit service objects (`HistoryStore`, `HotKeyService`, `LaunchAtLoginService`) over large controllers.
- Match existing Japanese UI strings unless a file already establishes English-only text.
- No formatter or linter is configured; keep edits consistent with surrounding code.

## Testing Guidelines

- Tests live in `ClipBoredTests/ClipBoredAppTests.swift` and use the `Testing` framework.
- Add tests for non-trivial behavior changes in clipboard history, persistence, filtering, or selection behavior.
- Name tests descriptively, for example `encryptedHistoryRoundTrip()` or `itemsArePrunedByRetentionAndCount()`.

## Commit & Pull Request Guidelines

- Follow the existing commit pattern: `<type>: <Japanese summary>`, for example `fix: 選択後に元のアプリへフォーカスを戻す`.
- Common types here are `feat`, `fix`, and `refactor`.
- PRs should include a short problem/solution summary, local verification steps, and screenshots or screen recordings for UI changes.

## Security & Configuration Tips

- Do not log clipboard contents or commit secrets.
- Clipboard history is intentionally encrypted; keep Keychain and persistence changes conservative.
- Accessibility-dependent behavior is intentionally avoided in the current design; document any new permission requirements in `README.md` before introducing them.
- Keep `README.md` aligned with actual runtime behavior. If planning docs diverge, treat `docs/clipbored-v1-plan.md` as historical context and update the note there.
