import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

// Phase 3: Bind to MPRIS protocol over DBus
Item {
    anchors.fill: parent
    
    RowLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 16

        // Album Art Mockup
        Rectangle {
            implicitWidth: 64
            implicitHeight: 64
            radius: 8
            color: "#333"
            clip: true
            Kirigami.Icon {
                anchors.centerIn: parent
                source: "media-playback-start"
                implicitWidth: 32; implicitHeight: 32
                color: "white"
            }
        }

        // Track Info
        ColumnLayout {
            spacing: 2
            Layout.fillWidth: true
            
            PlasmaComponents.Label {
                text: "Song Name"
                color: "white"
                font.pixelSize: 16
                font.weight: Font.Bold
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
            PlasmaComponents.Label {
                text: "Artist"
                color: "#A0A0A0"
                font.pixelSize: 13
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
        }

        // Media Controls
        RowLayout {
            spacing: 8
            
            // Previous
            Rectangle {
                implicitWidth: 32
                implicitHeight: 32
                radius: 16
                color: "transparent"
                Kirigami.Icon { anchors.centerIn: parent; source: "media-skip-backward"; implicitWidth: 16; implicitHeight: 16; color: "white" }
            }
            
            // Play/Pause
            Rectangle {
                implicitWidth: 40
                implicitHeight: 40
                radius: 20
                color: "#FFFFFF"
                Kirigami.Icon { anchors.centerIn: parent; source: "media-playback-pause"; implicitWidth: 20; implicitHeight: 20; color: "black" }
            }
            
            // Next
            Rectangle {
                implicitWidth: 32
                implicitHeight: 32
                radius: 16
                color: "transparent"
                Kirigami.Icon { anchors.centerIn: parent; source: "media-skip-forward"; implicitWidth: 16; implicitHeight: 16; color: "white" }
            }
        }
    }
}
