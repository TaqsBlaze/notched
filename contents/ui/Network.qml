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

        for (let i = 0; i < networkInstantiator.count; ++i) {
            const entry = networkInstantiator.objectAt(i);
            if (!entry) {
                continue;
            }

            if (entry.entryType === PlasmaNM.Enums.Wireless
                && entry.entryConnectionState === PlasmaNM.Enums.Activated) {
                name = entry.entrySsid || entry.entryName || "";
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

    readonly property string iconName: {
        let base = connectionIconProvider.connectionIcon || connectionIconProvider.connectionTooltipIcon || "network-offline";
        if (!base.endsWith("-symbolic")) {
            base += "-symbolic";
        }
        return base;
    }

    Component.onCompleted: root.refreshActiveWirelessName()

    Instantiator {
        id: networkInstantiator
        model: networkModel
        delegate: QtObject {
            readonly property string entryName: name || ""
            readonly property string entrySsid: ssid || ""
            readonly property int entryConnectionState: connectionState
            readonly property int entryType: type
        }

        onObjectAdded: root.refreshActiveWirelessName()
        onObjectRemoved: root.refreshActiveWirelessName()
        onCountChanged: root.refreshActiveWirelessName()
    }

    Kirigami.Icon {
        implicitWidth: 20
        implicitHeight: 20
        source: root.iconName
        color: root.offline ? "#f62323" : (root.limited ? "#f59e0b" : (root.greatConnection ? "#2bef73" : "#81f354"))
    }

    PlasmaComponents.Label {
        text: root.connectionText
        color: "white"
        font.pixelSize: 14
        font.weight: Font.DemiBold
        elide: Text.ElideRight
        Layout.maximumWidth: 140
        Layout.alignment: Qt.AlignVCenter
    }
}
