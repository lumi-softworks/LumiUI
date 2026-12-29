import Foundation
import Testing
@testable import LumiUI

@MainActor
struct FileIconThemeRegistryTests {
    private func makeDefaults() -> (UserDefaults, String) {
        let suite = "FileIconThemeRegistryTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        return (defaults, suite)
    }

    private func cleanUp(_ defaults: UserDefaults, suite: String) {
        defaults.removePersistentDomain(forName: suite)
    }

    private func makeContributor(id: String, iconName: String) -> LumiRuleBasedFileIconThemeContributor {
        LumiRuleBasedFileIconThemeContributor(
            id: id,
            displayName: id,
            extensionIcons: ["swift": .assetImage(name: iconName, bundle: nil)],
            defaultFile: .assetImage(name: "\(iconName)-default", bundle: nil),
            defaultFolder: LumiFolderFileIcon(
                collapsed: .assetImage(name: "\(iconName)-folder", bundle: nil),
                expanded: .assetImage(name: "\(iconName)-folder-open", bundle: nil)
            )
        )
    }

    private func fileContext(extension ext: String = "swift", isDirectory: Bool = false, expanded: Bool = false) -> LumiFileIconContext {
        LumiFileIconContext(
            url: URL(fileURLWithPath: "/tmp/item.\(ext)", isDirectory: isDirectory),
            fileName: "item.\(ext)",
            fileExtension: ext,
            isDirectory: isDirectory,
            isExpanded: expanded,
            projectRootPath: "/tmp"
        )
    }

    @Test
    func startsWithBuiltInDefaultAvailable() {
        let (defaults, suite) = makeDefaults()
        defer { cleanUp(defaults, suite: suite) }

        let registry = LumiFileIconThemeRegistry(userDefaults: defaults, storageKey: "icons")
        #expect(registry.themes.map(\.id) == [LumiFileIconThemeRegistry.defaultThemeID])
        #expect(registry.selectedThemeID == LumiFileIconThemeRegistry.defaultThemeID)
        #expect(registry.selectedTheme.id == LumiFileIconThemeRegistry.defaultThemeID)
        #expect(!registry.hasExplicitSelection)
    }

    @Test
    func explicitSelectionPersistsAcrossInstances() {
        let (defaults, suite) = makeDefaults()
        defer { cleanUp(defaults, suite: suite) }

        let first = LumiFileIconThemeRegistry(userDefaults: defaults, storageKey: "icons")
        first.register(makeContributor(id: "material", iconName: "swift-color"), autoSelectIfUnchosen: true)
        #expect(first.selectedThemeID == "material")
        #expect(!first.hasExplicitSelection)

        first.register(makeContributor(id: "other", iconName: "swift-other"), autoSelectIfUnchosen: true)
        #expect(first.selectedThemeID == "material", "Auto-selection must not override an already chosen plugin icon theme")

        first.select(themeID: "other")
        #expect(first.selectedThemeID == "other")
        #expect(first.hasExplicitSelection)

        let reloaded = LumiFileIconThemeRegistry(userDefaults: defaults, storageKey: "icons")
        #expect(reloaded.selectedThemeID == "other")
        #expect(reloaded.hasExplicitSelection)
        reloaded.register(makeContributor(id: "material", iconName: "swift-color"), autoSelectIfUnchosen: true)
        #expect(reloaded.selectedThemeID == "other", "Explicit user selection survives plugin re-registration")
    }

    @Test
    func selectedPluginUnregisterFallsBackToDefault() {
        let (defaults, suite) = makeDefaults()
        defer { cleanUp(defaults, suite: suite) }

        let registry = LumiFileIconThemeRegistry(userDefaults: defaults, storageKey: "icons")
        registry.register(makeContributor(id: "material", iconName: "swift-color"), autoSelectIfUnchosen: true)
        #expect(registry.selectedThemeID == "material")

        registry.unregister(themeID: "material")
        #expect(registry.selectedThemeID == LumiFileIconThemeRegistry.defaultThemeID)
        #expect(registry.themes.count == 1)
        #expect(!registry.hasExplicitSelection)

        registry.register(makeContributor(id: "material", iconName: "swift-color"), autoSelectIfUnchosen: true)
        #expect(registry.selectedThemeID == "material", "Re-enabling auto-select plugin restores selection when user has not explicitly chosen another")
    }

    @Test
    func iconFallsBackToThemeDefaultFileAndFolderIcons() {
        let (defaults, suite) = makeDefaults()
        defer { cleanUp(defaults, suite: suite) }

        let registry = LumiFileIconThemeRegistry(userDefaults: defaults, storageKey: "icons")
        registry.register(makeContributor(id: "material", iconName: "swift-color"))
        registry.select(themeID: "material")

        if case .assetImage(let name, _) = registry.icon(for: fileContext(extension: "swift")) {
            #expect(name == "swift-color")
        } else {
            Issue.record("Expected asset icon for mapped extension")
        }

        if case .assetImage(let name, _) = registry.icon(for: fileContext(extension: "xyz")) {
            #expect(name == "swift-color-default")
        } else {
            Issue.record("Expected default file icon fallback")
        }

        if case .assetImage(let name, _) = registry.icon(for: fileContext(isDirectory: true, expanded: false)) {
            #expect(name == "swift-color-folder")
        } else {
            Issue.record("Expected collapsed folder default icon fallback")
        }

        if case .assetImage(let name, _) = registry.icon(for: fileContext(isDirectory: true, expanded: true)) {
            #expect(name == "swift-color-folder-open")
        } else {
            Issue.record("Expected expanded folder default icon fallback")
        }
    }

    @Test
    func reregisteringSameIDReplacesInPlaceAndBuiltInCannotBeOverridden() {
        let (defaults, suite) = makeDefaults()
        defer { cleanUp(defaults, suite: suite) }

        let registry = LumiFileIconThemeRegistry(userDefaults: defaults, storageKey: "icons")
        registry.register(makeContributor(id: "material", iconName: "v1"))
        registry.register(makeContributor(id: "other", iconName: "other"))
        registry.register(makeContributor(id: "material", iconName: "v2"))

        #expect(registry.themes.map(\.id) == [LumiFileIconThemeRegistry.defaultThemeID, "material", "other"])
        registry.select(themeID: "material")
        if case .assetImage(let name, _) = registry.icon(for: fileContext(extension: "swift")) {
            #expect(name == "v2")
        } else {
            Issue.record("Expected replaced icon")
        }

        registry.register(LumiRuleBasedFileIconThemeContributor(
            id: LumiFileIconThemeRegistry.defaultThemeID,
            displayName: "Fake",
            extensionIcons: ["swift": .assetImage(name: "hijack", bundle: nil)]
        ))
        #expect(registry.themes.map(\.id) == [LumiFileIconThemeRegistry.defaultThemeID, "material", "other"])
    }
}
