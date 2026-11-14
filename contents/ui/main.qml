import QtQuick
import QtQuick.Layouts
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid 2.0

// Main Applet Entry Point
PlasmoidItem {
    id: root

    // Render only the notch itself; Plasma's default applet background would
    // otherwise draw a gray rectangle around the custom pill.
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    Plasmoid.constraintHints: Plasmoid.CanFillArea
    
    // Suggest standard size but allow dynamic resizing
    preferredRepresentation: fullRepresentation
    
    fullRepresentation: Item {
        id: container
        anchors.fill: parent
        Layout.fillWidth: true
        Layout.fillHeight: true

        Notch {
            id: notch
            notificationSoundEnabled: Plasmoid.configuration.playNotificationSound !== false
            showBrightness: Plasmoid.configuration.showBrightness !== false
            showVolume: Plasmoid.configuration.showVolume !== false
            showPower: Plasmoid.configuration.showPower !== false
            showBattery: Plasmoid.configuration.showBattery !== false
            showMedia: Plasmoid.configuration.showMedia !== false
            showNetwork: Plasmoid.configuration.showNetwork !== false
            showNotifications: Plasmoid.configuration.showNotifications !== false
            notchOpacity: Plasmoid.configuration.notchOpacity !== undefined
                ? Plasmoid.configuration.notchOpacity
                : 0.85
        }
    }
}
