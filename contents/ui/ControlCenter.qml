import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import "ControlMath.js" as ControlMath

Item {
    id: root
    required property var controller
    property bool showBrightness: true
    property bool showVolume: true
    property bool showBattery: true
    property bool showPower: true
    property bool showNetwork: true
    property int maximumHeight: 720
    property string pendingAction: ""
    signal closed
    signal nextView

    implicitWidth: 424
    implicitHeight: Math.min(maximumHeight, content.implicitHeight + 36)
    width: implicitWidth
    height: implicitHeight
    onVisibleChanged: if (!visible)
        pendingAction = ""

    component Heading: Text {
        color: NotchStyle.secondary
        font.pixelSize: 10
        font.letterSpacing: 1.2
        font.weight: Font.DemiBold
    }
    component Card: Rectangle {
        color: NotchStyle.surface
        radius: NotchStyle.cardRadius
        border.width: 1
        border.color: NotchStyle.subtleBorder
        Layout.fillWidth: true
    }

    Flickable {
        objectName: "controlViewport"
        anchors.fill: parent
        contentWidth: width
        contentHeight: content.implicitHeight + 36
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        interactive: contentHeight > height
        QQC2.ScrollBar.vertical: QQC2.ScrollBar {
            policy: QQC2.ScrollBar.AsNeeded
            contentItem: Rectangle {
                implicitWidth: 3
                radius: 1.5
                color: NotchStyle.muted
            }
        }

        ColumnLayout {
            id: content
            x: 18
            y: 18
            width: parent.width - 36
            spacing: 14

            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                QQC2.AbstractButton {
                    objectName: "controlHeaderButton"
                    Layout.fillWidth: true
                    implicitHeight: 34
                    hoverEnabled: true
                    focusPolicy: Qt.StrongFocus
                    Accessible.name: i18n("Control centre · next view")
                    onClicked: root.nextView()
                    background: Rectangle {
                        radius: 11
                        color: parent.hovered ? NotchStyle.surface : "transparent"
                        border.width: parent.visualFocus ? 1 : 0
                        border.color: NotchStyle.accent
                    }
                    contentItem: RowLayout {
                        spacing: 10
                        Rectangle {
                            width: 34
                            height: 34
                            radius: 11
                            color: NotchStyle.accentSurface
                            NotchIcon {
                                anchors.centerIn: parent
                                name: "settings"
                                color: NotchStyle.accent
                                width: 20
                                height: 20
                            }
                        }
                        ColumnLayout {
                            spacing: 1
                            Text {
                                text: i18n("Control centre")
                                color: NotchStyle.text
                                font.pixelSize: 16
                                font.weight: Font.DemiBold
                            }
                            Text {
                                text: i18n("Display · sound · energy")
                                color: NotchStyle.muted
                                font.pixelSize: 10
                            }
                        }
                        Item {
                            Layout.fillWidth: true
                        }
                    }
                }
                NotchButton {
                    glyph: "arrow-right"
                    text: i18n("Next view")
                    onClicked: root.nextView()
                }
                NotchButton {
                    glyph: "close"
                    text: i18n("Close controls")
                    onClicked: root.closed()
                }
            }

            RowLayout {
                visible: root.showNetwork || root.showBattery
                Layout.fillWidth: true
                spacing: 8
                Network {
                    visible: root.showNetwork
                    Layout.fillWidth: true
                    Layout.maximumWidth: 250
                    compact: true
                }
                Item {
                    Layout.fillWidth: true
                }
                RowLayout {
                    visible: root.showBattery
                    spacing: 5
                    NotchIcon {
                        name: root.controller.pluggedIn ? "plug" : "battery-half"
                        width: 16
                        height: 16
                        color: NotchStyle.muted
                    }
                    Text {
                        text: root.controller.hasBattery ? root.controller.batteryPercent + "%" : i18n("AC")
                        color: NotchStyle.secondary
                        font.pixelSize: 11
                    }
                }
            }

            Card {
                id: slidersCard
                visible: root.showBrightness || root.showVolume
                implicitHeight: sliders.implicitHeight + 24
                ColumnLayout {
                    id: sliders
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 12

                    Repeater {
                        model: root.showBrightness ? root.controller.displays : null
                        delegate: ColumnLayout {
                            required property string displayName
                            required property string label
                            required property int brightness
                            required property int maxBrightness
                            Layout.fillWidth: true
                            spacing: 3
                            RowLayout {
                                Layout.fillWidth: true
                                NotchIcon {
                                    name: "sun"
                                    width: 19
                                    height: 19
                                    color: NotchStyle.accent
                                }
                                Text {
                                    text: i18n("Brightness")
                                    color: NotchStyle.text
                                    font.pixelSize: 12
                                    font.weight: Font.Medium
                                }
                                Text {
                                    visible: label !== ""
                                    text: label
                                    color: NotchStyle.muted
                                    font.pixelSize: 10
                                    Layout.fillWidth: true
                                    elide: Text.ElideRight
                                }
                                Text {
                                    text: ControlMath.percent(brightness, maxBrightness) + "%"
                                    color: NotchStyle.secondary
                                    font.pixelSize: 11
                                }
                            }
                            NotchSlider {
                                objectName: "brightnessSlider"
                                Layout.fillWidth: true
                                from: 1
                                value: ControlMath.percent(brightness, maxBrightness)
                                enabled: maxBrightness > 0 && root.controller.brightnessAvailable
                                Accessible.name: i18n("Brightness of %1", label)
                                onMoved: root.controller.setDisplayBrightness(displayName, value)
                            }
                        }
                    }

                    RowLayout {
                        visible: root.showBrightness && !root.controller.brightnessAvailable
                        NotchIcon {
                            name: "sun"
                            color: NotchStyle.muted
                            width: 19
                            height: 19
                        }
                        Text {
                            text: i18n("Brightness unavailable on this display")
                            color: NotchStyle.muted
                            font.pixelSize: 11
                        }
                    }

                    Rectangle {
                        visible: root.showBrightness && root.showVolume
                        Layout.fillWidth: true
                        height: 1
                        color: NotchStyle.subtleBorder
                    }

                    ColumnLayout {
                        visible: root.showVolume
                        Layout.fillWidth: true
                        spacing: 2
                        RowLayout {
                            Layout.fillWidth: true
                            NotchButton {
                                objectName: "muteButton"
                                glyph: root.controller.muted ? "mute" : root.controller.volumePercent < 35 ? "volume-low" : "volume"
                                text: root.controller.muted ? i18n("Unmute output") : i18n("Mute output")
                                selected: root.controller.muted
                                enabled: root.controller.audioAvailable
                                implicitWidth: 28
                                implicitHeight: 28
                                onClicked: root.controller.toggleMute()
                            }
                            Text {
                                text: i18n("Volume")
                                color: NotchStyle.text
                                font.pixelSize: 12
                                font.weight: Font.Medium
                            }
                            Item {
                                Layout.fillWidth: true
                            }
                            Text {
                                text: !root.controller.audioAvailable ? i18n("Unavailable") : root.controller.muted ? i18n("Muted") : root.controller.volumePercent + "%"
                                color: NotchStyle.secondary
                                font.pixelSize: 11
                            }
                        }
                        NotchSlider {
                            objectName: "volumeSlider"
                            Layout.fillWidth: true
                            enabled: root.controller.audioAvailable
                            value: root.controller.volumePercent
                            Accessible.name: i18n("Output volume")
                            onMoved: root.controller.setVolume(value)
                        }
                        RowLayout {
                            Layout.fillWidth: true
                            NotchIcon {
                                name: "headphones"
                                color: NotchStyle.muted
                                width: 15
                                height: 15
                            }
                            QQC2.ComboBox {
                                objectName: "outputSelector"
                                Layout.fillWidth: true
                                implicitHeight: 28
                                model: root.controller.outputDevices
                                textRole: "Description"
                                currentIndex: root.controller.outputIndex
                                displayText: root.controller.outputName
                                enabled: root.controller.audioAvailable && count > 1
                                Accessible.name: i18n("Audio output device")
                                onActivated: index => root.controller.selectOutput(index)
                                background: Rectangle {
                                    radius: 7
                                    color: parent.hovered ? NotchStyle.raised : "transparent"
                                    border.width: parent.visualFocus ? 1 : 0
                                    border.color: NotchStyle.accent
                                }
                                contentItem: TextInput {
                                    readOnly: true
                                    selectByMouse: false
                                    clip: true
                                    text: parent.displayText
                                    color: NotchStyle.muted
                                    font.pixelSize: 10
                                    verticalAlignment: Text.AlignVCenter
                                    rightPadding: 20
                                }
                                indicator: NotchIcon {
                                    name: "chevron-down"
                                    x: parent.width - width - 3
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 14
                                    height: 14
                                    color: NotchStyle.muted
                                }
                                palette.window: NotchStyle.surface
                                palette.base: NotchStyle.surface
                                palette.text: NotchStyle.text
                                palette.buttonText: NotchStyle.text
                                palette.highlight: NotchStyle.accentSurface
                            }
                            NotchButton {
                                objectName: "microphoneButton"
                                glyph: root.controller.microphoneMuted ? "mic-off" : "microphone"
                                text: root.controller.microphoneMuted ? i18n("Unmute microphone") : i18n("Mute microphone")
                                selected: root.controller.microphoneMuted
                                enabled: root.controller.microphoneAvailable
                                implicitWidth: 28
                                implicitHeight: 28
                                onClicked: root.controller.toggleMicrophone()
                            }
                        }
                    }
                }
            }

            Card {
                visible: root.showBattery
                implicitHeight: batteryContent.implicitHeight + 24
                RowLayout {
                    id: batteryContent
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 12
                    Rectangle {
                        width: 44
                        height: 44
                        radius: 14
                        color: root.controller.hasBattery && root.controller.batteryPercent <= 20 ? "#3b3027" : NotchStyle.raised
                        NotchIcon {
                            anchors.centerIn: parent
                            width: 27
                            height: 27
                            name: root.controller.charging ? "battery-charging" : root.controller.batteryPercent > 65 ? "battery-full" : root.controller.batteryPercent > 20 ? "battery-half" : "battery-low"
                            color: root.controller.hasBattery && root.controller.batteryPercent <= 20 ? NotchStyle.warning : NotchStyle.success
                        }
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3
                        RowLayout {
                            Text {
                                text: root.controller.hasBattery ? root.controller.batteryPercent + "%" : i18n("AC power")
                                color: NotchStyle.text
                                font.pixelSize: 20
                                font.weight: Font.DemiBold
                            }
                            Text {
                                text: root.controller.batteryStatus
                                color: NotchStyle.secondary
                                font.pixelSize: 11
                            }
                        }
                        Text {
                            Layout.fillWidth: true
                            text: root.controller.remainingText || (root.controller.chargeLimit > 0 && root.controller.chargeLimit < 100 ? i18n("Charge limit · %1%", root.controller.chargeLimit) : i18n("Battery & energy settings"))
                            color: NotchStyle.muted
                            font.pixelSize: 10
                            elide: Text.ElideRight
                        }
                    }
                    NotchButton {
                        objectName: "batterySettingsButton"
                        glyph: "settings"
                        text: i18n("Battery & energy settings")
                        onClicked: {
                            root.closed();
                            root.controller.openBatterySettings();
                        }
                    }
                }
            }

            ColumnLayout {
                visible: root.showPower
                Layout.fillWidth: true
                spacing: 8
                Heading {
                    text: i18n("POWER MODE")
                }
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6
                    Repeater {
                        model: [
                            {
                                profile: "power-saver",
                                title: i18n("Save"),
                                icon: "leaf"
                            },
                            {
                                profile: "balanced",
                                title: i18n("Balanced"),
                                icon: "balanced"
                            },
                            {
                                profile: "performance",
                                title: i18n("Performance"),
                                icon: "performance"
                            }
                        ]
                        NotchButton {
                            required property var modelData
                            objectName: "profile-" + modelData.profile
                            Layout.fillWidth: true
                            compact: false
                            implicitHeight: 50
                            glyph: modelData.icon
                            text: modelData.title
                            selected: root.controller.activeProfile === modelData.profile
                            enabled: root.controller.availableProfiles.indexOf(modelData.profile) >= 0 && (modelData.profile !== "performance" || root.controller.performanceInhibition === "")
                            onClicked: root.controller.setProfile(modelData.profile)
                        }
                    }
                }
                Text {
                    visible: root.controller.profileError !== "" || root.controller.availableProfiles.length === 0 || root.controller.performanceInhibition !== ""
                    Layout.fillWidth: true
                    text: root.controller.profileError || (root.controller.performanceInhibition !== "" ? i18n("Performance is temporarily unavailable") : i18n("Power profiles are not available on this device"))
                    color: NotchStyle.warning
                    font.pixelSize: 10
                    wrapMode: Text.WordWrap
                }
                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: NotchStyle.subtleBorder
                }
                RowLayout {
                    visible: root.pendingAction === ""
                    Layout.fillWidth: true
                    spacing: 6
                    Repeater {
                        model: [
                            {
                                action: "lock",
                                title: i18n("Lock"),
                                icon: "lock",
                                available: root.controller.canLock
                            },
                            {
                                action: "sleep",
                                title: i18n("Sleep"),
                                icon: "moon",
                                available: root.controller.canSleep
                            },
                            {
                                action: "restart",
                                title: i18n("Restart"),
                                icon: "restart",
                                available: root.controller.canRestart
                            },
                            {
                                action: "shutdown",
                                title: i18n("Shut down"),
                                icon: "power",
                                available: root.controller.canShutdown
                            }
                        ]
                        NotchButton {
                            required property var modelData
                            objectName: "power-" + modelData.action
                            Layout.fillWidth: true
                            compact: false
                            implicitHeight: 48
                            glyph: modelData.icon
                            text: modelData.title
                            destructive: modelData.action === "shutdown"
                            enabled: modelData.available
                            onClicked: {
                                if (modelData.action === "sleep")
                                    root.pendingAction = "sleep";
                                else {
                                    root.closed();
                                    root.controller.performPowerAction(modelData.action);
                                }
                            }
                        }
                    }
                }
                RowLayout {
                    visible: root.pendingAction === "sleep"
                    Layout.fillWidth: true
                    Text {
                        text: i18n("Put this device to sleep?")
                        color: NotchStyle.secondary
                        font.pixelSize: 11
                        Layout.fillWidth: true
                    }
                    QQC2.Button {
                        text: i18n("Cancel")
                        onClicked: root.pendingAction = ""
                    }
                    QQC2.Button {
                        objectName: "confirmSleepButton"
                        text: i18n("Sleep")
                        onClicked: {
                            root.pendingAction = "";
                            root.closed();
                            root.controller.performPowerAction("sleep");
                        }
                    }
                }
            }
        }
    }
}
