import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import org.kde.notificationmanager as NotificationManager

Item {
    id: root

    anchors.fill: parent

    readonly property bool hasNotification: notificationModel.count > 0
    readonly property bool hasActiveNotification: notificationModel.activeNotificationsCount > 0

    NotificationManager.Notifications {
        id: notificationModel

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
        // Leave the rest at defaults so Plasma's server-side notification
        // pipeline decides which entries are shown.
    }

    Loader {
        anchors.fill: parent
        sourceComponent: root.hasNotification ? notificationView : emptyView
    }

    Component {
        id: emptyView

        RowLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 10

            Kirigami.Icon {
                implicitWidth: 22
                implicitHeight: 22
                source: "notifications-disabled"
                color: "#9ca3af"
            }

            PlasmaComponents.Label {
                text: i18n("No recent notifications")
                color: "white"
                font.pixelSize: 14
                font.weight: Font.Medium
                Layout.fillWidth: true
                elide: Text.ElideRight
            }
        }
    }

    Component {
        id: notificationView

        ListView {
            anchors.fill: parent
            anchors.margins: 10
            model: notificationModel
            interactive: false
            clip: true
            spacing: 0

            delegate: RowLayout {
                width: ListView.view.width
                height: ListView.view.height
                spacing: 10

                Rectangle {
                    Layout.preferredWidth: 28
                    Layout.preferredHeight: 28
                    radius: 14
                    color: Qt.rgba(1, 1, 1, 0.08)

                    Kirigami.Icon {
                        anchors.fill: parent
                        anchors.margins: 4
                        source: model.applicationIconName || model.iconName || "preferences-desktop-notification-bell"
                        color: "white"
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 1

                    PlasmaComponents.Label {
                        text: model.summary || model.applicationName || i18n("Notification")
                        color: "white"
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }

                    PlasmaComponents.Label {
                        visible: model.body && model.body !== ""
                        text: model.body || ""
                        color: "#d1d5db"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }
            }
        }
    }
}
