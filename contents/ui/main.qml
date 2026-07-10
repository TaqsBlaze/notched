import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

// Main Applet Entry Point
PlasmoidItem {
    id: root
    
    // Suggest standard size but allow dynamic resizing
    preferredRepresentation: fullRepresentation
    
    fullRepresentation: Item {
        id: container
        implicitWidth: 600
        implicitHeight: 200

        Notch {
            id: notch
            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.topMargin: 10
        }

        // Demo interactive area to cycle through states manually for testing Phase 1
        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onClicked: {
                if (notch.notchState === "idle") notch.notchState = "expanded"
                else if (notch.notchState === "expanded") notch.notchState = "media"
                else if (notch.notchState === "media") notch.notchState = "notification"
                else notch.notchState = "idle"
            }
        }
    }
}