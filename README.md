# ClipBored

軽量な macOS 向けクリップボード履歴ツールです。`Shift + Command + V` で検索付き履歴パネルを開き、保存済みテキストをクリップボードへ戻せます。

## リポジトリ構成

- `ClipBored/`: macOS アプリ本体のソースと `Info.plist`
- `ClipBoredTests/`: ユニットテスト
- `ClipBored.xcodeproj/`: 署名付き `.app` を作るための Xcode プロジェクト
- `Config/`: Xcode の build settings
- `scripts/`: プロジェクト生成、ビルド、インストール補助
- `docs/`: 設計メモ

## 主要方針

- 外部依存なしの `Swift 6 + AppKit / SwiftUI`
- テキストのみ保存
- ローカル暗号化保存
- グローバルショートカットは `Shift + Command + V`
- 高リスクアプリの一部は既定で除外
- 一覧選択後はクリップボードへ再コピーする
- メニューバークリック時には履歴本文を表示しない
- ログイン時起動は Apple 推奨の `SMAppService` を使う

## 開発コマンド

```bash
swift build --scratch-path "$PWD/.scratch-build/build"
swift test --scratch-path "$PWD/.scratch-build/test"
swift run
scripts/build-app.sh
scripts/install-app.sh
```

## 現状の前提

- `swift build` / `swift test` / `swift run` は開発確認用です。
- ログイン時起動を安定させる運用は、`ClipBored.xcodeproj` から署名付き `.app` を作る前提です。
- `Shift + Option + V` は `macOS Sequoia` 以降の制約を踏まえて採用していません。
- ログイン時起動の有効化は `.app` バンドルとして実行しているときにだけ機能します。`swift run` 実行中はメニューから案内のみ表示します。
- Xcode が入らない古い macOS では、既存の `.app` を使うか `swift run` / `swift build` ベースで運用してください。

## .app と自動起動

- 必要なときは `ruby scripts/generate-xcodeproj.rb` で `ClipBored.xcodeproj` を生成または更新できます。
- Xcode をインストールし、`ClipBored.xcodeproj` を開いて Signing で team を設定します。
- `scripts/build-app.sh` は project 生成を更新したうえで、`xcodebuild` で署名付き `dist/ClipBored.app` を生成します。
- `scripts/install-app.sh` で `~/Applications/ClipBored.app` に配置できます。
- `.app` を起動したあと、メニューの `ログイン時に起動を有効化` を選ぶと `SMAppService` でログイン項目に登録します。
- 署名付き `.app` が作れない環境でも、履歴の再コピー機能自体は `swift run` や既存の `.app` で使えます。

## 現在の操作仕様

- 履歴から `Enter` またはクリックで選ぶと、内容をクリップボードへ再コピーします。
- 選択直後は元のアプリへフォーカスを戻すので、そのまま `Command + V` を押せます。
- 自動貼り付けは行いません。アクセシビリティ許可も不要です。
- メニューバークリック時には履歴本文を表示せず、管理操作だけを出します。
