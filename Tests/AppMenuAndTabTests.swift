import SwiftUI
import Testing
@testable import LumiUI

struct AppMenuAndTabTests {
    @Test
    @MainActor
    func iconMenuButtonDefaultsAndSharesMetrics() {
        let button = AppIconMenuButton(systemImage: "gearshape", label: "Settings") {
            EmptyView()
        }

        #expect(button.label == "Settings")
        #expect(button.size == .compact)
        #expect(AppIconButtonMetrics.contentPadding(size: .compact) == 6)
        #expect(AppIconButtonMetrics.contentPadding(size: .regular) == 8)
    }

    @Test
    @MainActor
    func menuButtonDefaults() {
        let button = AppMenuButton("All") {
            EmptyView()
        }

        #expect(button.title == "All")
        #expect(button.style == .pill)
        #expect(button.showsChevron)
    }

    @Test
    @MainActor
    func tabItemCloseButtonVisibility() {
        let withoutClose = AppTabItem(title: "A", isSelected: false, onSelect: {})
        #expect(!withoutClose.showsCloseButton)

        let hoverRevealed = AppTabItem(
            title: "B",
            isSelected: false,
            closeButtonVisibility: .selectedOrHovered,
            onSelect: {},
            onClose: {}
        )
        #expect(!hoverRevealed.showsCloseButton)

        let selected = AppTabItem(
            title: "C",
            isSelected: true,
            closeButtonVisibility: .selectedOrHovered,
            onSelect: {},
            onClose: {}
        )
        #expect(selected.showsCloseButton)

        let alwaysShown = AppTabItem(title: "D", isSelected: false, onSelect: {}, onClose: {})
        #expect(alwaysShown.showsCloseButton)
    }

    @Test
    @MainActor
    func bannerKindIconsStayStable() {
        #expect(AppStatusBanner.Kind.success.icon == "checkmark.circle.fill")
        #expect(AppStatusBanner.Kind.error.icon == "xmark.octagon.fill")
        #expect(AppStatusBanner.Kind.loading.icon == "progress.indicator")
    }
}
