import SwiftUI

struct ChooserView: View {
    @ObservedObject var appState: AppState
    let onActivate: (ClipboardItem) -> Void
    let onClose: () -> Void

    @FocusState private var isSearchFieldFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Image(systemName: "doc.on.clipboard")
                    .foregroundStyle(.secondary)
                TextField(
                    "履歴を検索",
                    text: Binding(
                        get: { appState.chooserQuery },
                        set: { appState.chooserQuery = $0 }
                    )
                )
                .textFieldStyle(.roundedBorder)
                .focused($isSearchFieldFocused)

                Button(action: onClose) {
                    Label("閉じる", systemImage: "xmark.circle.fill")
                        .labelStyle(.titleAndIcon)
                }
                .buttonStyle(.borderless)
                .foregroundStyle(.secondary)
            }
            .padding(16)

            Divider()

            if appState.filteredItems.isEmpty {
                ContentUnavailableView(
                    "履歴がありません",
                    systemImage: "clipboard",
                    description: Text("テキストをコピーするとここに履歴が表示されます。")
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 0) {
                            ForEach(Array(appState.filteredItems.enumerated()), id: \.element.id) { index, item in
                                Button {
                                    onActivate(item)
                                } label: {
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text(item.chooserPreview)
                                            .font(.body)
                                            .foregroundStyle(.primary)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                        HStack {
                                            if let sourceBundleID = item.sourceBundleID {
                                                Text(sourceBundleID)
                                                    .font(.caption)
                                                    .foregroundStyle(.secondary)
                                            }
                                            Spacer()
                                            Text(item.copiedAt.formatted(date: .abbreviated, time: .shortened))
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 12)
                                    .background(index == appState.selectionIndex ? Color.accentColor.opacity(0.18) : Color.clear)
                                }
                                .buttonStyle(.plain)
                                .id(item.id)
                                .onHover { isHovering in
                                    guard isHovering else {
                                        return
                                    }

                                    appState.selectItem(at: index)
                                }
                            }
                        }
                    }
                    .onAppear {
                        scrollToSelection(using: proxy)
                    }
                    .onChange(of: appState.selectedItem?.id) { _, _ in
                        scrollToSelection(using: proxy)
                    }
                }
            }

            Divider()

            HStack {
                Text("↑↓ で選択 / Enter でクリップボードへ再コピー / Esc で閉じる")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Spacer()
                if appState.isPaused {
                    Label("監視停止中", systemImage: "pause.circle")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .frame(width: 560, height: 460)
        .background(.regularMaterial)
        .onAppear {
            DispatchQueue.main.async {
                isSearchFieldFocused = true
            }
        }
        .onExitCommand(perform: onClose)
    }

    private func scrollToSelection(using proxy: ScrollViewProxy) {
        guard let selectedID = appState.selectedItem?.id else {
            return
        }

        withAnimation(.easeInOut(duration: 0.12)) {
            proxy.scrollTo(selectedID, anchor: .center)
        }
    }
}
