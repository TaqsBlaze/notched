import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Item {
    id: notchRoot
    
    // Expose state property ("idle", "expanded", "media", "notification")
    property string notchState: "idle"
    // Keep animation timing and easing local so Notch.qml is self-contained.
    property int durationStandard: 400
    property int durationFast: 250
    property int durationSlow: 600
    property int expandEasing: Easing.OutExpo
    property int collapseEasing: Easing.InExpo
    property int fadeEasing: Easing.InOutQuad

    // Bind size to the background's visual size
    width: background.width
    height: background.height

    Rectangle {
        id: background
        
        // Notch styling
        color: Qt.rgba(0.05, 0.05, 0.05, 0.90) // Dark glassy background
        radius: height / 2 // Fully rounded pill
        border.color: Qt.rgba(1, 1, 1, 0.15)
        border.width: 1
        clip: true // Prevent child items from spilling during transitions
        
        state: notchRoot.notchState

        // Define exact visual states for the Notch
        states: [
            State {
                name: "idle"
                PropertyChanges { target: background; width: 60; height: 32 }
                PropertyChanges { target: idleView; opacity: 1; visible: true }
                PropertyChanges { target: expandedView; opacity: 0; visible: false }
                PropertyChanges { target: mediaView; opacity: 0; visible: false }
                PropertyChanges { target: notifView; opacity: 0; visible: false }
            },
            State {
                name: "expanded"
                PropertyChanges { target: background; width: 320; height: 48 }
                PropertyChanges { target: idleView; opacity: 0; visible: false }
                PropertyChanges { target: expandedView; opacity: 1; visible: true }
                PropertyChanges { target: mediaView; opacity: 0; visible: false }
                PropertyChanges { target: notifView; opacity: 0; visible: false }
            },
            State {
                name: "media"
                PropertyChanges { target: background; width: 360; height: 110 }
                PropertyChanges { target: idleView; opacity: 0; visible: false }
                PropertyChanges { target: expandedView; opacity: 0; visible: false }
                PropertyChanges { target: mediaView; opacity: 1; visible: true }
                PropertyChanges { target: notifView; opacity: 0; visible: false }
            },
            State {
                name: "notification"
                PropertyChanges { target: background; width: 280; height: 56 }
                PropertyChanges { target: idleView; opacity: 0; visible: false }
                PropertyChanges { target: expandedView; opacity: 0; visible: false }
                PropertyChanges { target: mediaView; opacity: 0; visible: false }
                PropertyChanges { target: notifView; opacity: 1; visible: true }
            }
        ]

        // Smooth animations between all states
        transitions: [
            Transition {
                SequentialAnimation {
                    ParallelAnimation {
                        // Resizing behavior
                        NumberAnimation {
                            properties: "width,height"
                            duration: notchRoot.durationStandard
                            easing.type: notchRoot.expandEasing
                        }
                        // Unified opacity transitions for internal components
                        NumberAnimation {
                            properties: "opacity"
                            duration: notchRoot.durationFast
                            easing.type: notchRoot.fadeEasing
                        }
                    }
                }
            }
        ]

        // --- VIEWS ---
        
        // 1. Idle View
        Item {
            id: idleView
            anchors.centerIn: parent
            width: 32; height: 32
            Rectangle {
                width: 8; height: 8; radius: 4
                color: "#17a81a" // Green indicator 
                anchors.centerIn: parent
            }
        }

        // 2. Expanded (System) View
        Item {
            id: expandedView
            anchors.centerIn: parent
            width: 280; height: 40
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                Battery {}
                Item { Layout.fillWidth: true } // Spacer
                Network {}
            }
        }

        // 3. Media View
        Item {
            id: mediaView
            anchors.centerIn: parent
            width: 320; height: 90
            Media {}
        }

        // 4. Notification View
        Item {
            id: notifView
            anchors.centerIn: parent
            width: 250; height: 40
            Notification {}
        }
    }
}
