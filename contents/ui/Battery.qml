import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

// Phase 2: Bind text and icon to KDE Solid / PowerManagement DataEngines
RowLayout {
    spacing: 6
    
    Kirigami.Icon {
        source: "battery-080-charging"
        implicitWidth: 20
        implicitHeight: 20
        color: "#4ade80" // Green when charging
    }
    
    PlasmaComponents.Label {
        text: "85%"
        color: "white"
        font.pixelSize: 14
        font.weight: Font.DemiBold
    }
}