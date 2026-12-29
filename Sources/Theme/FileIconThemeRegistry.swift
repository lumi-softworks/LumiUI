import Combine
import Foundation

@MainActor
public final class LumiFileIconThemeRegistry: ObservableObject {
    public static let shared = LumiFileIconThemeRegistry()

    public static let defaultThemeID = "lumi-default-file-icons"
    public static let defaultStorageKey = "com.coffic.lumi.fileIconThemeID"

    @Published public private(set) var themes: [any LumiFileIconThemeContributor]
    @Published public private(set) var selectedThemeID: String
    @Published public private(set) var hasExplicitSelection: Bool

    private let userDefaults: UserDefaults
    private let storageKey: String
    private let explicitSelectionKey: String
    private let defaultContributor: LumiDefaultFileIconThemeContributor

    public init(
        userDefaults: UserDefaults = .standard,
        storageKey: String = LumiFileIconThemeRegistry.defaultStorageKey
    ) {
        self.userDefaults = userDefaults
        self.storageKey = storageKey
        self.explicitSelectionKey = storageKey + ".explicit"
        let builtIn = LumiDefaultFileIconThemeContributor(id: Self.defaultThemeID)
        self.defaultContributor = builtIn
        self.themes = [builtIn]

        if let savedID = userDefaults.string(forKey: storageKey) {
            self.selectedThemeID = savedID
        } else {
            self.selectedThemeID = builtIn.id
        }
        self.hasExplicitSelection = userDefaults.bool(forKey: explicitSelectionKey)
    }

    public var selectedTheme: any LumiFileIconThemeContributor {
        themes.first { $0.id == selectedThemeID } ?? defaultContributor
    }

    public func register(
        _ contributor: any LumiFileIconThemeContributor,
        autoSelectIfUnchosen: Bool = false
    ) {
        guard contributor.id != Self.defaultThemeID else { return }

        if let index = themes.firstIndex(where: { $0.id == contributor.id }) {
            themes[index] = contributor
        } else {
            themes.append(contributor)
        }

        if autoSelectIfUnchosen && !hasExplicitSelection && selectedThemeID == defaultContributor.id {
            selectedThemeID = contributor.id
            persistSelection()
        }
    }

    public func unregister(themeID: String) {
        guard themeID != Self.defaultThemeID else { return }
        let wasSelected = selectedThemeID == themeID
        themes.removeAll { $0.id == themeID }
        if wasSelected || !themes.contains(where: { $0.id == selectedThemeID }) {
            selectedThemeID = defaultContributor.id
            hasExplicitSelection = false
            persistSelection()
        }
    }

    public func select(themeID: String) {
        guard themes.contains(where: { $0.id == themeID }) else { return }
        selectedThemeID = themeID
        hasExplicitSelection = true
        persistSelection()
    }

    public func icon(for context: LumiFileIconContext) -> LumiFileIcon {
        let theme = selectedTheme
        if let icon = theme.icon(for: context) {
            return icon
        }
        return context.isDirectory
            ? theme.defaultFolderIcon(isExpanded: context.isExpanded)
            : theme.defaultFileIcon()
    }

    private func persistSelection() {
        userDefaults.set(selectedThemeID, forKey: storageKey)
        userDefaults.set(hasExplicitSelection, forKey: explicitSelectionKey)
    }
}
