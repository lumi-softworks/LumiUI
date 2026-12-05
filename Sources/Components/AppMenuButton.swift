import SwiftUI

/// 文本/图标式下拉菜单按钮：图标 + 标题 + 可选 chevron，点击弹出 ``Menu``。
///
/// 与 ``AppIconMenuButton`` 的分工：本组件用于带文字的胶囊/无边框菜单
/// （库切换、导出方式、筛选保留期等），前者用于工具栏纯图标菜单。
///
/// ```swift
/// AppMenuButton("orders", systemImage: "cylinder") {
///     ForEach(databases) { db in
///         Button(db.name) { select(db) }
///     }
/// }
/// ```
public struct AppMenuButton<Content: View>: View {
    @LumiTheme private var theme
    @LumiMotionPreferenceReader private var motionPreference

    /// 胶囊（带描边）或无边框（仅悬停底色）外观。
    public enum Style {
        case pill
        case borderless
    }

    let title: String?
    let systemImage: String?
    let showsChevron: Bool
    let style: Style
    let help: String?
    let content: () -> Content

    @State private var isHovered = false

    public init(
        _ title: String? = nil,
        systemImage: String? = nil,
        showsChevron: Bool = true,
        style: Style = .pill,
        help: String? = nil,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.title = title
        self.systemImage = systemImage
        self.showsChevron = showsChevron
        self.style = style
        self.help = help
        self.content = content
    }

    public var body: some View {
        Menu {
            content()
        } label: {
            label
                .contentShape(Rectangle())
                .scaleEffect(isHovered && motionPreference.allowsMotion ? AppUI.Motion.hoverScale : 1.0)
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .fixedSize()
        .appHover { hovering in
            AppUI.Motion.animate(AppUI.Motion.enabled(AppUI.Motion.hover, preference: motionPreference)) {
                isHovered = hovering
            }
        }
        .modifier(OptionalHelp(text: help))
    }

    private var labelContent: some View {
        HStack(spacing: 5) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.system(size: 11))
            }
            if let title {
                Text(title)
                    .font(.appCaption)
                    .lineLimit(1)
            }
            if showsChevron {
                Image(systemName: "chevron.down")
                    .font(.system(size: 8, weight: .semibold))
                    .foregroundStyle(theme.textTertiary)
            }
        }
        .foregroundStyle(theme.textSecondary)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private var label: some View {
        switch style {
        case .pill:
            labelContent.appSurface(
                style: isHovered ? .listRowHover : .subtle,
                cornerRadius: 6,
                borderColor: theme.appSubtleBorder
            )
        case .borderless:
            if isHovered {
                labelContent.appSurface(style: .listRowHover, cornerRadius: 6)
            } else {
                labelContent
            }
        }
    }
}

#Preview {
    HStack(spacing: 12) {
        AppMenuButton("orders", systemImage: "cylinder") {
            Button("orders") {}
            Button("analytics") {}
        }
        AppMenuButton("All", showsChevron: false) {
            Button("All") {}
        }
        AppMenuButton(systemImage: "ellipsis") {
            Button("Duplicate") {}
        }
    }
    .padding()
    .background(Color.gray.opacity(0.15))
}
