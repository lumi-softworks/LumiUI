import SwiftUI

/// 文档式标签项：选中态、可选状态图标、脏标记、运行中指示、尾部文本与关闭按钮。
///
/// 各 App 的标签条容器（工具栏高度、横向滚动、浮动按钮预留）各不相同，
/// 本组件只统一标签本身的视觉与交互，容器仍由调用方组合。
///
/// ```swift
/// AppTabItem(
///     title: "query.sql",
///     systemImage: "doc.text",
///     isSelected: isActive,
///     isDirty: hasUnsavedChanges,
///     onSelect: { activate() },
///     onClose: { close() }
/// )
/// .contextMenu { Button("Rename…") {} }
/// ```
public struct AppTabItem: View {
    @LumiTheme private var theme
    @LumiMotionPreferenceReader private var motionPreference

    /// 关闭按钮的显示时机。
    public enum CloseButtonVisibility {
        /// 始终显示。
        case always
        /// 仅选中或悬停时显示。
        case selectedOrHovered
    }

    let title: String
    let systemImage: String?
    let systemImageTint: Color?
    let isSelected: Bool
    let isDirty: Bool
    let isBusy: Bool
    let trailingText: String?
    let titleMaxWidth: CGFloat?
    let closeButtonVisibility: CloseButtonVisibility
    let accessibilityValue: String?
    let onSelect: () -> Void
    let onClose: (() -> Void)?
    let onRename: (() -> Void)?

    @State private var isHovered = false

    public init(
        title: String,
        systemImage: String? = nil,
        systemImageTint: Color? = nil,
        isSelected: Bool,
        isDirty: Bool = false,
        isBusy: Bool = false,
        trailingText: String? = nil,
        titleMaxWidth: CGFloat? = nil,
        closeButtonVisibility: CloseButtonVisibility = .always,
        accessibilityValue: String? = nil,
        onSelect: @escaping () -> Void,
        onClose: (() -> Void)? = nil,
        onRename: (() -> Void)? = nil
    ) {
        self.title = title
        self.systemImage = systemImage
        self.systemImageTint = systemImageTint
        self.isSelected = isSelected
        self.isDirty = isDirty
        self.isBusy = isBusy
        self.trailingText = trailingText
        self.titleMaxWidth = titleMaxWidth
        self.closeButtonVisibility = closeButtonVisibility
        self.accessibilityValue = accessibilityValue
        self.onSelect = onSelect
        self.onClose = onClose
        self.onRename = onRename
    }

    public var body: some View {
        HStack(spacing: 5) {
            indicator

            Text(title)
                .font(isSelected ? .appMicroEmphasized : .appMicro)
                .lineLimit(1)
                .truncationMode(.middle)
                .foregroundStyle(isSelected ? theme.textPrimary : theme.textSecondary)
                .frame(maxWidth: titleMaxWidth, alignment: .leading)

            if let trailingText {
                Text(trailingText)
                    .font(.appMicro)
                    .foregroundStyle(theme.textTertiary)
                    .lineLimit(1)
            }

            if showsCloseButton, let onClose {
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(theme.textTertiary)
                        .frame(width: 14, height: 14)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help(LumiUILocalization.string("Close"))
            }
        }
        .padding(.leading, 8)
        .padding(.trailing, showsCloseButton ? 6 : 8)
        .padding(.vertical, 4)
        .frame(minHeight: 28)
        .appSurface(
            style: surfaceStyle,
            cornerRadius: 7,
            borderColor: isSelected ? theme.primary.opacity(0.35) : nil
        )
        .contentShape(Rectangle())
        .appHover { hovering in
            AppUI.Motion.animate(AppUI.Motion.enabled(AppUI.Motion.hover, preference: motionPreference)) {
                isHovered = hovering
            }
        }
        .onTapGesture { onSelect() }
        .onTapGesture(count: 2) { onRename?() }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(title)
        .accessibilityValue(accessibilityValue ?? "")
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction { onSelect() }
        .modifier(
            OptionalAccessibilityAction(
                name: Text(LumiUILocalization.string("Close")),
                action: onClose
            )
        )
        .modifier(
            OptionalAccessibilityAction(
                name: Text(LumiUILocalization.string("Rename…")),
                action: onRename
            )
        )
    }

    @ViewBuilder
    private var indicator: some View {
        if isBusy {
            ProgressView()
                .controlSize(.mini)
                .scaleEffect(0.6)
                .frame(width: 8, height: 8)
        } else if isDirty {
            Circle()
                .fill(theme.warning)
                .frame(width: 6, height: 6)
        } else if let systemImage {
            Image(systemName: systemImage)
                .font(.system(size: 10))
                .foregroundStyle(systemImageTint ?? theme.textTertiary)
                .frame(width: 10, height: 10)
        }
    }

    var showsCloseButton: Bool {
        guard onClose != nil else { return false }
        switch closeButtonVisibility {
        case .always:
            return true
        case .selectedOrHovered:
            return isSelected || isHovered
        }
    }

    private var surfaceStyle: AppSurfaceStyle {
        if isSelected {
            return .listRowSelected
        }
        if isHovered {
            return .listRowHover
        }
        return .listRow
    }
}

private struct OptionalAccessibilityAction: ViewModifier {
    let name: Text
    let action: (() -> Void)?

    @ViewBuilder
    func body(content: Content) -> some View {
        if let action {
            content.accessibilityAction(named: name, action)
        } else {
            content
        }
    }
}

#Preview {
    VStack(alignment: .leading, spacing: 8) {
        AppTabItem(title: "query.sql", systemImage: "doc.text", isSelected: true, onSelect: {}, onClose: {})
        AppTabItem(title: "SELECT * FROM users", isSelected: false, isDirty: true, onSelect: {}, onClose: {})
        AppTabItem(title: "Running query…", isSelected: false, isBusy: true, onSelect: {})
        AppTabItem(
            title: "#1 SELECT * FROM orders",
            systemImage: "checkmark.circle.fill",
            systemImageTint: .green,
            isSelected: false,
            trailingText: "12 ms",
            onSelect: {}
        )
    }
    .padding()
    .frame(width: 320)
    .background(Color.gray.opacity(0.15))
}
