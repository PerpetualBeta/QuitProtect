import SwiftUI
import QuitProtectCore

struct QuitProtectSettingsContent: View {
    let delegate: AppDelegate
    @State private var showQuitGuidance = QuitToastSettings.isEnabled

    @StateObject private var accessibility = JorvikPermissionWatcher.accessibility()

    var body: some View {
        Section(L10n.string("settings.quit_mode", defaultValue: "Quit Mode")) {
            Picker(L10n.string("settings.mode", defaultValue: "Mode"), selection: Binding(
                get: { delegate.quitMode },
                set: { delegate.quitMode = $0 }
            )) {
                Text(L10n.string("quit_mode.double_press", defaultValue: "Double-press ⌘Q"))
                    .tag(QuitMode.doublePress)
                Text(L10n.string("quit_mode.hold_to_quit", defaultValue: "Hold ⌘Q"))
                    .tag(QuitMode.holdToQuit)
            }
            .pickerStyle(.radioGroup)

            if delegate.quitMode == .holdToQuit {
                HStack {
                    Text(L10n.string("settings.hold_duration", defaultValue: "Hold duration"))
                    Spacer()
                    Picker("", selection: Binding(
                        get: { delegate.holdDuration },
                        set: { delegate.holdDuration = $0 }
                    )) {
                        ForEach(QuitGestureTiming.holdOptions) { option in
                            Text(L10n.string(option.localizationKey, defaultValue: option.fallbackLabel))
                                .tag(option.value)
                        }
                    }
                    .labelsHidden()
                    .fixedSize()
                }
            }

            if delegate.quitMode == .doublePress {
                HStack {
                    Text(L10n.string("settings.press_interval", defaultValue: "Press interval"))
                    Spacer()
                    Picker("", selection: Binding(
                        get: { delegate.doublePressInterval },
                        set: { delegate.doublePressInterval = $0 }
                    )) {
                        ForEach(QuitGestureTiming.doublePressOptions) { option in
                            Text(L10n.string(option.localizationKey, defaultValue: option.fallbackLabel))
                                .tag(option.value)
                        }
                    }
                    .labelsHidden()
                    .fixedSize()
                }
            }

            Toggle(QuitToastSettings.label, isOn: $showQuitGuidance)
                .onChange(of: showQuitGuidance) { _, newValue in
                    QuitToastSettings.isEnabled = newValue
                }
        }

        AccessibilityPermissionSettings(
            appName: "QuitProtect",
            purpose: "intercepts keystrokes to catch the accidental quit before it happens, so it needs the full grant.",
            rowLabel: L10n.string("settings.accessibility", defaultValue: "Accessibility")
        )

        MenuBarVisibilitySettings()

        MenuBarPillSettings { delegate.updateIcon() }
    }
}
