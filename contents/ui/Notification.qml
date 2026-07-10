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

    Loader {
        id: contentLoader
        sourceComponent: root.hasNotification ? notificationView : emptyView
    }

    implicitWidth: contentLoader.item ? contentLoader.item.implicitWidth : minimumWidth
    implicitHeight: contentLoader.item ? contentLoader.item.implicitHeight : 56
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

        ListView {
            model: root.notificationModel
            interactive: false
            clip: true
            spacing: 0
            currentIndex: 0
            implicitWidth: Math.max(root.minimumWidth, contentWidth)
            implicitHeight: Math.max(56, contentHeight)
            width: implicitWidth
            height: implicitHeight

            readonly property int textAreaMaxWidth: root.maximumWidth - root.horizontalPadding * 2 - root.contentSpacing - root.iconSize

            delegate: Item {
                id: notificationDelegate
                readonly property string titleText: summary || applicationName || i18n("Notification")
                readonly property string bodyText: body || ""

                TextMetrics {
                    id: summaryMetrics
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    text: notificationDelegate.titleText
                }

                TextMetrics {
                    id: bodyMetrics
                    font.pixelSize: 12
                    text: notificationDelegate.bodyText
                }

                readonly property int textAreaWidth: Math.max(
                    180,
                    Math.min(
                        notificationList.textAreaMaxWidth,
                        Math.max(summaryMetrics.advanceWidth, bodyMetrics.advanceWidth)
                    )
                )

                implicitWidth: root.horizontalPadding * 2 + root.iconSize + root.contentSpacing + textAreaWidth
                implicitHeight: Math.max(root.iconSize, textColumn.implicitHeight) + root.verticalPadding * 2

                RowLayout {
                    x: root.horizontalPadding
                    y: root.verticalPadding
                    width: notificationDelegate.textAreaWidth + root.iconSize + root.contentSpacing
                    spacing: root.contentSpacing

                    Rectangle {
                        Layout.preferredWidth: root.iconSize
                        Layout.preferredHeight: root.iconSize
                        radius: root.iconSize / 2
                        color: Qt.rgba(1, 1, 1, 0.08)

                        Kirigami.Icon {
                            anchors.fill: parent
                            anchors.margins: 4
                            source: applicationIconName || iconName || "preferences-desktop-notification-bell"
                            color: "white"
                        }
                    }

                    ColumnLayout {
                        id: textColumn
                        Layout.fillWidth: true
                        Layout.preferredWidth: notificationDelegate.textAreaWidth
                        spacing: 1

                        PlasmaComponents.Label {
                            Layout.fillWidth: true
                            text: notificationDelegate.titleText
                            color: "white"
                            font.pixelSize: 14
                            font.weight: Font.DemiBold
                            wrapMode: Text.WordWrap
                        }

                        PlasmaComponents.Label {
                            visible: notificationDelegate.bodyText !== ""
                            Layout.fillWidth: true
                            text: notificationDelegate.bodyText
                            color: "#d1d5db"
                            font.pixelSize: 12
                            wrapMode: Text.WordWrap
                        }
                    }
                }
            }
        }
    }
}
