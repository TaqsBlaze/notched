import QtQuick
import QtMultimedia

Item {
    id: root
    visible: false
    property url source: Qt.resolvedUrl("../sounds/notification.mp3")
    property real volume: 0.5
    readonly property int mediaStatus: player.mediaStatus
    readonly property int playbackState: player.playbackState

    AudioOutput {
        id: output
        volume: root.volume
    }
    MediaPlayer {
        id: player
        source: root.source
        audioOutput: output
        onErrorOccurred: (error, message) => console.warn("Notched notification sound:", message)
    }
    function play() {
        // Restart a single player for bursts instead of stacking overlapping sounds.
        player.stop();
        player.play();
    }
}
