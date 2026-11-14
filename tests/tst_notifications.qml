import QtQuick
import QtTest
import "../contents/ui" as Notched

Item {
    width: 640
    height: 480

    // Plasma normally provides this translation function in the applet context.
    function i18n(text) { return text; }

    ListModel {
        id: notifications
        readonly property int activeNotificationsCount: count
    }

    Notched.Notification {
        id: panel
        x: 10
        y: 10
        notificationModel: notifications
        autoClearInterval: 10000
        onClearRequested: notifications.clear()
        onAutoHideRequested: notifications.clear()
        onNotificationChecked: row => notifications.remove(row)
    }

    SignalSpy {
        id: clearSpy
        target: panel
        signalName: "clearRequested"
    }

    SignalSpy {
        id: activationSpy
        target: panel
        signalName: "notificationActivated"
    }

    SignalSpy { id: hideSpy; target: panel; signalName: "autoHideRequested" }

    TestCase {
        name: "NotchNotifications"
        when: windowShown

        function addNotification(body) {
            notifications.append({summary: "New message", body: body || "Notification body",
                applicationName: "Test", applicationIconName: "dialog-information", iconName: "", originName: "", hasDefaultAction: false});
        }

        function init() {
            panel.visible = true;
            panel.autoClearInterval = 10000;
            notifications.clear();
            clearSpy.clear();
            hideSpy.clear();
            panel.historyMode = false;
            activationSpy.clear();
            mouseMove(panel, 500, 400);
        }

        function test_scrollableListAndClearButton() {
            for (let i = 0; i < 20; ++i) {
                addNotification("Message " + i + ": a body that wraps across multiple lines in the notch.");
            }
            const list = findChild(panel, "notificationList");
            verify(list !== null);
            tryVerify(() => list.contentHeight > list.height);
            verify(panel.height <= panel.maximumHeight);
            verify(list.interactive);
            const oldY = list.contentY;
            mouseWheel(list, list.width / 2, list.height / 2, 0, -120);
            tryVerify(() => list.contentY > oldY);
            const clear = findChild(panel, "clearNotificationsButton");
            mouseClick(clear);
            compare(clearSpy.count, 1);
            compare(notifications.count, 0);
            verify(!panel.hasNotification);
        }

        function test_longSingleNotificationScrolls() {
            addNotification("Long notification body. ".repeat(150));
            const list = findChild(panel, "notificationList");
            tryVerify(() => list.contentHeight > list.height);
            verify(panel.height <= panel.maximumHeight);
            verify(list.interactive);
        }

        function test_autoClear() {
            panel.autoClearInterval = 150;
            addNotification();
            tryCompare(notifications, "count", 0, 1000);
            compare(hideSpy.count, 1);
            // The timer must also work for the next batch.
            addNotification();
            tryCompare(notifications, "count", 0, 1000);
            compare(hideSpy.count, 2);
        }

        function test_hoverPausesAutoClear() {
            panel.autoClearInterval = 200;
            addNotification();
            mouseMove(panel, 30, 20);
            tryCompare(panel, "hovered", true);
            addNotification();
            wait(350);
            compare(notifications.count, 2);
            compare(clearSpy.count, 0);
            mouseMove(panel, 500, 400);
            tryCompare(panel, "hovered", false);
            tryCompare(notifications, "count", 0, 1000);
            compare(hideSpy.count, 1);
        }

        function test_newArrivalAndUpdateRestartTimer() {
            panel.autoClearInterval = 400;
            addNotification();
            wait(250);
            addNotification();
            wait(250);
            compare(notifications.count, 2);
            notifications.setProperty(0, "body", "Updated message");
            wait(250);
            compare(notifications.count, 2);
            tryCompare(notifications, "count", 0, 1000);
        }

        function test_browserNotificationClickAndKeyboard() {
            addNotification();
            notifications.setProperty(0, "originName", "www.linkedin.com");
            notifications.setProperty(0, "hasDefaultAction", true);
            const list = findChild(panel, "notificationList");
            tryVerify(() => list.itemAtIndex(0) !== null);
            const item = list.itemAtIndex(0);
            compare(item.linkedIn, true);
            verify(item.displayIcon.endsWith("linkedin.svg"));
            mouseClick(item, 80, 25);
            compare(activationSpy.count, 1);
            compare(activationSpy.signalArguments[0][0], 0);
            item.forceActiveFocus();
            keyClick(Qt.Key_Return);
            compare(activationSpy.count, 2);
        }

        function test_nonActionableNotificationAndFalseLinkedInOrigin() {
            addNotification();
            notifications.setProperty(0, "originName", "linkedin.com.example.org");
            const list = findChild(panel, "notificationList");
            tryVerify(() => list.itemAtIndex(0) !== null);
            const item = list.itemAtIndex(0);
            compare(item.linkedIn, false);
            mouseClick(item, 80, 25);
            compare(activationSpy.count, 0);
        }

        function test_scrollingDoesNotActivateBrowserNotification() {
            for (let i = 0; i < 15; ++i) {
                addNotification();
                notifications.setProperty(i, "hasDefaultAction", true);
            }
            const list = findChild(panel, "notificationList");
            tryVerify(() => list.contentHeight > list.height);
            mouseDrag(list, 100, 180, 0, -100);
            compare(activationSpy.count, 0);
        }

        function test_historyDoesNotAutoHideAndCanMarkChecked() {
            panel.historyMode = true;
            panel.autoClearInterval = 80;
            addNotification();
            wait(180);
            compare(notifications.count, 1);
            compare(hideSpy.count, 0);
            const list = findChild(panel, "notificationList");
            tryVerify(() => list.itemAtIndex(0) !== null);
            const check = findChild(list.itemAtIndex(0), "checkNotificationButton");
            mouseClick(check);
            compare(notifications.count, 0);
            compare(activationSpy.count, 0);
            verify(findChild(panel, "clearNotificationsButton") !== null);
        }

        function test_hiddenPanelDoesNotClear() {
            panel.visible = false;
            panel.autoClearInterval = 100;
            addNotification();
            wait(200);
            compare(clearSpy.count, 0);
            compare(notifications.count, 1);
            panel.visible = true;
            tryCompare(notifications, "count", 0, 1000);
        }
    }
}
