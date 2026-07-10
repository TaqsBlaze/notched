import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

// Phase 4: Notification Listener integration
RowLayout {
    anchors.fill: parent
    anchors.leftMargin: 12
    anchors.rightMargin: 12
    spacing: 12
    
    Kirigami.Icon {
        source: "preferences-desktop-notification-bell"
        implicitWidth: 24
        implicitHeight: 24
        color: "#facc15" // Yellow/gold warning color
    }
    
    PlasmaComponents.Label {
        text: "New Notification Received"
        color: "white"
        font.pixelSize: 15
        font.weight: Font.Medium
        Layout.fillWidth: true
        elide: Text.ElideRight
    }
}