import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents

Item {
    id: root

    property var notificationModel: null
    readonly property int horizontalPadding: 12
    readonly property int verticalPadding: 10
    readonly property int contentSpacing: 10
    readonly property int iconSize: 28
    property int minimumWidth: 308
    property int maximumWidth: 520

    readonly property bool hasNotification: root.notificationModel && root.notificationModel.activeNotificationsCount > 0
    readonly property string notificationTitle: root.hasNotification
        ? (root.notificationModel.summary || root.notificationModel.applicationName || i18n("Notification"))
        : i18n("No recent notifications")
    readonly property string notificationBody: root.hasNotification ? (root.notificationModel.body || "") : ""

    TextMetrics {
        id: titleMetrics
        font.pixelSize: 14
        font.weight: Font.DemiBold
        text: root.notificationTitle
    }

    TextMetrics {
        id: bodyMetrics
        font.pixelSize: 12
        text: root.notificationBody
    }

    Loader {
        id: contentLoader
        sourceComponent: root.hasNotification ? notificationView : emptyView
    }

    implicitWidth: Math.max(minimumWidth, contentLoader.implicitWidth)
    implicitHeight: Math.max(56, contentLoader.implicitHeight)
    width: implicitWidth
    height: implicitHeight

    Component {
        id: emptyView

        Item {
            implicitWidth: emptyRow.implicitWidth + root.horizontalPadding * 2
            implicitHeight: emptyRow.implicitHeight + root.verticalPadding * 2

            RowLayout {
                id: emptyRow
                x: root.horizontalPadding
                y: root.verticalPadding
                spacing: root.contentSpacing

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
    }

    Component {
        id: notificationView

        Item {
            id: notificationContent
            readonly property int textAreaWidth: Math.max(
                180,
                Math.min(
                    root.maximumWidth - root.horizontalPadding * 2 - root.contentSpacing - root.iconSize,
                    Math.max(titleMetrics.advanceWidth, bodyMetrics.advanceWidth)
                )
            )
            implicitWidth: root.horizontalPadding * 2 + root.iconSize + root.contentSpacing + textAreaWidth
            implicitHeight: Math.max(root.iconSize, textColumn.implicitHeight) + root.verticalPadding * 2

            RowLayout {
                x: root.horizontalPadding
                y: root.verticalPadding
                width: notificationContent.textAreaWidth + root.iconSize + root.contentSpacing
                spacing: root.contentSpacing

                Rectangle {
                    Layout.preferredWidth: root.iconSize
                    Layout.preferredHeight: root.iconSize
                    radius: root.iconSize / 2
                    color: Qt.rgba(1, 1, 1, 0.08)

                    Kirigami.Icon {
                        anchors.fill: parent
                        anchors.margins: 4
                        source: root.notificationModel.applicationIconName || root.notificationModel.iconName || "preferences-desktop-notification-bell"
                        color: "white"
                    }
                }

                ColumnLayout {
                    id: textColumn
                    Layout.fillWidth: true
                    Layout.preferredWidth: notificationContent.textAreaWidth
                    spacing: 1

                    PlasmaComponents.Label {
                        Layout.fillWidth: true
                        text: root.notificationTitle
                        color: "white"
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                        wrapMode: Text.WordWrap
                    }

                    PlasmaComponents.Label {
                        visible: root.notificationBody !== ""
                        Layout.fillWidth: true
                        text: root.notificationBody
                        color: "#d1d5db"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }
    }
}
