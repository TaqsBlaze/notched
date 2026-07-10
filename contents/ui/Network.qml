import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

// Phase 2: Bind to NetworkManager DBus
RowLayout {
    spacing: 6
    
    Kirigami.Icon {
        source: "network-wireless-connected-100"
        implicitWidth: 20
        implicitHeight: 20
        color: "white"
    }
    
    PlasmaComponents.Label {
        text: "WiFi_Home"
        color: "white"
        font.pixelSize: 14
        font.weight: Font.DemiBold
    }
}