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
- ログイン時起動は Apple 推奨の `SMAppService` を使う

## 開発コマンド

```bash
swift build
swift test
swift run
scripts/build-app.sh
scripts/install-app.sh
```

## 現状の前提

- このリポジトリは `swift build` / `swift run` を前提にしています。
- App Sandbox や Hardened Runtime の有効化、署名、notarization は Xcode アプリ化の段階で追加する想定です。
- `Shift + Option + V` は `macOS Sequoia` 以降の制約を踏まえて採用していません。
- 自動貼り付けを使うには、macOS のアクセシビリティ許可が必要です。
- ログイン時起動の有効化は `.app` バンドルとして実行しているときにだけ機能します。`swift run` 実行中はメニューから案内のみ表示します。

## .app と自動起動

- `scripts/build-app.sh` で `dist/ClipBored.app` を生成します。
- `scripts/install-app.sh` で `~/Applications/ClipBored.app` に配置できます。
- `.app` を起動したあと、メニューの `ログイン時に起動を有効化` を選ぶと `SMAppService` でログイン項目に登録します。
