# ClipBored

軽量な macOS 向けクリップボード履歴ツールです。`Shift + Command + V` で検索付き履歴パネルを開き、保存済みテキストを現在の入力欄へ貼り付けできます。

## 主要方針

- 外部依存なしの `Swift 6 + AppKit / SwiftUI`
- テキストのみ保存
- ローカル暗号化保存
- グローバルショートカットは `Shift + Command + V`
- 高リスクアプリの一部は既定で除外
- 一覧選択後は元のアプリへ戻って `Command + V` を送る
- メニューバークリック時には履歴本文を表示しない

## 開発コマンド

```bash
swift build
swift test
swift run
```

## 現状の前提

- このリポジトリは `swift build` / `swift run` を前提にしています。
- App Sandbox や Hardened Runtime の有効化、署名、notarization は Xcode アプリ化の段階で追加する想定です。
- `Shift + Option + V` は `macOS Sequoia` 以降の制約を踏まえて採用していません。
- 自動貼り付けを使うには、macOS のアクセシビリティ許可が必要です。
