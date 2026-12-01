import SwiftUI

/// 表单字段下方的内联错误提示：小号 error 图标 + 说明文字。
///
/// 与 ``AppErrorBanner`` 的分工：横幅用于区域级错误，本组件贴合单个输入字段，
/// 不占用完整一行高度，也不带底色。
public struct AppFieldError: View {
    @LumiTheme private var theme

    let message: Text

    public init(_ message: LocalizedStringKey) {
        self.message = Text(message)
    }

    public init(_ message: String) {
        self.message = Text(verbatim: message)
    }

    public var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Image(systemName: "exclamationmark.circle.fill")
                .font(.system(size: 10, weight: .semibold))
            message
                .font(.appCaption)
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(theme.error)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    AppFieldError("Column name cannot be empty")
        .padding()
}
