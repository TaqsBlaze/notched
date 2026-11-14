import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami

KCM.SimpleKCM {
    id: root

    property alias cfg_playNotificationSound: notificationSound.checked
    property alias cfg_showBrightness: showBrightness.checked
    property alias cfg_showVolume: showVolume.checked
    property alias cfg_showPower: showPower.checked
    property alias cfg_showBattery: showBattery.checked
    property alias cfg_showMedia: showMedia.checked
    property alias cfg_showNetwork: showNetwork.checked
    property alias cfg_showNotifications: showNotifications.checked
    property alias cfg_notchOpacity: opacitySlider.value

    Kirigami.FormLayout {
        QQC2.CheckBox { id: showBrightness; text: i18n("Show brightness controls") }
        QQC2.CheckBox { id: showVolume; text: i18n("Show audio controls") }
        QQC2.CheckBox { id: showPower; text: i18n("Show power controls") }

        QQC2.CheckBox {
            id: showBattery
            text: i18n("Show battery")
        }

        QQC2.CheckBox {
            id: showNetwork
            text: i18n("Show network")
        }

        QQC2.CheckBox {
            id: showMedia
            text: i18n("Show media player")
        }

        QQC2.CheckBox {
            id: showNotifications
            text: i18n("Show notifications")
        }

        QQC2.CheckBox {
            id: notificationSound
            text: i18n("Play notification sound")
            enabled: showNotifications.checked
        }

        QQC2.Slider {
            id: opacitySlider
            from: 0.4
            to: 1.0
            stepSize: 0.01
            value: 0.85
            Kirigami.FormData.label: i18n("Background opacity")
            Layout.fillWidth: true
        }
    }
}
