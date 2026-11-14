import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2

import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.private.mpris as Mpris

Item {
    id: root

    anchors.fill: parent

    property var player: mprisModel.currentPlayer

    readonly property bool hasPlayer: player !== null && player !== undefined
    readonly property bool isPlaying: hasPlayer && player.playbackStatus === Mpris.PlaybackStatus.Playing
    readonly property bool canPrevious: hasPlayer && player.canGoPrevious
    readonly property bool canPlayPause: hasPlayer && player.canControl
    readonly property bool canNext: hasPlayer && player.canGoNext
    readonly property string trackTitle: hasPlayer && player.track ? player.track : i18n("No media playing")
    readonly property string trackArtist: hasPlayer && player.artist ? player.artist : (hasPlayer ? player.identity : i18n("Waiting for playback"))
    readonly property string albumTitle: hasPlayer && player.album ? player.album : ""
    readonly property string playPauseIcon: isPlaying ? "pause" : "play"
    readonly property string fallbackArtIcon: hasPlayer && player.iconName ? player.iconName : "media-playback-start"

    Mpris.Mpris2Model {
        id: mprisModel
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 12

        Item {
            Layout.preferredWidth: 56
            Layout.preferredHeight: 56

            Rectangle {
                anchors.fill: parent
                radius: 10
                color: NotchStyle.raised
                clip: true

                Image {
                    anchors.fill: parent
                    source: root.hasPlayer ? root.player.artUrl : ""
                    fillMode: Image.PreserveAspectCrop
                    visible: source !== ""
                    asynchronous: true
                }

                NotchIcon {
                    anchors.centerIn: parent
                    implicitWidth: 28
                    implicitHeight: 28
                    name: "music"
                    color: NotchStyle.accent
                    visible: !root.hasPlayer || root.player.artUrl === ""
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            PlasmaComponents.Label {
                text: root.trackTitle
                color: NotchStyle.text
                font.pixelSize: 15
                font.weight: Font.DemiBold
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

            PlasmaComponents.Label {
                text: root.trackArtist
                color: NotchStyle.secondary
                font.pixelSize: 12
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

            PlasmaComponents.Label {
                visible: root.albumTitle !== ""
                text: root.albumTitle
                color: NotchStyle.muted
                font.pixelSize: 11
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
        }

        RowLayout {
            spacing: 8
            Layout.alignment: Qt.AlignVCenter

            NotchButton {
                enabled: root.canPrevious
                glyph: "previous"
                text: i18n("Previous track")
                onClicked: if (root.hasPlayer) root.player.Previous()
            }

            NotchButton {
                enabled: root.canPlayPause
                glyph: root.playPauseIcon
                text: root.isPlaying ? i18n("Pause") : i18n("Play")
                onClicked: if (root.hasPlayer) root.player.PlayPause()
            }

            NotchButton {
                enabled: root.canNext
                glyph: "next"
                text: i18n("Next track")
                onClicked: if (root.hasPlayer) root.player.Next()
            }
        }
    }
}
