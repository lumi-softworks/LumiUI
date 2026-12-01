import SwiftUI

/// 模态面板（sheet / 弹窗）的紧凑页头：可选图标 + 标题 + 可选副标题 + 尾部操作。
///
/// 用于替代各 App 中重复手写的
/// `HStack { Image; Text(.appBodyEmphasized); Spacer(); 关闭按钮 }`，
/// 统一高度、横向内边距与语义色。
///
/// ```swift
/// AppSheetHeader("Export Data", systemImage: "square.and.arrow.up", height: 48, horizontalPadding: 16) {
///     AppButton("Close", style: .ghost, size: .small) { dismiss() }
/// }
/// ```
public struct AppSheetHeader<Trailing: View>: View {
    @LumiTheme private var theme

    let title: Text
    let systemImage: String?
    let subtitle: Text?
    let height: CGFloat
    let horizontalPadding: CGFloat
    let trailing: Trailing

    public init(
        _ title: LocalizedStringKey,
        systemImage: String? = nil,
        subtitle: LocalizedStringKey? = nil,
        height: CGFloat = 44,
        horizontalPadding: CGFloat = 12,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.title = Text(title)
        self.systemImage = systemImage
        self.subtitle = subtitle.map { Text($0) }
        self.height = height
        self.horizontalPadding = horizontalPadding
        self.trailing = trailing()
    }

    public init(
        _ title: String,
        systemImage: String? = nil,
        subtitle: String? = nil,
        height: CGFloat = 44,
        horizontalPadding: CGFloat = 12,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.title = Text(verbatim: title)
        self.systemImage = systemImage
        self.subtitle = subtitle.map { Text(verbatim: $0) }
        self.height = height
        self.horizontalPadding = horizontalPadding
        self.trailing = trailing()
    }

    public var body: some View {
        HStack(spacing: 8) {
            if let systemImage {
                Image(systemName: systemImage)
                    .foregroundStyle(theme.primary)
            }

            title
                .font(.appBodyEmphasized)
                .foregroundColor(theme.textPrimary)
                .lineLimit(1)

            if let subtitle {
                subtitle
                    .font(.appCaption)
                    .foregroundColor(theme.textSecondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 0)

            trailing
        }
        .padding(.horizontal, horizontalPadding)
        .frame(height: height)
    }
}

public extension AppSheetHeader where Trailing == EmptyView {
    init(
        _ title: LocalizedStringKey,
        systemImage: String? = nil,
        subtitle: LocalizedStringKey? = nil,
        height: CGFloat = 44,
        horizontalPadding: CGFloat = 12
    ) {
        self.init(
            title,
            systemImage: systemImage,
            subtitle: subtitle,
            height: height,
            horizontalPadding: horizontalPadding
        ) {
            EmptyView()
        }
    }

    init(
        _ title: String,
        systemImage: String? = nil,
        subtitle: String? = nil,
        height: CGFloat = 44,
        horizontalPadding: CGFloat = 12
    ) {
        self.init(
            title,
            systemImage: systemImage,
            subtitle: subtitle,
            height: height,
            horizontalPadding: horizontalPadding
        ) {
            EmptyView()
        }
    }
}

#Preview {
    VStack(spacing: 0) {
        AppSheetHeader(
            "New Table",
            systemImage: "tablecells.badge.ellipsis",
            height: 48,
            horizontalPadding: 16
        ) {
            AppButton("Close", style: .ghost, size: .small) {}
        }
        Divider()
        AppSheetHeader("Query History")
    }
    .padding()
    .frame(width: 480)
    .background(Color.gray.opacity(0.15))
}
