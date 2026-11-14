import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.private.battery
import org.kde.plasma.private.batterymonitor

RowLayout {
    id: root

    spacing: 6

    BatteryControlModel {
        id: batteryModel
    }

    PowerProfilesControl {
        id: powerProfiles
    }

    readonly property bool hasBattery: batteryModel.hasBatteries
    readonly property bool pluggedIn: batteryModel.pluggedIn
    readonly property bool charging: pluggedIn && batteryModel.state === BatteryControlModel.Charging
    readonly property bool batterySaverActive: powerProfiles.isPowerProfileDaemonInstalled
        && powerProfiles.activeProfile === "power-saver"
    readonly property string percentText: hasBattery ? i18n("%1%", batteryModel.percent) : i18n("No battery")
    readonly property string iconName: root.charging ? "battery-charging" : !root.hasBattery ? "plug"
        : batteryModel.percent > 65 ? "battery-full" : batteryModel.percent > 20 ? "battery-half" : "battery-low"
    readonly property color iconColor: !root.hasBattery ? NotchStyle.muted
        : batteryModel.percent <= 20 ? NotchStyle.warning : NotchStyle.success

    NotchIcon {
        implicitWidth: 20
        implicitHeight: 20
        name: root.iconName
        color: root.iconColor
    }

    PlasmaComponents.Label {
        text: root.percentText
        color: NotchStyle.text
        font.pixelSize: 14
        font.weight: Font.DemiBold
        Layout.alignment: Qt.AlignVCenter
    }
}
