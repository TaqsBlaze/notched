import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import org.kde.notificationmanager as NotificationManager

Item {
    id: notchRoot
    
    // Expose state property ("idle", "expanded", "media", "notification")
    property string notchState: "idle"
    property bool hovered: false
    property bool showBattery: true
    property bool showMedia: true
    property bool showNetwork: true
    property bool showNotifications: true
    property real notchOpacity: 0.85
    property string previousNonNotificationState: "idle"
    // Keep animation timing and easing local so Notch.qml is self-contained.
    property int durationStandard: 400
    property int durationFast: 250
    property int durationSlow: 600
    property int expandEasing: Easing.OutExpo
    property int collapseEasing: Easing.InExpo
    property int fadeEasing: Easing.InOutQuad
    readonly property int idleWidth: 60
    readonly property int hoverWidth: 76
    readonly property int expandedWidth: 320
    readonly property int mediaWidth: 360
    readonly property int notificationMinWidth: 308
    readonly property int notificationMaxWidth: 520
    readonly property int idleHeight: 32
    readonly property int hoverHeight: 36
    readonly property int expandedHeight: 48
    readonly property int mediaHeight: 110
    readonly property int maxWidth: mediaWidth
    readonly property int maxHeight: mediaHeight

    readonly property string effectiveState: notchRoot.showNotifications && notificationMonitor.activeNotificationsCount > 0
        ? "notification"
        : (notchRoot.hovered && notchRoot.notchState === "idle" ? "hovered" : notchRoot.notchState)

    NotificationManager.Notifications {
        id: notificationMonitor

        limit: 1
        showExpired: false
        showDismissed: false
        showNotifications: true
        showJobs: true
        sortMode: NotificationManager.Notifications.SortByDate
        sortOrder: Qt.DescendingOrder
        groupMode: NotificationManager.Notifications.GroupApplicationsFlat
        groupLimit: 1
        expandUnread: true
    }

    function cycleState() {
        const states = notchRoot.availableStates();
        const index = states.indexOf(notchRoot.notchState);
        notchRoot.notchState = states[(index + 1) % states.length];
    }

    function syncNotificationState() {
        if (!notchRoot.showNotifications) {
            return;
        }

        if (notificationMonitor.activeNotificationsCount > 0) {
            if (notchRoot.notchState !== "notification") {
                notchRoot.previousNonNotificationState = notchRoot.notchState;
                notchRoot.notchState = "notification";
            }
            Qt.callLater(raiseAboveWindows);
        } else if (notchRoot.notchState === "notification") {
            if (Window.window) {
                Window.window.flags = Window.window.flags & ~Qt.WindowStaysOnTopHint;
            }
            notchRoot.notchState = notchRoot.previousNonNotificationState || "idle";
        }
    }

    function raiseAboveWindows() {
        if (Window.window) {
            Window.window.flags = Window.window.flags | Qt.WindowStaysOnTopHint;
            Window.window.raise();
            Window.window.requestActivate();
        }
    }

    function availableStates() {
        const states = ["idle"];
        if (notchRoot.showBattery || notchRoot.showNetwork) {
            states.push("expanded");
        }
        if (notchRoot.showMedia) {
            states.push("media");
        }
        if (notchRoot.showNotifications) {
            states.push("notification");
        }
        return states;
    }

    width: maxWidth
    height: maxHeight

    Component.onCompleted: {
        if (parent) {
            x = Math.max(0, (parent.width - width) / 2)
            y = 10
        }
        syncNotificationState();
    }

    Connections {
        target: notificationMonitor
        function onActiveNotificationsCountChanged() {
            notchRoot.syncNotificationState();
        }
    }

    Rectangle {
        id: background
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        
        // Notch styling
        color: Qt.rgba(0.05, 0.05, 0.05, notchRoot.notchOpacity)
        radius: height / 2 // Fully rounded pill
        border.color: Qt.rgba(1, 1, 1, 0.15)
        border.width: 1
        clip: true // Prevent child items from spilling during transitions

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton
            preventStealing: true
            drag.target: notchRoot
            drag.axis: Drag.XAndYAxis
            drag.minimumX: 0
            drag.minimumY: 0
            drag.maximumX: parent ? Math.max(0, parent.width - notchRoot.width) : 0
            drag.maximumY: parent ? Math.max(0, parent.height - notchRoot.height) : 0

            onEntered: notchRoot.hovered = true
            onExited: notchRoot.hovered = false

            onClicked: notchRoot.cycleState()
        }
        
        state: notchRoot.effectiveState

        // Define exact visual states for the Notch
        states: [
            State {
                name: "idle"
                PropertyChanges { target: background; width: notchRoot.idleWidth; height: notchRoot.idleHeight }
                PropertyChanges { target: idleView; opacity: 1; visible: true }
                PropertyChanges { target: expandedView; opacity: 0; visible: false }
                PropertyChanges { target: mediaView; opacity: 0; visible: false }
                PropertyChanges { target: notifView; opacity: 0; visible: false }
            },
            State {
                name: "hovered"
                PropertyChanges { target: background; width: notchRoot.hoverWidth; height: notchRoot.hoverHeight }
                PropertyChanges { target: idleView; opacity: 1; visible: true }
                PropertyChanges { target: expandedView; opacity: 0; visible: false }
                PropertyChanges { target: mediaView; opacity: 0; visible: false }
                PropertyChanges { target: notifView; opacity: 0; visible: false }
            },
            State {
                name: "expanded"
                PropertyChanges { target: background; width: notchRoot.expandedWidth; height: notchRoot.expandedHeight }
                PropertyChanges { target: idleView; opacity: 0; visible: false }
                PropertyChanges { target: expandedView; opacity: 1; visible: true }
                PropertyChanges { target: mediaView; opacity: 0; visible: false }
                PropertyChanges { target: notifView; opacity: 0; visible: false }
            },
            State {
                name: "media"
                PropertyChanges { target: background; width: notchRoot.mediaWidth; height: notchRoot.mediaHeight }
                PropertyChanges { target: idleView; opacity: 0; visible: false }
                PropertyChanges { target: expandedView; opacity: 0; visible: false }
                PropertyChanges { target: mediaView; opacity: 1; visible: true }
                PropertyChanges { target: notifView; opacity: 0; visible: false }
            },
            State {
                name: "notification"
                PropertyChanges { target: background; width: Math.max(notchRoot.notificationMinWidth, notifView.implicitWidth); height: Math.max(notchRoot.idleHeight, notifView.implicitHeight) }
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
            width: 90; height: 35
            Rectangle {
                width: 8; height: 8; radius: 4
                color: "#3df140" // Green indicator 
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
                Item {
                    Layout.fillWidth: true
                }
                Battery {
                    visible: notchRoot.showBattery
                    Layout.alignment: Qt.AlignVCenter
                }
                Item {
                    Layout.fillWidth: notchRoot.showBattery && notchRoot.showNetwork
                }
                Network {
                    visible: notchRoot.showNetwork
                    Layout.alignment: Qt.AlignVCenter
                }
                Item {
                    Layout.fillWidth: true
                }
            }
        }

        // 3. Media View
        Item {
            id: mediaView
            anchors.centerIn: parent
            width: 320; height: 90
            visible: notchRoot.showMedia
            Media {
                visible: notchRoot.showMedia
            }
        }

        // 4. Notification View
        Item {
            id: notifView
            anchors.centerIn: parent
            implicitWidth: notification.implicitWidth
            implicitHeight: notification.implicitHeight
            visible: notchRoot.showNotifications
            Notification {
                id: notification
                anchors.centerIn: parent
                visible: notchRoot.showNotifications
                minimumWidth: notchRoot.notificationMinWidth
                maximumWidth: notchRoot.notificationMaxWidth
                notificationModel: notificationMonitor
            }
        }
    }
}
