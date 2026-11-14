import QtQuick
import QtQuick.Controls as QQC2

QQC2.Slider {
    id: root
    from: 0
    to: 100
    stepSize: 1
    implicitHeight: 34
    implicitWidth: 260
    focusPolicy: Qt.StrongFocus
    hoverEnabled: true
    Accessible.role: Accessible.Slider
    Accessible.description: Math.round(value) + "%"
    background: Rectangle {
        x: root.leftPadding
        y: root.topPadding + root.availableHeight / 2 - height / 2
        width: root.availableWidth
        height: 7
        radius: height / 2
        color: NotchStyle.raised
        Rectangle {
            width: root.visualPosition * parent.width
            height: parent.height
            radius: height / 2
            color: root.enabled ? NotchStyle.accent : NotchStyle.muted
        }
    }
    handle: Rectangle {
        id: knob
        x: root.leftPadding + root.visualPosition * (root.availableWidth - width)
        y: root.topPadding + root.availableHeight / 2 - height / 2
        width: 17
        height: 17
        radius: 8.5
        color: root.enabled ? NotchStyle.text : NotchStyle.muted
        border.width: root.visualFocus ? 3 : 2
        border.color: root.visualFocus ? NotchStyle.accent : NotchStyle.surface
        scale: root.enabled && (knobHover.hovered || root.pressed) ? 1.2 : 1
        Behavior on scale {
            NumberAnimation {
                duration: NotchStyle.fast
                easing.type: Easing.OutCubic
            }
        }
        HoverHandler {
            id: knobHover
            enabled: root.enabled
        }
    }
}
