import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.networkmanagement as PlasmaNM
import org.kde.networkmanager as NMQt

RowLayout {
    id: root

    spacing: 6

    PlasmaNM.EnabledConnections {
        id: enabledConnections
    }

    PlasmaNM.AvailableDevices {
        id: availableDevices
    }

    PlasmaNM.NetworkStatus {
        id: networkStatus
    }

    PlasmaNM.ConnectionIcon {
        id: connectionIconProvider
        connectivity: networkStatus.connectivity
    }

    readonly property bool offline: networkStatus.connectivity === NMQt.NetworkManager.Disconnected
    readonly property bool limited: networkStatus.connectivity === NMQt.NetworkManager.Limited
    readonly property string connectionText: {
        if (offline) {
            return i18n("Offline");
        }

        if (networkStatus.activeConnections.length > 0) {
            return networkStatus.activeConnections;
        }

        if (availableDevices.wirelessDeviceAvailable || availableDevices.wiredDeviceAvailable || availableDevices.modemDeviceAvailable) {
            return i18n("Connected");
        }

        return i18n("No network");
    }

    readonly property string iconName: {
        let base = connectionIconProvider.connectionIcon || connectionIconProvider.connectionTooltipIcon || "network-offline";
        if (!base.endsWith("-symbolic")) {
            base += "-symbolic";
        }
        return base;
    }

    Kirigami.Icon {
        implicitWidth: 20
        implicitHeight: 20
        source: root.iconName
        color: root.offline ? "#f62323" : (root.limited ? "#f59e0b" : "#81f354")
    }

    PlasmaComponents.Label {
        anchors.centerIn: parent
        text: root.connectionText
        color: "white"
        font.pixelSize: 14
        font.weight: Font.DemiBold
        elide: Text.ElideRight
        Layout.maximumWidth: 140
        Layout.alignment: Qt.AlignVCenter
    }
}
