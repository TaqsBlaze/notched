import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.networkmanagement as PlasmaNM
import org.kde.networkmanager as NMQt

RowLayout {
    id: root

    property bool compact: false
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

    PlasmaNM.NetworkModel {
        id: networkModel
    }

    PlasmaNM.ConnectionIcon {
        id: connectionIconProvider
        connectivity: networkStatus.connectivity
    }

    readonly property bool offline: networkStatus.connectivity === NMQt.NetworkManager.Disconnected
    readonly property bool limited: networkStatus.connectivity === NMQt.NetworkManager.Portal
        || networkStatus.connectivity === NMQt.NetworkManager.Limited
    readonly property bool greatConnection: networkStatus.connectivity === NMQt.NetworkManager.Full
    property string activeWirelessName: ""

    function refreshActiveWirelessName() {
        let name = "";

        for (let row = 0; row < networkModel.rowCount(); ++row) {
            const idx = networkModel.index(row, 0);
            if (networkModel.data(idx, PlasmaNM.NetworkModel.TypeRole) === PlasmaNM.Enums.Wireless
                && networkModel.data(idx, PlasmaNM.NetworkModel.ConnectionStateRole) === PlasmaNM.Enums.Activated) {
                name = networkModel.data(idx, PlasmaNM.NetworkModel.SsidRole)
                    || networkModel.data(idx, PlasmaNM.NetworkModel.NameRole) || "";
                break;
            }
        }

        root.activeWirelessName = name;
    }
    readonly property string connectionText: {
        if (offline) {
            return i18n("Offline");
        }

        if (root.activeWirelessName !== "") {
            return i18n("Wi-Fi: \"%1\"", root.activeWirelessName);
        }

        if (networkStatus.activeConnections && networkStatus.activeConnections.length > 0) {
            return networkStatus.activeConnections;
        }

        if (availableDevices.wirelessDeviceAvailable || availableDevices.wiredDeviceAvailable || availableDevices.modemDeviceAvailable) {
            return i18n("Connected");
        }

        return i18n("No network");
    }

    readonly property string iconName: root.offline ? "wifi-off"
        : root.activeWirelessName !== "" || !availableDevices.wiredDeviceAvailable ? "wifi" : "ethernet"

    Component.onCompleted: root.refreshActiveWirelessName()
    Connections {
        target: networkModel
        function onRowsInserted() { Qt.callLater(root.refreshActiveWirelessName); }
        function onRowsRemoved() { Qt.callLater(root.refreshActiveWirelessName); }
        function onDataChanged() { Qt.callLater(root.refreshActiveWirelessName); }
        function onModelReset() { Qt.callLater(root.refreshActiveWirelessName); }
    }

    NotchIcon {
        implicitWidth: root.compact ? 16 : 20
        implicitHeight: implicitWidth
        name: root.iconName
        color: root.offline ? NotchStyle.muted : root.limited ? NotchStyle.warning : NotchStyle.accent
    }

    PlasmaComponents.Label {
        text: root.connectionText
        color: NotchStyle.secondary
        font.pixelSize: root.compact ? 11 : 14
        font.weight: Font.DemiBold
        elide: Text.ElideRight
        Layout.maximumWidth: root.compact ? 230 : 140
        Layout.alignment: Qt.AlignVCenter
    }
}
