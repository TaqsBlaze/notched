import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import org.kde.notificationmanager as NotificationManager
import org.kde.plasma.core as PlasmaCore
import org.kde.kitemmodels as KItemModels

Item {
    id: notchRoot
    
    // Expose state property ("idle", "expanded", "media", "notification")
    property string notchState: "idle"
    property bool hovered: false
    property bool notificationSoundEnabled: true
    property var notificationSoundOverride: null
    property bool pendingNotificationSound: false
    property bool showBrightness: true
    property bool showVolume: true
    property bool showPower: true
    property bool showBattery: true
    property bool showMedia: true
    property bool showNetwork: true
    property bool showNotifications: true
    property real notchOpacity: 0.85
    property bool notificationHistoryOpen: false
    readonly property int uncheckedNotificationsCount: notificationHistory.count
    readonly property var displayedNotifications: notificationHistoryOpen ? notificationHistory : activeNotifications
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
    readonly property int expandedWidth: 424
    readonly property int mediaWidth: 360
    readonly property int notificationMinWidth: 308
    readonly property int notificationMaxWidth: 520
    readonly property int idleHeight: 32
    readonly property int hoverHeight: 36
    readonly property int expandedHeight: controlSurface.implicitHeight
    readonly property int mediaHeight: 110
    readonly property int maxWidth: mediaWidth
    readonly property int maxHeight: mediaHeight

    readonly property string effectiveState: notchRoot.showNotifications && (notchRoot.notificationHistoryOpen || activeNotifications.count > 0)
        ? "notification"
        : (notchRoot.hovered && notchRoot.notchState === "idle" ? "hovered" : notchRoot.notchState)

    NotificationManager.Notifications {
        id: notificationMonitor

        window: notificationPopup
        limit: 0
        showExpired: true
        showDismissed: false
        showNotifications: true
        showJobs: false
        sortMode: NotificationManager.Notifications.SortByDate
        sortOrder: Qt.DescendingOrder
        groupMode: NotificationManager.Notifications.GroupDisabled
    }

    Loader {
        id: soundLoader
        active: notchRoot.notificationSoundEnabled && notchRoot.showNotifications && !notchRoot.notificationSoundOverride
        source: "NotificationSound.qml"
        onLoaded: {
            if (notchRoot.pendingNotificationSound) {
                notchRoot.pendingNotificationSound = false;
                notchRoot.playNotificationSound();
            }
        }
    }

    function playNotificationSound() {
        if (!notchRoot.showNotifications || !notchRoot.notificationSoundEnabled || NotificationManager.Server.inhibited) return;
        const player = notchRoot.notificationSoundOverride || soundLoader.item;
        if (player) player.play();
        else if (soundLoader.status !== Loader.Error) notchRoot.pendingNotificationSound = true;
    }

    Connections {
        target: NotificationManager.Server
        function onNotificationAdded() { notchRoot.playNotificationSound(); }
        function onNotificationReplaced() { notchRoot.playNotificationSound(); }
    }

    KItemModels.KSortFilterProxyModel {
        id: notificationHistory
        sourceModel: notificationMonitor
        filterRoleName: "read"
        filterRegularExpression: /^false$/
    }

    KItemModels.KSortFilterProxyModel {
        id: activeNotifications
        sourceModel: notificationHistory
        filterRoleName: "expired"
        filterRegularExpression: /^false$/
    }

    function sourceNotificationIndex(row) {
        const idx = notchRoot.displayedNotifications.index(row, 0);
        return notificationHistory.mapToSource(notchRoot.notificationHistoryOpen ? idx : activeNotifications.mapToSource(idx));
    }

    function checkNotification(row) {
        const idx = sourceNotificationIndex(row);
        if (idx.valid) {
            notificationMonitor.setData(idx, true, NotificationManager.Notifications.ReadRole);
        }
    }

    function activateNotification(row) {
        const idx = sourceNotificationIndex(row);
        if (!idx.valid || !notificationMonitor.data(idx, NotificationManager.Notifications.HasDefaultActionRole)) {
            return;
        }
        const persistent = notificationMonitor.makePersistentModelIndex(idx);
        const resident = notificationMonitor.data(idx, NotificationManager.Notifications.ResidentRole);
        notificationMonitor.invokeDefaultAction(idx, resident
            ? NotificationManager.Notifications.None : NotificationManager.Notifications.Close);
        if (persistent.valid) {
            notificationMonitor.setData(persistent, true, NotificationManager.Notifications.ReadRole);
        }
    }

    function hideNotifications() {
        // Auto-hide preserves unchecked entries and their sender's Open action.
        // Marking expired here does not send NotificationClosed to the sender.
        for (let row = activeNotifications.count - 1; row >= 0; --row) {
            const idx = notificationHistory.mapToSource(activeNotifications.mapToSource(activeNotifications.index(row, 0)));
            notificationMonitor.setData(idx, true, NotificationManager.Notifications.ExpiredRole);
        }
        syncNotificationState();
    }

    function clearNotifications() {
        for (let row = notificationHistory.count - 1; row >= 0; --row) {
            const idx = notificationHistory.mapToSource(notificationHistory.index(row, 0));
            const persistent = notificationMonitor.makePersistentModelIndex(idx);
            notificationMonitor.setData(idx, true, NotificationManager.Notifications.ReadRole);
            if (persistent.valid) {
                notificationMonitor.close(persistent);
            }
        }
        syncNotificationState();
    }

    function closeNotificationHistory() {
        notchRoot.notificationHistoryOpen = false;
        hideNotifications();
        notchRoot.notchState = notchRoot.previousNonNotificationState || "idle";
    }

    onNotificationSoundEnabledChanged: if (!notificationSoundEnabled) pendingNotificationSound = false
    onShowNotificationsChanged: {
        if (!showNotifications) pendingNotificationSound = false;
        Qt.callLater(syncNotificationState);
    }

    function cycleState() {
        const states = notchRoot.availableStates();
        const current = notchRoot.notificationHistoryOpen ? "notification" : notchRoot.notchState;
        const index = states.indexOf(current);
        const next = states[(index + 1) % states.length];
        if (next === "notification") {
            notchRoot.previousNonNotificationState = current;
            notchRoot.notificationHistoryOpen = true;
        } else {
            notchRoot.notificationHistoryOpen = false;
        }
        notchRoot.notchState = next;
    }

    function syncNotificationState() {
        if (!notchRoot.showNotifications) {
            notchRoot.notificationHistoryOpen = false;
            if (notchRoot.notchState === "notification") {
                notchRoot.notchState = notchRoot.previousNonNotificationState || "idle";
            }
            return;
        }
        if (notchRoot.notificationHistoryOpen) {
            notchRoot.notchState = "notification";
        } else if (activeNotifications.count > 0) {
            if (notchRoot.notchState !== "notification") {
                notchRoot.previousNonNotificationState = notchRoot.notchState;
                notchRoot.notchState = "notification";
            }
            Qt.callLater(raiseAboveWindows);
        } else if (notchRoot.notchState === "notification") {
            notchRoot.notchState = notchRoot.previousNonNotificationState || "idle";
        }
    }

    function positionNotification() {
        const point = notchRoot.mapToGlobal((notchRoot.width - notificationPopup.width) / 2, 0);
        notificationPopup.x = point.x;
        notificationPopup.y = point.y;
    }

    function raiseAboveWindows() {
        if (notificationPopup.visible) {
            positionNotification();
            notificationPopup.raise();
        }
    }

    function availableStates() {
        const states = ["idle"];
        if (notchRoot.showBattery || notchRoot.showNetwork || notchRoot.showBrightness || notchRoot.showVolume || notchRoot.showPower) {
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
        target: activeNotifications
        function onRowCountChanged() {
            Qt.callLater(notchRoot.syncNotificationState);
        }
    }

    Rectangle {
        id: background
        visible: notchRoot.effectiveState !== "notification" && notchRoot.effectiveState !== "expanded"
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        
        // Notch styling
        color: Qt.rgba(NotchStyle.canvas.r, NotchStyle.canvas.g, NotchStyle.canvas.b, notchRoot.notchOpacity)
        radius: notchRoot.effectiveState === "notification" ? Math.min(24, height / 2) : height / 2
        border.color: NotchStyle.border
        border.width: 1
        clip: true // Prevent child items from spilling during transitions

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton
            preventStealing: notchRoot.effectiveState !== "notification"
            drag.target: notchRoot
            drag.axis: Drag.XAndYAxis
            drag.minimumX: 0
            drag.minimumY: 0
            drag.maximumX: parent ? Math.max(0, parent.width - notchRoot.width) : 0
            drag.maximumY: parent ? Math.max(0, parent.height - notchRoot.height) : 0

            // Defer hover updates: changing states can hide this MouseArea
            // while effectiveState is still being evaluated.
            function syncHover() { notchRoot.hovered = containsMouse; }
            onContainsMouseChanged: Qt.callLater(syncHover)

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
            Row {
                anchors.centerIn: parent
                spacing: 6
                Rectangle {
                    width: 8; height: 8; radius: 4
                    anchors.verticalCenter: parent.verticalCenter
                    visible: notchRoot.uncheckedNotificationsCount === 0
                    color: NotchStyle.success
                }
                NotchIcon {
                    visible: notchRoot.uncheckedNotificationsCount > 0
                    name: "bell"
                    width: 14; height: 14
                    color: NotchStyle.accent
                    anchors.verticalCenter: parent.verticalCenter
                }
                Text {
                    visible: notchRoot.uncheckedNotificationsCount > 0
                    text: notchRoot.uncheckedNotificationsCount > 99 ? "99+" : notchRoot.uncheckedNotificationsCount
                    color: NotchStyle.text
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                }
            }
        }

        // The system controls have their own interactive floating surface.
        Item { id: expandedView }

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

        // Retain the notification dimensions during the notch's state transition.
        Item {
            id: notifView
            implicitWidth: notification.implicitWidth
            implicitHeight: notification.implicitHeight
        }
    }

    Loader {
        id: controllerLoader
        active: notchRoot.showBrightness || notchRoot.showVolume || notchRoot.showBattery || notchRoot.showPower || notchRoot.showNetwork
        source: "SystemController.qml"
    }

    PlasmaCore.Dialog {
        id: controlsPopup
        objectName: "notchedControlPopup"
        title: "Notched Controls"
        type: PlasmaCore.Dialog.AppletPopup
        flags: Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint
        location: PlasmaCore.Types.Floating
        backgroundHints: PlasmaCore.Dialog.NoBackground
        hideOnWindowDeactivate: false
        visible: notchRoot.effectiveState === "expanded"
        function positionControls() {
            const point = notchRoot.mapToGlobal((notchRoot.width - width) / 2, 0);
            x = Math.max(Screen.virtualX, Math.min(point.x, Screen.virtualX + Screen.width - width));
            y = Math.max(Screen.virtualY, Math.min(point.y, Screen.virtualY + Screen.height - height));
        }
        onVisibleChanged: if (visible) Qt.callLater(positionControls)
        onWidthChanged: if (visible) Qt.callLater(positionControls)
        onHeightChanged: if (visible) Qt.callLater(positionControls)
        mainItem: Rectangle {
            id: controlSurface
            implicitWidth: Math.min(424, Math.max(300, controlsPopup.Screen.width - 24))
            implicitHeight: controlLoader.item ? controlLoader.item.implicitHeight : 140
            width: implicitWidth
            height: implicitHeight
            radius: NotchStyle.radius
            color: NotchStyle.canvas
            border.width: 1
            border.color: NotchStyle.border
            clip: true
            Column {
                anchors.centerIn: parent
                visible: controllerLoader.status === Loader.Error
                spacing: 8
                Text { anchors.horizontalCenter: parent.horizontalCenter; text: i18n("Controls unavailable"); color: NotchStyle.text; font.pixelSize: 14 }
                NotchButton { anchors.horizontalCenter: parent.horizontalCenter; glyph: "close"; text: i18n("Close controls"); onClicked: notchRoot.notchState = "idle" }
            }
            Loader {
                id: controlLoader
                anchors.fill: parent
                active: controllerLoader.status === Loader.Ready
                sourceComponent: Component {
                    ControlCenter {
                        controller: controllerLoader.item
                        maximumHeight: Math.max(240, controlsPopup.Screen.height - 24)
                        showBrightness: notchRoot.showBrightness
                        showVolume: notchRoot.showVolume
                        showPower: notchRoot.showPower
                        showBattery: notchRoot.showBattery
                        showNetwork: notchRoot.showNetwork
                        onNextView: notchRoot.cycleState()
                        onClosed: {
                            notchRoot.notchState = "idle";
                            if (notchRoot.previousNonNotificationState === "expanded") notchRoot.previousNonNotificationState = "idle";
                        }
                    }
                }
            }
        }
    }

    // A desktop containment stays below application windows on Wayland. Give
    // notifications their own compositor-managed surface instead of raising it.
    PlasmaCore.Dialog {
        id: notificationPopup
        objectName: "notchedNotificationPopup"
        title: "Notched Notifications"
        type: PlasmaCore.Dialog.CriticalNotification
        flags: Qt.FramelessWindowHint | Qt.WindowDoesNotAcceptFocus
        location: PlasmaCore.Types.Floating
        backgroundHints: PlasmaCore.Dialog.NoBackground
        hideOnWindowDeactivate: false
        visible: notchRoot.showNotifications && notchRoot.effectiveState === "notification"
        onVisibleChanged: if (visible) Qt.callLater(notchRoot.raiseAboveWindows)
        onWidthChanged: if (visible) Qt.callLater(notchRoot.positionNotification)
        onHeightChanged: if (visible) Qt.callLater(notchRoot.positionNotification)

        mainItem: Rectangle {
            width: notification.implicitWidth
            height: notification.implicitHeight
            color: Qt.rgba(NotchStyle.canvas.r, NotchStyle.canvas.g, NotchStyle.canvas.b, notchRoot.notchOpacity)
            radius: 24
            border.color: NotchStyle.border
            border.width: 1
            clip: true

            MouseArea {
                anchors.fill: parent
                enabled: !notification.hasNotification
                onClicked: notchRoot.cycleState()
            }

            Notification {
                id: notification
                anchors.centerIn: parent
                minimumWidth: notchRoot.notificationMinWidth
                maximumWidth: notchRoot.notificationMaxWidth
                notificationModel: notchRoot.displayedNotifications
                historyMode: notchRoot.notificationHistoryOpen
                onClearRequested: notchRoot.clearNotifications()
                onAutoHideRequested: notchRoot.hideNotifications()
                onHistoryClosed: notchRoot.closeNotificationHistory()
                onEmptyActivated: notchRoot.cycleState()
                onNotificationChecked: row => notchRoot.checkNotification(row)
                onNotificationActivated: row => notchRoot.activateNotification(row)
            }
        }
    }
}
