import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.private.battery

RowLayout {
    id: root

    spacing: 6

    BatteryControlModel {
        id: batteryModel
    }

    readonly property bool hasBattery: batteryModel.hasBatteries
    readonly property bool pluggedIn: batteryModel.pluggedIn
    readonly property bool charging: pluggedIn && batteryModel.state === BatteryControlModel.Charging
    readonly property bool lowBattery: hasBattery && batteryModel.percent <= 15 && !pluggedIn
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

    Kirigami.Icon {
        implicitWidth: 20
        implicitHeight: 20
        source: root.lowBattery ? "battery-caution" : root.iconName
        color: root.lowBattery ? "#f59e0b" : (root.charging ? "#2bef73" : "white")
    }

    PlasmaComponents.Label {
        anchors.centerIn: parent
        text: root.charging ? i18n("⚡ %1", root.percentText) : root.lowBattery ? i18n("⚠ %1", root.percentText) : root.percentText
        color: "white"
        font.pixelSize: 14
        font.weight: Font.DemiBold
        Layout.alignment: Qt.AlignVCenter
    }
}
