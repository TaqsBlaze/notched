import QtQuick
import org.kde.kitemmodels as KItemModels
import org.kde.plasma.private.brightnesscontrolplugin as Brightness
import org.kde.plasma.private.battery as BatteryData
import org.kde.plasma.private.batterymonitor as PowerData
import org.kde.plasma.private.volume as Audio
import org.kde.plasma.private.sessions as Sessions
import org.kde.kcmutils as KCM
import "ControlMath.js" as ControlMath

Item {
    id: root
    visible: false

    Brightness.ScreenBrightnessControl {
        id: brightness
        isSilent: true
    }
    BatteryData.BatteryControlModel {
        id: battery
    }
    PowerData.PowerProfilesControl {
        id: profiles
        isSilent: true
    }
    Audio.SinkModel {
        id: sinks
    }
    Audio.PulseObjectFilterModel {
        id: outputs
        sourceModel: sinks
        filterOutInactiveDevices: true
    }
    Sessions.SessionManagement {
        id: session
    }

    readonly property var displays: brightness.displays
    readonly property bool brightnessAvailable: brightness.isBrightnessAvailable
    readonly property var outputDevices: outputs
    readonly property var sink: Audio.PreferredDevice.sink
    readonly property var microphone: Audio.PreferredDevice.source
    readonly property bool audioAvailable: sink !== null && sink !== undefined && sink.name !== "auto_null"
    readonly property bool microphoneAvailable: microphone !== null && microphone !== undefined
    readonly property int volumePercent: audioAvailable ? ControlMath.percent(sink.volume, Audio.PulseAudio.NormalVolume) : 0
    readonly property bool muted: audioAvailable && sink.muted
    readonly property bool microphoneMuted: microphoneAvailable && microphone.muted
    readonly property string outputName: audioAvailable ? sink.description : i18n("No audio output")
    property int outputRevision: 0
    readonly property int outputIndex: {
        const revision = outputRevision;
        if (!audioAvailable)
            return -1;
        for (let row = 0; row < outputs.rowCount(); ++row) {
            if (outputs.data(outputs.index(row, 0), outputs.KItemModels.KRoleNames.role("PulseObject")) === sink)
                return row;
        }
        return -1;
    }

    readonly property bool hasBattery: battery.hasBatteries
    readonly property int batteryPercent: battery.percent
    readonly property bool pluggedIn: battery.pluggedIn
    readonly property bool charging: battery.state === BatteryData.BatteryControlModel.Charging
    readonly property real remainingMsec: battery.smoothedRemainingMsec || battery.remainingMsec
    readonly property int chargeLimit: battery.chargeStopThreshold
    readonly property string batteryStatus: !hasBattery ? i18n("Running on AC power") : charging ? i18n("Charging") : pluggedIn ? i18n("Plugged in") : i18n("On battery")
    readonly property string remainingText: {
        if (!hasBattery || remainingMsec <= 0)
            return "";
        const minutes = Math.round(remainingMsec / 60000);
        const duration = minutes >= 60 ? i18n("%1h %2m", Math.floor(minutes / 60), minutes % 60) : i18n("%1 min", minutes);
        return charging ? i18n("%1 until full", duration) : pluggedIn ? "" : i18n("%1 remaining", duration);
    }
    readonly property var availableProfiles: profiles.profiles
    readonly property string activeProfile: profiles.activeProfile
    readonly property string profileError: profiles.profileError
    readonly property string performanceInhibition: profiles.inhibitionReason
    readonly property bool canLock: session.canLock
    readonly property bool canSleep: session.canSuspend
    readonly property bool canRestart: session.canReboot
    readonly property bool canShutdown: session.canShutdown

    Connections {
        target: outputs
        function onRowsInserted() {
            root.outputRevision++;
        }
        function onRowsRemoved() {
            root.outputRevision++;
        }
        function onDataChanged() {
            root.outputRevision++;
        }
        function onModelReset() {
            root.outputRevision++;
        }
    }

    function setDisplayBrightness(displayName, percent) {
        if (!brightnessAvailable || !Number.isFinite(percent))
            return;
        const model = brightness.displays;
        for (let row = 0; row < model.rowCount(); ++row) {
            const index = model.index(row, 0);
            if (model.data(index, model.KItemModels.KRoleNames.role("displayName")) !== displayName)
                continue;
            const max = model.data(index, model.KItemModels.KRoleNames.role("maxBrightness"));
            if (max > 0)
                brightness.setBrightness(displayName, Math.max(1, Math.round(ControlMath.clamp(percent, 1, 100) * max / 100)));
            return;
        }
    }
    function setVolume(percent) {
        if (!audioAvailable || !Number.isFinite(percent))
            return;
        const bounded = ControlMath.clamp(percent, 0, 100);
        sink.volume = ControlMath.rawVolume(bounded, Audio.PulseAudio.NormalVolume);
        sink.muted = bounded <= 0;
    }
    function toggleMute() {
        if (audioAvailable)
            sink.muted = !sink.muted;
    }
    function toggleMicrophone() {
        if (microphoneAvailable)
            microphone.muted = !microphone.muted;
    }
    function selectOutput(row) {
        if (row < 0 || row >= outputs.rowCount())
            return;
        const device = outputs.data(outputs.index(row, 0), outputs.KItemModels.KRoleNames.role("PulseObject"));
        if (device && device.name !== "auto_null")
            device.default = true;
    }
    function setProfile(profile) {
        if (availableProfiles.indexOf(profile) < 0 || (profile === "performance" && performanceInhibition !== ""))
            return;
        profiles.setProfile(profile);
    }
    function openBatterySettings() {
        KCM.KCMLauncher.openSystemSettings("kcm_powerdevilprofilesconfig");
    }
    function performPowerAction(action) {
        if (action === "lock" && canLock)
            session.lock();
        else if (action === "sleep" && canSleep)
            session.suspend();
        else if (action === "restart" && canRestart)
            session.requestReboot(Sessions.SessionManagement.ConfirmationMode.ForcePrompt);
        else if (action === "shutdown" && canShutdown)
            session.requestShutdown(Sessions.SessionManagement.ConfirmationMode.ForcePrompt);
    }
}
