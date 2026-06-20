import SwiftUI
import Combine

// MARK: - App-wide preferences & onboarding selections (EnvironmentObject)

struct AppPrefs: Codable {
    var themeModeRaw: String = ThemeMode.system.rawValue
    var unitsRaw: String = Units.metric.rawValue
    var currency: String = "$"
    var defaultFenceTypeRaw: String = FenceType.privacyPanel.rawValue
    var defaultSpacingPrefRaw: String = SpacingPref.standard.rawValue
    var reservePercent: Double = 10
    var notificationsEnabled: Bool = false
    var reminderStyle: String = "Quick Setup"

    // Onboarding picks carried into the first run
    var postMaterialRaw: String = PostMaterial.wood.rawValue
    var panelMaterialRaw: String = PanelMaterial.timber.rawValue
}

final class AppState: ObservableObject {

    @Published var prefs: AppPrefs { didSet { persist() } }

    init() {
        self.prefs = Persistence.load(AppPrefs.self, key: StoreKeys.appState) ?? AppPrefs()
    }

    private func persist() {
        Persistence.save(prefs, key: StoreKeys.appState)
    }

    // Convenience typed accessors

    var themeMode: ThemeMode {
        get { ThemeMode(rawValue: prefs.themeModeRaw) ?? .system }
        set { prefs.themeModeRaw = newValue.rawValue }
    }

    var units: Units {
        get { Units(rawValue: prefs.unitsRaw) ?? .metric }
        set { prefs.unitsRaw = newValue.rawValue }
    }

    var defaultFenceType: FenceType {
        get { FenceType(rawValue: prefs.defaultFenceTypeRaw) ?? .privacyPanel }
        set { prefs.defaultFenceTypeRaw = newValue.rawValue }
    }

    var defaultSpacingPref: SpacingPref {
        get { SpacingPref(rawValue: prefs.defaultSpacingPrefRaw) ?? .standard }
        set { prefs.defaultSpacingPrefRaw = newValue.rawValue }
    }

    var postMaterial: PostMaterial {
        get { PostMaterial(rawValue: prefs.postMaterialRaw) ?? .wood }
        set { prefs.postMaterialRaw = newValue.rawValue }
    }

    var panelMaterial: PanelMaterial {
        get { PanelMaterial(rawValue: prefs.panelMaterialRaw) ?? .timber }
        set { prefs.panelMaterialRaw = newValue.rawValue }
    }

    var colorScheme: ColorScheme? { themeMode.colorScheme }
}
