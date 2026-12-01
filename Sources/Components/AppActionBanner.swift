import SwiftUI

/// 带自定义动作区的状态横幅：视觉与 ``AppStatusBanner`` 一致，尾部可放任意按钮组合。
///
/// 用于「提示 + 多个操作」场景（如未保存改动的 Reload / Save As / Keep Editing），
/// 弥补 `AppStatusBanner` 无动作插槽、`AppErrorBanner` 仅支持单个 retry 的空白。
public struct AppActionBanner<Actions: View>: View {
    @LumiTheme private var theme

    let kind: AppStatusBanner.Kind
    let title: Text
    let message: Text?
    let actions: Actions

    public init(
        kind: AppStatusBanner.Kind,
        title: LocalizedStringKey,
        message: LocalizedStringKey? = nil,
        @ViewBuilder actions: () -> Actions
    ) {
        self.kind = kind
        self.title = Text(title)
        self.message = message.map { Text($0) }
        self.actions = actions()
    }

    public init(
        kind: AppStatusBanner.Kind,
        title: String,
        message: String? = nil,
        @ViewBuilder actions: () -> Actions
    ) {
        self.kind = kind
        self.title = Text(verbatim: title)
        self.message = message.map { Text(verbatim: $0) }
        self.actions = actions()
    }

    init(kind: AppStatusBanner.Kind, title: Text, message: Text?, actions: Actions) {
        self.kind = kind
        self.title = title
        self.message = message
        self.actions = actions
    }

    public var body: some View {
        HStack(spacing: 12) {
            if kind == .loading {
                ProgressView()
                    .scaleEffect(0.9)
            } else {
                Image(systemName: kind.icon)
                    .font(.title3)
                    .foregroundColor(kind.tint(theme: theme))
            }

            VStack(alignment: .leading, spacing: 4) {
                title
                    .font(AppUI.Typography.bodyEmphasized)
                    .foregroundColor(theme.textPrimary)
                if let message {
                    message
                        .font(AppUI.Typography.caption1)
                        .foregroundColor(theme.textSecondary)
                }
            }

            Spacer(minLength: 8)

            actions
        }
        .padding(AppUI.Spacing.md)
        .appSurface(
            style: .custom(theme.elevatedSurface.opacity(0.86)),
            cornerRadius: 8,
            borderColor: kind.tint(theme: theme).opacity(0.18),
            lineWidth: 1
        )
    }
}

extension AppStatusBanner.Kind {
    var icon: String {
        switch self {
        case .loading: "progress.indicator"
        case .success: "checkmark.circle.fill"
        case .warning: "exclamationmark.triangle.fill"
        case .error: "xmark.octagon.fill"
        case .info: "info.circle.fill"
        }
    }

    func tint(theme: any LumiUITheme) -> Color {
        switch self {
        case .loading, .info: theme.info
        case .success: theme.success
        case .warning: theme.warning
        case .error: theme.error
        }
    }
}

#Preview {
    AppActionBanner(kind: .warning, title: "Unsaved Changes", message: "Reloading discards local edits.") {
        HStack(spacing: 8) {
            AppButton("Reload", style: .secondary, size: .small) {}
            AppButton("Save As…", style: .primary, size: .small) {}
        }
    }
    .padding()
    .frame(width: 520)
}
