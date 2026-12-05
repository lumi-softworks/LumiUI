import SwiftUI

public struct AppEmptyState: View {
    @LumiMotionPreferenceReader private var motionPreference
    @LumiTheme private var theme

    let icon: String
    let title: Text
    let description: Text?
    let actionTitle: Text?
    let action: (() -> Void)?
    let customAction: AnyView?
    let size: Size

    /// 空态密度：`regular` 用于内容区，`compact` 用于窄侧栏，`inline` 用于表单/表格内的一行占位。
    public enum Size {
        case regular
        case compact
        case inline
    }

    @State private var isHovering = false

    public init(
        icon: String,
        title: LocalizedStringKey,
        description: LocalizedStringKey? = nil,
        size: Size = .regular
    ) {
        self.icon = icon
        self.title = Text(title)
        self.description = description.map { Text($0) }
        self.actionTitle = nil
        self.action = nil
        self.customAction = nil
        self.size = size
    }

    public init(
        icon: String,
        title: String,
        description: String? = nil,
        size: Size = .regular
    ) {
        self.icon = icon
        self.title = Text(title)
        self.description = description.map(Text.init)
        self.actionTitle = nil
        self.action = nil
        self.customAction = nil
        self.size = size
    }

    public init(
        icon: String,
        title: LocalizedStringKey,
        description: LocalizedStringKey? = nil,
        actionTitle: LocalizedStringKey,
        action: @escaping () -> Void
    ) {
        self.icon = icon
        self.title = Text(title)
        self.description = description.map { Text($0) }
        self.actionTitle = Text(actionTitle)
        self.action = action
        self.customAction = nil
        self.size = .regular
    }

    public init(
        icon: String,
        title: String,
        description: String? = nil,
        actionTitle: String,
        action: @escaping () -> Void
    ) {
        self.icon = icon
        self.title = Text(title)
        self.description = description.map(Text.init)
        self.actionTitle = Text(actionTitle)
        self.action = action
        self.customAction = nil
        self.size = .regular
    }

    /// 自定义动作区：按钮样式、图标与无障碍标识由调用方决定。
    public init<Action: View>(
        icon: String,
        title: LocalizedStringKey,
        description: LocalizedStringKey? = nil,
        size: Size = .regular,
        @ViewBuilder action: () -> Action
    ) {
        self.icon = icon
        self.title = Text(title)
        self.description = description.map { Text($0) }
        self.actionTitle = nil
        self.action = nil
        self.customAction = AnyView(action())
        self.size = size
    }

    /// 自定义动作区：按钮样式、图标与无障碍标识由调用方决定。
    public init<Action: View>(
        icon: String,
        title: String,
        description: String? = nil,
        size: Size = .regular,
        @ViewBuilder action: () -> Action
    ) {
        self.icon = icon
        self.title = Text(title)
        self.description = description.map(Text.init)
        self.actionTitle = nil
        self.action = nil
        self.customAction = AnyView(action())
        self.size = size
    }

    public var body: some View {
        VStack(spacing: spacing) {
            if size != .inline {
                Image(systemName: icon)
                    .font(.system(size: iconSize))
                    .foregroundColor(iconColor)
                    .scaleEffect(isHovering && showsHoverAnimation && motionPreference.allowsMotion ? AppUI.Motion.hoverScale : 1.0)
                    .animation(AppUI.Motion.enabled(AppUI.Motion.hover, preference: motionPreference), value: isHovering)
                    .appHover { hovering in
                        guard showsHoverAnimation else { return }
                        AppUI.Motion.animate(AppUI.Motion.enabled(AppUI.Motion.hover, preference: motionPreference)) {
                            isHovering = hovering
                        }
                    }
            }

            title
                .font(titleFont)
                .foregroundColor(titleColor)

            if let description {
                description
                    .font(descriptionFont)
                    .foregroundColor(descriptionColor)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: descriptionMaxWidth)
            }

            if let customAction {
                customAction
                    .padding(.top, AppUI.Spacing.xs)
            } else if let actionTitle, let action {
                AppButton(actionTitle, style: .secondary, size: .small, action: action)
                    .padding(.top, AppUI.Spacing.xs)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: size == .regular ? CGFloat.infinity : nil)
        .padding(contentPadding)
    }

    var spacing: CGFloat {
        switch size {
        case .regular: AppUI.Spacing.md
        case .compact: 8
        case .inline: 2
        }
    }

    var iconSize: CGFloat {
        switch size {
        case .regular: 48
        case .compact: 22
        case .inline: 0
        }
    }

    private var iconColor: Color {
        switch size {
        case .regular:
            theme.textSecondary.opacity(0.6)
        case .compact, .inline:
            theme.textTertiary
        }
    }

    private var titleFont: Font {
        switch size {
        case .regular: AppUI.Typography.bodyEmphasized
        case .compact: AppTypography.micro
        case .inline: AppTypography.caption
        }
    }

    private var titleColor: Color {
        size == .regular ? theme.textSecondary : theme.textTertiary
    }

    private var descriptionFont: Font {
        switch size {
        case .regular: AppUI.Typography.caption1
        case .compact, .inline: AppTypography.caption
        }
    }

    private var descriptionColor: Color {
        theme.textTertiary
    }

    private var descriptionMaxWidth: CGFloat? {
        size == .compact ? 220 : nil
    }

    var contentPadding: EdgeInsets {
        switch size {
        case .regular:
            EdgeInsets(top: AppUI.Spacing.xl, leading: AppUI.Spacing.xl, bottom: AppUI.Spacing.xl, trailing: AppUI.Spacing.xl)
        case .compact:
            EdgeInsets(top: 20, leading: 12, bottom: 20, trailing: 12)
        case .inline:
            EdgeInsets(top: 4, leading: 4, bottom: 4, trailing: 4)
        }
    }

    private var showsHoverAnimation: Bool {
        size == .regular
    }
}

#Preview {
    VStack(spacing: 16) {
        AppEmptyState(
            icon: "doc.text.magnifyingglass",
            title: LumiUILocalization.string("No Results"),
            description: "Try adjusting your search terms"
        )
        .frame(height: 200)
    }
    .frame(width: 300)
    .background(Color.gray.opacity(0.15))
}

#Preview("With Action") {
    AppEmptyState(
        icon: "tray",
        title: LumiUILocalization.string("Nothing Here Yet"),
        description: "Create your first item to get started",
        actionTitle: "Get Started",
        action: {}
    )
    .frame(width: 300, height: 250)
    .background(Color.gray.opacity(0.15))
}
