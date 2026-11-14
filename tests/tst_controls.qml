import QtQuick
import QtTest
import "../contents/ui" as Notched
import "../contents/ui/ControlMath.js" as ControlMath

Item {
    width: 540
    height: 850
    function i18n(text) {
        const values = arguments;
        return text.replace(/%(\d+)/g, (match, number) => values[Number(number)]);
    }
    ListModel { id: screens }
    QtObject {
        id: controller
        property var displays: screens
        property bool brightnessAvailable: true
        property bool audioAvailable: true
        property int volumePercent: 55
        property bool muted: false
        property bool microphoneAvailable: true
        property bool microphoneMuted: false
        property var outputDevices: [{Description: "Laptop speakers"}, {Description: "USB headphones"}]
        property int outputIndex: 0
        property string outputName: "Laptop speakers"
        property bool hasBattery: true
        property int batteryPercent: 78
        property bool pluggedIn: true
        property bool charging: true
        property string batteryStatus: "Charging"
        property string remainingText: "32 min until full"
        property int chargeLimit: 80
        property var availableProfiles: ["power-saver", "balanced", "performance"]
        property string activeProfile: "balanced"
        property string profileError: ""
        property string performanceInhibition: ""
        property bool canLock: true
        property bool canSleep: true
        property bool canRestart: true
        property bool canShutdown: true
        property var calls: []
        function setDisplayBrightness(name, percent) {
            calls.push({action: "brightness", name: name, value: percent});
            screens.setProperty(0, "brightness", Math.round(percent * 10));
        }
        function setVolume(percent) { calls.push({action: "volume", value: percent}); volumePercent = percent; }
        function toggleMute() { muted = !muted; }
        function toggleMicrophone() { microphoneMuted = !microphoneMuted; }
        function selectOutput(row) { outputIndex = row; outputName = outputDevices[row].Description; }
        function setProfile(profile) { activeProfile = profile; }
        function openBatterySettings() { calls.push({action: "battery-settings"}); }
        function performPowerAction(action) { calls.push({action: action}); }
    }
    Notched.ControlCenter { id: panel; x: 10; y: 10; controller: controller; showNetwork: false }
    SignalSpy { id: closeSpy; target: panel; signalName: "closed" }
    SignalSpy { id: nextSpy; target: panel; signalName: "nextView" }
    TestCase {
        name: "SystemControls"
        when: windowShown
        function init() {
            screens.clear();
            screens.append({displayName: "test-display", label: "Built-in display", brightness: 400, maxBrightness: 1000});
            closeSpy.clear();
            nextSpy.clear();
            controller.calls = [];
            controller.volumePercent = 55;
            controller.muted = false;
            controller.microphoneMuted = false;
            controller.audioAvailable = true;
            controller.microphoneAvailable = true;
            controller.brightnessAvailable = true;
            controller.performanceInhibition = "";
            controller.availableProfiles = ["power-saver", "balanced", "performance"];
            controller.activeProfile = "balanced";
            controller.outputIndex = 0;
            controller.outputName = "Laptop speakers";
            panel.maximumHeight = 720;
            panel.pendingAction = "";
            findChild(panel, "controlViewport").contentY = 0;
        }
        function test_headerContinuesCycling() {
            nextSpy.clear();
            mouseClick(findChild(panel, "controlHeaderButton"));
            compare(nextSpy.count, 1);
            compare(closeSpy.count, 0);
        }
        function test_volumeKeyboardAndExternalUpdates() {
            const slider = findChild(panel, "volumeSlider");
            slider.forceActiveFocus();
            keyClick(Qt.Key_Right);
            compare(controller.volumePercent, 56);
            controller.volumePercent = 31;
            tryCompare(slider, "value", 31);
        }
        function test_brightnessUsesDisplayIdentityAndPercent() {
            const slider = findChild(panel, "brightnessSlider");
            verify(slider !== null);
            slider.forceActiveFocus();
            keyClick(Qt.Key_Right);
            compare(controller.calls.length, 1);
            compare(controller.calls[0].action, "brightness");
            compare(controller.calls[0].name, "test-display");
            compare(controller.calls[0].value, 41);
        }
        function test_sliderKnobsExpandOnlyOnHoverOrDrag() {
            waitForRendering(panel);
            for (const name of ["brightnessSlider", "volumeSlider"]) {
                const slider = findChild(panel, name);
                const knob = slider.handle;
                mouseMove(panel, panel.width - 2, 2);
                tryCompare(knob, "scale", 1);
                mouseMove(slider, slider.width - 4, slider.height / 2);
                tryCompare(knob, "scale", 1);
                const centerX = knob.x + knob.width / 2;
                const centerY = knob.y + knob.height / 2;
                const originalValue = slider.value;
                mouseMove(slider, centerX, centerY);
                tryCompare(knob, "scale", 1.2);
                compare(slider.value, originalValue);
                mousePress(slider, centerX, centerY);
                mouseMove(slider, centerX + 30, centerY);
                tryCompare(knob, "scale", 1.2);
                verify(slider.value > originalValue);
                mouseRelease(slider, centerX + 30, centerY);
                mouseMove(panel, panel.width - 2, 2);
                tryCompare(knob, "scale", 1);
                controller.brightnessAvailable = false;
                controller.audioAvailable = false;
                mouseMove(slider, knob.x + knob.width / 2, centerY);
                tryCompare(knob, "scale", 1);
                controller.brightnessAvailable = true;
                controller.audioAvailable = true;
            }
        }
        function test_muteAndMicrophoneAreIndependent() {
            mouseClick(findChild(panel, "muteButton"));
            compare(controller.muted, true);
            compare(controller.microphoneMuted, false);
            mouseClick(findChild(panel, "microphoneButton"));
            compare(controller.microphoneMuted, true);
            compare(controller.muted, true);
        }
        function test_outputSelection() {
            const outputs = findChild(panel, "outputSelector");
            outputs.forceActiveFocus();
            keyClick(Qt.Key_Down);
            tryCompare(controller, "outputIndex", 1);
            compare(controller.outputName, "USB headphones");
        }
        function test_profilesRespectInhibitionAndAvailability() {
            controller.performanceInhibition = "Thermal limit";
            wait(0);
            compare(findChild(panel, "profile-performance").enabled, false);
            mouseClick(findChild(panel, "profile-power-saver"));
            compare(controller.activeProfile, "power-saver");
            controller.availableProfiles = ["balanced"];
            wait(0);
            compare(findChild(panel, "profile-power-saver").enabled, false);
        }
        function test_sleepRequiresConfirmation() {
            mouseClick(findChild(panel, "power-sleep"));
            compare(panel.pendingAction, "sleep");
            compare(controller.calls.length, 0);
            mouseClick(findChild(panel, "confirmSleepButton"));
            compare(controller.calls.length, 1);
            compare(controller.calls[0].action, "sleep");
            compare(panel.pendingAction, "");
        }
        function test_missingDevicesDisableControls() {
            controller.audioAvailable = false;
            controller.microphoneAvailable = false;
            controller.brightnessAvailable = false;
            compare(findChild(panel, "volumeSlider").enabled, false);
            compare(findChild(panel, "muteButton").enabled, false);
            compare(findChild(panel, "microphoneButton").enabled, false);
            compare(findChild(panel, "brightnessSlider").enabled, false);
        }
        function test_shortScreenScrolls() {
            panel.maximumHeight = 300;
            const viewport = findChild(panel, "controlViewport");
            tryCompare(panel, "implicitHeight", 300);
            verify(viewport.contentHeight > viewport.height);
            waitForRendering(viewport);
            mouseWheel(viewport, 5, 150, 0, -120);
            tryVerify(() => viewport.contentY > 0);
        }
        function test_hardwareValuesAreClamped() {
            compare(ControlMath.rawVolume(180, 65536), 65536);
            compare(ControlMath.rawVolume(-20, 65536), 0);
            compare(ControlMath.rawVolume(NaN, 65536), 0);
            compare(ControlMath.percent(500, 0), 0);
        }
    }
}
