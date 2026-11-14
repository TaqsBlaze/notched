import QtQuick
import QtTest
import org.kde.notificationmanager as NotificationManager
import org.kde.plasma.core as PlasmaCore
import "../../contents/ui" as Notched

Item {
    width: 640
    height: 480
    function i18n(text) { return text; }

    QtObject {
        id: soundSpy
        property int playCount: 0
        function play() { playCount++; }
    }

    Notched.Notch {
        id: notch
        notificationSoundOverride: soundSpy
        showBrightness: false
        showVolume: false
        showPower: false
        showMedia: false
        showBattery: false
        showNetwork: false
    }

    NotificationManager.Settings { id: notificationSettings }

    TestCase {
        name: "NotificationOverlay"
        // This suite is run by overlay-integration.py on a private D-Bus session.
        when: windowShown
        function test_browserPopupSuppressionDoesNotFilterNotch() {
            verify(notificationSettings.popupBlacklistedApplications.indexOf("org.kde.notched.browser") >= 0);
            verify(notificationSettings.historyBlacklistedApplications.indexOf("org.kde.notched.browser") >= 0);
            const popup = findChild(notch, "notchedNotificationPopup");
            tryCompare(popup, "visible", true, 5000);
        }
        function test_separateOverlayAndSourceAction() {
            const popup = findChild(notch, "notchedNotificationPopup");
            verify(popup !== null);
            tryCompare(popup, "visible", true, 5000);
            compare(popup.type, PlasmaCore.Dialog.CriticalNotification);
            verify((popup.flags & Qt.WindowDoesNotAcceptFocus) !== 0);
            verify(popup !== notch.Window.window);
            verify(popup.width >= 308 && popup.width <= 520);
            verify(popup.height <= 320);
            tryCompare(notch, "uncheckedNotificationsCount", 3);
            tryCompare(soundSpy, "playCount", 4);
            notch.notificationSoundEnabled = false;
            notch.playNotificationSound();
            compare(soundSpy.playCount, 4);
            notch.notificationSoundEnabled = true;
            NotificationManager.Server.inhibited = true;
            notch.playNotificationSound();
            compare(soundSpy.playCount, 4);
            NotificationManager.Server.inhibited = false;
            notch.showNotifications = false;
            notch.playNotificationSound();
            compare(soundSpy.playCount, 4);
            tryCompare(popup, "visible", false);
            tryCompare(notch, "notchState", "idle");
            notch.showNotifications = true;
            tryCompare(popup, "visible", true);
            tryCompare(notch, "uncheckedNotificationsCount", 3);
            compare(soundSpy.playCount, 4);
            notch.hideNotifications();
            tryCompare(popup, "visible", false);
            compare(notch.uncheckedNotificationsCount, 3);
            notch.cycleState();
            tryCompare(popup, "visible", true);
            verify(notch.notificationHistoryOpen);
            compare(soundSpy.playCount, 4);
            let captured = false;
            popup.mainItem.grabToImage(result => {
                result.saveToFile("/tmp/notched-notification-history.png");
                captured = true;
            });
            tryVerify(() => captured);
            notch.checkNotification(0);
            tryCompare(notch, "uncheckedNotificationsCount", 2);
            notch.activateNotification(0);
            tryCompare(notch, "uncheckedNotificationsCount", 1);
            notch.clearNotifications();
            tryCompare(notch, "uncheckedNotificationsCount", 0);
            verify(popup.visible);
            mouseClick(findChild(popup.mainItem, "emptyNotificationArea"));
            tryCompare(popup, "visible", false);
            compare(notch.notchState, "idle");
            verify(!notch.notificationHistoryOpen);
            // Reopening an empty history view must still allow cycling away.
            notch.cycleState();
            tryCompare(popup, "visible", true);
            mouseClick(findChild(popup.mainItem, "emptyNotificationArea"));
            tryCompare(popup, "visible", false);
            compare(notch.notchState, "idle");
            compare(soundSpy.playCount, 4);
        }
    }
}
