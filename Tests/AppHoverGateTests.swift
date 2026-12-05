import Foundation
import SwiftUI
import Testing
@testable import LumiUI

/// `appHover` 门控的回归测试。
///
/// macOS 的 hover 由 `NSTrackingArea` 按坐标派发，不感知遮挡；模态弹层呈现
/// 时必须由 `appHoverSuppressed` 显式关闭下层悬停，否则被遮住的控件仍会高亮。
@MainActor
@Suite("AppHoverGate")
struct AppHoverGateTests {

    @Test("默认不抑制悬停")
    func suppressionDefaultsToFalse() {
        #expect(EnvironmentValues().appHoverSuppressed == false)
    }

    @Test("未抑制时进入/离开按指针状态上报")
    func normalHoverFollowsPointer() {
        var state = AppHoverState()
        #expect(state.pointerChanged(true, suppressed: false) == true)
        #expect(state.isHovered)
        #expect(state.pointerChanged(true, suppressed: false) == nil)
        #expect(state.pointerChanged(false, suppressed: false) == false)
        #expect(!state.isHovered)
    }

    @Test("抑制期间不接受新的悬停")
    func suppressedIgnoresPointerEntry() {
        var state = AppHoverState()
        #expect(state.pointerChanged(true, suppressed: true) == nil)
        #expect(!state.isHovered)
    }

    @Test("抑制到来时立即清除已激活的悬停")
    func suppressionClearsActiveHover() {
        var state = AppHoverState()
        #expect(state.pointerChanged(true, suppressed: false) == true)
        #expect(state.suppressionChanged(true) == false)
        #expect(!state.isHovered)
    }

    @Test("解除抑制时按指针真实位置恢复悬停")
    func unsuppressionRestoresPointerPosition() {
        var state = AppHoverState()

        // 弹层出现时指针停在行内，抑制期间没有移动。
        #expect(state.pointerChanged(true, suppressed: false) == true)
        #expect(state.suppressionChanged(true) == false)
        #expect(state.suppressionChanged(false) == true)
        #expect(state.isHovered)

        // 抑制期间指针移出，解除后不应恢复悬停。
        var left = AppHoverState()
        #expect(left.pointerChanged(true, suppressed: false) == true)
        #expect(left.suppressionChanged(true) == false)
        #expect(left.pointerChanged(false, suppressed: true) == nil)
        #expect(left.suppressionChanged(false) == nil)
        #expect(!left.isHovered)

        // 抑制期间指针进入，解除后应恢复悬停。
        var entered = AppHoverState()
        #expect(entered.suppressionChanged(true) == nil)
        #expect(entered.pointerChanged(true, suppressed: true) == nil)
        #expect(entered.suppressionChanged(false) == true)
        #expect(entered.isHovered)
    }

    @Test("解除抑制不重复上报未变化的悬停状态")
    func unsuppressionSkipsUnchangedState() {
        var state = AppHoverState()
        #expect(state.suppressionChanged(true) == nil)
        #expect(state.suppressionChanged(false) == nil)
        #expect(!state.isHovered)
    }

    @Test("源码只允许 AppHover.swift 直接使用 onHover")
    func onlyTheGateUsesRawOnHover() throws {
        let packageRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let sources = packageRoot.appendingPathComponent("Sources", isDirectory: true)
        let allowed = sources
            .appendingPathComponent("Support/AppHover.swift")
            .standardizedFileURL

        let enumerator = FileManager.default.enumerator(
            at: sources,
            includingPropertiesForKeys: nil
        )
        var offenders: [String] = []
        while let file = enumerator?.nextObject() as? URL {
            guard file.pathExtension == "swift" else { continue }
            guard file.standardizedFileURL != allowed else { continue }
            let text = try String(contentsOf: file, encoding: .utf8)
            // `\b` 排除 `.onHoverChanged` 这类同前缀的无关标识符。
            if text.range(of: "\\.onHover\\b", options: .regularExpression) != nil {
                offenders.append(file.lastPathComponent)
            }
        }

        #expect(
            offenders.isEmpty,
            "这些源码绕过了 appHover 门控，模态弹层出现时 hover 会穿透：\(offenders)"
        )
    }
}
