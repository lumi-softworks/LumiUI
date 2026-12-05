import SwiftUI

public struct AppIconButton: View {
    @LumiTheme private var theme
    @LumiMotionPreferenceReader private var motionPreference
    @State private var isHovered = false

    public enum Size {
        case compact
        case regular
    }

    let systemImage: String
    let label: String?
    let tint: Color?
    let size: Size
    let isActive: Bool
    let action: () -> Void

    public init(
        systemImage: String,
        label: String? = nil,
        tint: Color? = nil,
        size: Size = .compact,
        isActive: Bool = false,
        action: @escaping () -> Void
    ) {
        self.systemImage = systemImage
        self.label = label
        self.tint = tint
        self.size = size
        self.isActive = isActive
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: systemImage)
                    .font(iconFont)
                    .frame(width: 14, height: 14)
                if let label {
                    Text(label)
                        .font(labelFont)
                }
            }
            .foregroundStyle(tint ?? theme.textSecondary.opacity(0.8))
            .padding(resolvedContentPadding)
            .background(
                RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                    .fill(backgroundColor)
            )
            .overlay(
                RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                    .stroke(borderColor, lineWidth: 1)
            )
            .contentShape(Rectangle())
            .scaleEffect(isHovered && motionPreference.allowsMotion ? AppUI.Motion.hoverScale : 1.0)
        }
        .buttonStyle(.plain)
        .appHover { hovering in
            AppUI.Motion.animate(AppUI.Motion.enabled(AppUI.Motion.hover, preference: motionPreference)) {
                isHovered = hovering
            }
        }
    }

    private var backgroundColor: Color {
        AppIconButtonMetrics.backgroundColor(theme: theme, isActive: isActive, isHovered: isHovered)
    }

    private var borderColor: Color {
        AppIconButtonMetrics.borderColor(theme: theme, isActive: isActive, isHovered: isHovered)
    }

    private var iconFont: Font {
        AppIconButtonMetrics.iconFont(size: size)
    }

    private var labelFont: Font {
        AppIconButtonMetrics.labelFont(size: size)
    }

    var resolvedContentPadding: CGFloat {
        AppIconButtonMetrics.contentPadding(size: size)
    }
}

/// `AppIconButton` 与其菜单变体共用的度量，保证两者外观逐像素一致。
enum AppIconButtonMetrics {
    static func backgroundColor(theme: any LumiUITheme, isActive: Bool, isHovered: Bool) -> Color {
        if isActive {
            theme.textSecondary.opacity(0.16)
        } else if isHovered {
            theme.textSecondary.opacity(0.12)
        } else {
            theme.textSecondary.opacity(0.08)
        }
    }

    static func borderColor(theme: any LumiUITheme, isActive: Bool, isHovered: Bool) -> Color {
        if isActive {
            theme.textSecondary.opacity(0.22)
        } else if isHovered {
            theme.textSecondary.opacity(0.14)
        } else {
            .clear
        }
    }

    static func iconFont(size: AppIconButton.Size) -> Font {
        switch size {
        case .compact:
            .system(size: 10, weight: .medium)
        case .regular:
            .system(size: 11, weight: .semibold)
        }
    }

    static func labelFont(size: AppIconButton.Size) -> Font {
        switch size {
        case .compact:
            .system(size: 11, weight: .medium)
        case .regular:
            .system(size: 12, weight: .semibold)
        }
    }

    static func contentPadding(size: AppIconButton.Size) -> CGFloat {
        switch size {
        case .compact:
            6
        case .regular:
            8
        }
    }
}

#Preview {
    VStack(spacing: 12) {
        HStack(spacing: 8) {
            AppIconButton(systemImage: "gearshape") {}
            AppIconButton(systemImage: "plus", label: LumiUILocalization.string("Add")) {}
            AppIconButton(systemImage: "trash", tint: .red) {}
        }
        HStack(spacing: 8) {
            AppIconButton(systemImage: "star.fill", size: .regular, isActive: true) {}
            AppIconButton(systemImage: "heart", tint: .pink, size: .regular) {}
        }
    }
    .padding()
    .frame(width: 300)
    .background(Color.gray.opacity(0.15))
}
