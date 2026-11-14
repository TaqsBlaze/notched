import QtQuick
import QtQuick.Window
import QtQuick.Controls.impl as ControlsImpl

Item {
    id: root
    property string name: "bell"
    property color color: NotchStyle.text
    implicitWidth: 22
    implicitHeight: 22
    Accessible.ignored: true

    // Keep the image's theme name empty: bundled SVGs must never be replaced
    // by similarly named desktop-theme icons.
    ControlsImpl.IconImage {
        anchors.fill: parent
        source: Qt.resolvedUrl("../icons/ui/" + root.name + ".svg")
        sourceSize: Qt.size(root.width * root.Screen.devicePixelRatio, root.height * root.Screen.devicePixelRatio)
        color: root.color
        fillMode: Image.PreserveAspectFit
        smooth: true
    }
}
