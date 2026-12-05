import SwiftUI

/// 图标式菜单按钮：外观与 ``AppIconButton`` 完全一致，点击弹出 ``Menu``。
///
/// `Menu` 不能直接包进 `AppIconButton`：borderless 菜单样式会把标签压成图标原始尺寸，
/// 26×26 的按钮会被压成 20×14。这里改用 `.menuStyle(.button)` + `.buttonStyle(.plain)`
/// 保留标签尺寸，并复用 `AppIconButtonMetrics` 让外壳、悬停与按压态不出偏差。
///
/// ```swift
/// AppIconMenuButton(systemImage: "gearshape", label: "Settings") {
///     Button("Preferences…") {}
///     Divider()
///     Button("Quit") {}
/// }
/// ```
public struct AppIconMenuButton<Content: View>: View {
    @LumiTheme private var theme
    @LumiMotionPreferenceReader private var motionPreference

    let systemImage: String
    let label: String?
    let size: AppIconButton.Size
    let isActive: Bool
    let content: () -> Content

    @State private var isHovered = false

    public init(
        systemImage: String,
        label: String? = nil,
        size: AppIconButton.Size = .compact,
        isActive: Bool = false,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.systemImage = systemImage
        self.label = label
        self.size = size
        self.isActive = isActive
        self.content = content
    }

    public var body: some View {
        Menu {
            content()
        } label: {
            HStack(spacing: 4) {
                Image(systemName: systemImage)
                    .font(AppIconButtonMetrics.iconFont(size: size))
                    .frame(width: 14, height: 14)
                if let label {
                    Text(label)
                        .font(AppIconButtonMetrics.labelFont(size: size))
                }
            }
            .foregroundStyle(theme.textSecondary.opacity(0.8))
            .padding(AppIconButtonMetrics.contentPadding(size: size))
            .background(
                RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                    .fill(
                        AppIconButtonMetrics.backgroundColor(
                            theme: theme,
                            isActive: isActive,
                            isHovered: isHovered
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                    .stroke(
                        AppIconButtonMetrics.borderColor(
                            theme: theme,
                            isActive: isActive,
                            isHovered: isHovered
                        ),
                        lineWidth: 1
                    )
            )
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
        .modifier(OptionalHelp(text: label))
    }
}

struct OptionalHelp: ViewModifier {
    let text: String?

    @ViewBuilder
    func body(content: Content) -> some View {
        if let text {
            content.help(text)
        } else {
            content
        }
    }
}

#Preview {
    AppIconMenuButton(systemImage: "ellipsis.circle", label: "More") {
        Button("Duplicate") {}
        Button("Delete", role: .destructive) {}
    }
    .padding()
    .background(Color.gray.opacity(0.15))
}
