import SwiftUI

/// 多态状态横幅：loading / success / warning / error / info。
///
/// 覆盖 `AppErrorBanner`（仅 error + retry）之外的状态场景
/// （Cisum 贡献）。
public struct AppStatusBanner: View {
    public enum Kind {
        case loading
        case success
        case warning
        case error
        case info
    }

    let kind: Kind
    let title: Text
    let message: Text?

    public init(kind: Kind, title: LocalizedStringKey, message: LocalizedStringKey? = nil) {
        self.kind = kind
        self.title = Text(title)
        self.message = message.map { Text($0) }
    }

    public init(kind: Kind, title: String, message: String? = nil) {
        self.kind = kind
        self.title = Text(title)
        self.message = message.map(Text.init)
    }

    public var body: some View {
        AppActionBanner(kind: kind, title: title, message: message, actions: EmptyView())
    }
}

#Preview {
    VStack(spacing: 12) {
        AppStatusBanner(kind: .info, title: "Info", message: "A gentle notice")
        AppStatusBanner(kind: .success, title: "Done", message: "Everything worked")
        AppStatusBanner(kind: .warning, title: "Heads up", message: "Something needs attention")
        AppStatusBanner(kind: .error, title: "Failed", message: "Something went wrong")
        AppStatusBanner(kind: .loading, title: "Working…", message: "Please wait")
    }
    .padding()
    .frame(width: 320)
}
