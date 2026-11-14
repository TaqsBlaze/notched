import QtQuick
import QtQuick.Controls as QQC2

QQC2.AbstractButton {
    id: root
    property string glyph: "settings"
    property bool selected: false
    property bool destructive: false
    property bool compact: true
    property bool inlineLabel: false
    implicitWidth: inlineLabel ? labelMetrics.advanceWidth + 48 : compact ? 34 : 96
    implicitHeight: compact ? 34 : 54
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    Accessible.name: text
    Accessible.role: Accessible.Button
    Accessible.description: selected ? qsTr("Active") : ""

    TextMetrics {
        id: labelMetrics
        text: root.text
        font.pixelSize: 11
    }

    background: Rectangle {
        radius: root.compact ? 11 : 13
        color: root.down ? NotchStyle.hover : root.selected ? NotchStyle.accentSurface : root.hovered ? NotchStyle.raised : "transparent"
        border.width: root.visualFocus || root.selected ? 1 : 0
        border.color: root.visualFocus ? NotchStyle.accent : NotchStyle.border
        Behavior on color {
            ColorAnimation {
                duration: NotchStyle.fast
            }
        }
    }
    contentItem: Item {
        opacity: root.enabled ? 1 : 0.35
        NotchIcon {
            anchors.horizontalCenter: root.inlineLabel ? undefined : parent.horizontalCenter
            x: root.inlineLabel ? 8 : 0
            anchors.verticalCenter: root.compact ? parent.verticalCenter : undefined
            y: root.compact ? 0 : 5
            name: root.glyph
            color: root.destructive ? NotchStyle.danger : root.selected ? NotchStyle.accent : NotchStyle.text
            width: 20
            height: 20
        }
        Text {
            visible: !root.compact || root.inlineLabel
            anchors.horizontalCenter: root.inlineLabel ? undefined : parent.horizontalCenter
            x: root.inlineLabel ? 35 : 0
            anchors.verticalCenter: root.inlineLabel ? parent.verticalCenter : undefined
            anchors.bottom: root.inlineLabel ? undefined : parent.bottom
            anchors.bottomMargin: 3
            text: root.text
            color: root.destructive ? NotchStyle.danger : NotchStyle.secondary
            font.pixelSize: root.inlineLabel ? 11 : 10
            font.weight: Font.Medium
        }
    }
    QQC2.ToolTip.text: text
    QQC2.ToolTip.visible: hovered && compact && !inlineLabel
    QQC2.ToolTip.delay: 500
}
