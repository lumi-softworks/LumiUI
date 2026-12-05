import SwiftUI

/// 模态弹层对悬停的抑制开关。
///
/// macOS 的 `onHover` 由 `NSTrackingArea` 按鼠标坐标派发，不感知 z 轴遮挡：
/// 同一个窗口里盖在上面的遮罩不会让下层视图的 tracking area 失效，所以模态
/// 弹层呈现时，被遮住的控件仍会收到 hover。把该环境值设为 `true`，所有经
/// `appHover` 注册的悬停回调都会被抑制。
private struct AppHoverSuppressedKey: EnvironmentKey {
    static let defaultValue = false
}

public extension EnvironmentValues {
    var appHoverSuppressed: Bool {
        get { self[AppHoverSuppressedKey.self] }
        set { self[AppHoverSuppressedKey.self] = newValue }
    }
}

/// `appHover` 的悬停状态机。
///
/// 把「指针进入/离开」与「抑制开关」的交互收敛成纯逻辑：抑制期间的指针
/// 位置会被记下，解除抑制时按真实位置恢复，避免关闭弹层后不移动鼠标就
/// 再也 hover 不上的问题。
struct AppHoverState {
    private(set) var isHovered = false
    private var pointerHover: Bool?

    /// 处理一次 onHover 回调；返回需要应用到 UI 的悬停状态（无变化时为 nil）。
    mutating func pointerChanged(_ hovering: Bool, suppressed: Bool) -> Bool? {
        if suppressed {
            pointerHover = hovering
            guard isHovered else { return nil }
            isHovered = false
            return false
        }
        pointerHover = nil
        guard hovering != isHovered else { return nil }
        isHovered = hovering
        return hovering
    }

    /// 处理抑制开关变化；返回需要应用到 UI 的悬停状态（无变化时为 nil）。
    mutating func suppressionChanged(_ suppressed: Bool) -> Bool? {
        if suppressed {
            pointerHover = isHovered
            guard isHovered else { return nil }
            isHovered = false
            return false
        }
        let restored = pointerHover ?? false
        pointerHover = nil
        guard restored != isHovered else { return nil }
        isHovered = restored
        return restored
    }
}

private struct AppHoverModifier: ViewModifier {
    @Environment(\.appHoverSuppressed) private var isSuppressed
    let perform: (Bool) -> Void
    @State private var state = AppHoverState()

    func body(content: Content) -> some View {
        content
            .onHover { hovering in
                report(state.pointerChanged(hovering, suppressed: isSuppressed))
            }
            .onChange(of: isSuppressed) { _, suppressed in
                report(state.suppressionChanged(suppressed))
            }
    }

    private func report(_ value: Bool?) {
        guard let value else { return }
        perform(value)
    }
}

public extension View {
    /// `onHover` 的模态安全版本。
    ///
    /// `appHoverSuppressed` 为 `true` 时不切换悬停态，并立即清除已激活的
    /// 悬停视觉；解除抑制后按指针真实位置恢复。
    func appHover(perform action: @escaping (Bool) -> Void) -> some View {
        modifier(AppHoverModifier(perform: action))
    }
}
