import Foundation

/// Which hosted Link deployment to open.
public enum LinkEnvironment: String, Sendable, Equatable {
    case dev
    case prod
    case sbx
}

/// Link's colour theme. `system` uses the Link theme you configured and falls
/// back to the device appearance when none is set.
public enum LinkTheme: String, Sendable, Equatable {
    case light
    case dark
    case system
}

/// Optional Link settings. Every field is optional; the defaults open prod on
/// Link's configured start screen and theme, falling back to the device
/// appearance.
public struct LinkOptions: Sendable, Equatable {
    /// Which Link deployment to open. Defaults to `prod`.
    public var environment: LinkEnvironment
    /// UI language as a locale code (e.g. `"es"`, `"pt-BR"`), passed to Link as
    /// `lng`.
    public var language: String?
    /// `system` uses the configured Link theme, else the device appearance.
    public var theme: LinkTheme?
    /// Pre-select a wallet integration so Link opens straight to its connect
    /// step.
    public var integrationId: String?
    /// ISO 4217 code (e.g. `"DKK"`) for the currency Link shows and quotes
    /// amounts in. A hint; Link validates it.
    public var displayFiatCurrency: String?

    public init(
        environment: LinkEnvironment = .prod,
        language: String? = nil,
        theme: LinkTheme? = nil,
        integrationId: String? = nil,
        displayFiatCurrency: String? = nil
    ) {
        self.environment = environment
        self.language = language
        self.theme = theme
        self.integrationId = integrationId
        self.displayFiatCurrency = displayFiatCurrency
    }
}
