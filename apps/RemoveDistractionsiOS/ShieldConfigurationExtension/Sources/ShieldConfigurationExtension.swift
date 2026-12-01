import ManagedSettings
import ManagedSettingsUI
import UIKit

/// Branded shield chrome for blocked apps / domains.
/// Challenge UI inside the shield lands later; Unlock affordance is present as a stub.
final class ShieldConfigurationExtension: ShieldConfigurationDataSource {
    override func configuration(shielding application: Application) -> ShieldConfiguration {
        baseConfiguration(subtitle: "An app is blocked while your focus schedule is on.")
    }

    override func configuration(shielding application: Application, in category: ActivityCategory) -> ShieldConfiguration {
        baseConfiguration(subtitle: "This category is blocked while your focus schedule is on.")
    }

    override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration {
        baseConfiguration(subtitle: "This site is blocked while your focus schedule is on.")
    }

    override func configuration(shielding webDomain: WebDomain, in category: ActivityCategory) -> ShieldConfiguration {
        baseConfiguration(subtitle: "This site is blocked while your focus schedule is on.")
    }

    private func baseConfiguration(subtitle: String) -> ShieldConfiguration {
        ShieldConfiguration(
            backgroundBlurStyle: .systemMaterial,
            backgroundColor: UIColor.systemBackground,
            icon: UIImage(systemName: "hourglass"),
            title: ShieldConfiguration.Label(text: "Remove Distractions", color: .label),
            subtitle: ShieldConfiguration.Label(text: subtitle, color: .secondaryLabel),
            primaryButtonLabel: ShieldConfiguration.Label(text: "Unlock…", color: .white),
            primaryButtonBackgroundColor: .systemBlue,
            secondaryButtonLabel: ShieldConfiguration.Label(text: "Stay focused", color: .label)
        )
    }
}
