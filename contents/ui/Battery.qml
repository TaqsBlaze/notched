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
    readonly property string iconName: {
        if (!hasBattery) {
            return "battery-missing";
        }

        const percent = batteryModel.percent;
        let baseName;
        if (percent >= 95) {
            baseName = "battery-100";
        } else if (percent >= 85) {
            baseName = "battery-090";
        } else if (percent >= 75) {
            baseName = "battery-080";
        } else if (percent >= 65) {
            baseName = "battery-070";
        } else if (percent >= 55) {
            baseName = "battery-060";
        } else if (percent >= 45) {
            baseName = "battery-050";
        } else if (percent >= 35) {
            baseName = "battery-040";
        } else if (percent >= 25) {
            baseName = "battery-030";
        } else if (percent >= 15) {
            baseName = "battery-020";
        } else if (percent > 5) {
            baseName = "battery-010";
        } else {
            baseName = "battery-000";
        }

        if (pluggedIn) {
            baseName += "-charging";
        }

        return baseName;
    }

    readonly property string iconColor: {
        if (batterySaverActive) {
            return "#f59e0b";
        }

        if (!hasBattery) {
            return "white";
        }

        const percent = batteryModel.percent;
        if (percent > 60) {
            return "#2bef73";
        }
        if (percent > 40) {
            return "#facc15";
        }
        if (percent > 20) {
            return "#fb923c";
        }
        if (percent > 5) {
            return "#ef4444";
        }
        return "#b91c1c";
    }

    Kirigami.Icon {
        implicitWidth: 20
        implicitHeight: 20
        source: root.iconName
        color: root.iconColor
    }

    PlasmaComponents.Label {
        text: root.charging ? i18n("⚡ %1", root.percentText) : root.percentText
        color: "white"
        font.pixelSize: 14
        font.weight: Font.DemiBold
        Layout.alignment: Qt.AlignVCenter
    }
}
