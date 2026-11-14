import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2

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

    property int maximumHeight: 320
    property int autoClearInterval: 10000
    property bool historyMode: false
    readonly property bool hovered: hoverHandler.hovered
    signal clearRequested()
    signal autoHideRequested()
    signal historyClosed()
    signal emptyActivated()
    signal notificationChecked(int row)
    signal notificationActivated(int row)

    readonly property bool hasNotification: root.notificationModel && root.notificationModel.count > 0

    HoverHandler {
        id: hoverHandler
    }

    Timer {
        id: autoClearTimer
        interval: root.autoClearInterval
        running: root.visible && root.hasNotification && !root.hovered && !root.historyMode
        onTriggered: root.autoHideRequested()
    }

    Connections {
        target: root.notificationModel
        function onRowsInserted() {
            if (root.visible && root.hasNotification && !root.hovered && !root.historyMode) {
                autoClearTimer.restart();
            }
        }
        function onDataChanged() {
            if (root.visible && root.hasNotification && !root.hovered && !root.historyMode) {
                autoClearTimer.restart();
            }
        }
    }

    Loader {
        id: contentLoader
        width: root.width
        height: root.height
        sourceComponent: root.hasNotification || root.historyMode ? notificationView : emptyView
    }

    implicitWidth: contentLoader.item ? contentLoader.item.implicitWidth : minimumWidth
    implicitHeight: contentLoader.item ? contentLoader.item.implicitHeight : 56
    width: implicitWidth
    height: implicitHeight

    Component {
        id: emptyView

        Item {
            MouseArea {
                anchors.fill: parent
                onClicked: root.emptyActivated()
            }
            implicitWidth: emptyRow.implicitWidth + root.horizontalPadding * 2
            implicitHeight: emptyRow.implicitHeight + root.verticalPadding * 2

            RowLayout {
                id: emptyRow
                x: root.horizontalPadding
                y: root.verticalPadding
                spacing: root.contentSpacing

                NotchIcon {
                    implicitWidth: 22
                    implicitHeight: 22
                    name: "bell-off"
                    color: NotchStyle.muted
                }

                PlasmaComponents.Label {
                    text: i18n("No recent notifications")
                    color: NotchStyle.text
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
            implicitWidth: Math.min(root.maximumWidth, Math.max(root.minimumWidth, 360))
            implicitHeight: header.height + Math.min(root.maximumHeight - header.height, Math.max(56, notificationList.contentHeight))

            RowLayout {
                id: header
                x: root.horizontalPadding
                width: parent.width - root.horizontalPadding * 2
                height: 40

                PlasmaComponents.Label {
                    text: root.historyMode ? i18n("Notification history") : i18n("Notifications")
                    color: NotchStyle.text
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                    Layout.fillWidth: true
                }

                NotchButton {
                    objectName: "clearNotificationsButton"
                    enabled: root.hasNotification
                    text: i18n("Clear all")
                    glyph: "clear"
                    inlineLabel: true
                    onClicked: root.clearRequested()
                }

                NotchButton {
                    visible: root.historyMode
                    text: i18n("Close history")
                    glyph: "close"
                    onClicked: root.historyClosed()
                }
            }

            PlasmaComponents.Label {
                visible: root.historyMode && !root.hasNotification
                anchors.top: header.bottom
                anchors.horizontalCenter: parent.horizontalCenter
                topPadding: root.verticalPadding
                text: i18n("No unchecked notifications")
                color: NotchStyle.secondary
                font.pixelSize: 13
            }

            MouseArea {
                objectName: "emptyNotificationArea"
                anchors.top: header.bottom
                anchors.bottom: parent.bottom
                width: parent.width
                z: 2
                visible: !root.hasNotification
                cursorShape: Qt.PointingHandCursor
                onClicked: root.emptyActivated()
            }

            ListView {
                id: notificationList
                objectName: "notificationList"
                anchors.top: header.bottom
                anchors.bottom: parent.bottom
                width: parent.width
                model: root.notificationModel
                interactive: contentHeight > height
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                spacing: 0
                currentIndex: -1

                QQC2.ScrollBar.vertical: QQC2.ScrollBar {
                    policy: QQC2.ScrollBar.AsNeeded
                }

                delegate: FocusScope {
                    id: notificationDelegate
                    objectName: "notificationDelegate"
                    readonly property bool actionable: model.hasDefaultAction === true
                    readonly property string sourceName: model.originName || ""
                    readonly property bool linkedIn: /^(https?:\/\/)?(www\.)?linkedin\.com(?:\/|$)/i.test(sourceName)
                    readonly property string displayIcon: linkedIn ? Qt.resolvedUrl("../icons/linkedin.svg").toString()
                        : (model.iconName || model.applicationIconName || Qt.resolvedUrl("../icons/ui/bell.svg").toString())
                    activeFocusOnTab: actionable
                    Accessible.role: actionable ? Accessible.Button : Accessible.StaticText
                    Accessible.name: titleText + ". " + bodyText
                    Accessible.onPressAction: if (actionable) root.notificationActivated(index)
                    Keys.onReturnPressed: if (actionable) root.notificationActivated(index)
                    Keys.onSpacePressed: if (actionable) root.notificationActivated(index)

                    HoverHandler {
                        id: notificationHover
                        cursorShape: notificationDelegate.actionable ? Qt.PointingHandCursor : Qt.ArrowCursor
                    }

                    TapHandler {
                        parent: notificationRow
                        enabled: notificationDelegate.actionable
                        gesturePolicy: TapHandler.DragThreshold
                        onTapped: root.notificationActivated(index)
                    }

                    Rectangle {
                        anchors.fill: parent
                        color: NotchStyle.text
                        opacity: notificationDelegate.activeFocus ? 0.10
                            : (notificationDelegate.actionable && notificationHover.hovered ? 0.06 : 0)
                    }
                    readonly property string titleText: summary || applicationName || i18n("Notification")
                    readonly property string bodyText: body || ""

                    width: notificationList.width
                    implicitHeight: Math.max(root.iconSize, textColumn.implicitHeight) + root.verticalPadding * 2
                    height: implicitHeight

                    NotchButton {
                        objectName: "checkNotificationButton"
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.rightMargin: root.horizontalPadding
                        anchors.topMargin: root.verticalPadding
                        width: 28
                        height: 28
                        text: i18n("Mark as checked")
                        glyph: "check"
                        onClicked: root.notificationChecked(index)
                    }

                    RowLayout {
                        id: notificationRow
                        x: root.horizontalPadding
                        y: root.verticalPadding
                        width: parent.width - root.horizontalPadding * 2 - 42
                        spacing: root.contentSpacing

                        Rectangle {
                            Layout.preferredWidth: root.iconSize
                            Layout.preferredHeight: root.iconSize
                            radius: root.iconSize / 2
                            color: NotchStyle.raised

                            Image {
                                anchors.fill: parent
                                visible: notificationDelegate.linkedIn
                                source: Qt.resolvedUrl("../icons/linkedin.svg")
                                fillMode: Image.PreserveAspectFit
                            }
                            Kirigami.Icon {
                                anchors.fill: parent
                                anchors.margins: 4
                                visible: !notificationDelegate.linkedIn && (!!model.iconName || !!model.applicationIconName)
                                source: notificationDelegate.displayIcon
                                color: NotchStyle.text
                            }
                            NotchIcon {
                                anchors.fill: parent
                                anchors.margins: 4
                                visible: !notificationDelegate.linkedIn && !model.iconName && !model.applicationIconName
                                name: "bell"
                            }
                        }

                        ColumnLayout {
                            id: textColumn
                            Layout.fillWidth: true
                            spacing: 1

                            PlasmaComponents.Label {
                                visible: notificationDelegate.sourceName !== ""
                                Layout.fillWidth: true
                                text: notificationDelegate.sourceName
                                color: NotchStyle.muted
                                font.pixelSize: 10
                                elide: Text.ElideRight
                                textFormat: Text.PlainText
                            }

                            PlasmaComponents.Label {
                                Layout.fillWidth: true
                                text: notificationDelegate.titleText
                                color: NotchStyle.text
                                font.pixelSize: 14
                                font.weight: Font.DemiBold
                                wrapMode: Text.WordWrap
                            }

                            PlasmaComponents.Label {
                                visible: notificationDelegate.bodyText !== ""
                                Layout.fillWidth: true
                                text: notificationDelegate.bodyText
                                color: NotchStyle.secondary
                                font.pixelSize: 12
                                wrapMode: Text.WordWrap
                            }
                        }
                    }
                }
            }
        }
    }
}
