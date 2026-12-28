pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs.config

// Receives notifications from apps. popups: the ones on screen now. all: every one kept.
Singleton {
    id: root
    property var popups: []
    // Do not disturb: yours, or game mode's while it is on (that one is never saved)
    readonly property bool quiet: Config.notifications.doNotDisturb || (Config.gaming && Config.gameMode.quiet)
    // When each one came, by id ("now", "5 min", "2 h")
    property var times: ({})
    property real now: Date.now()
    Timer { interval: 30000; repeat: true; running: root.all.length > 0; onTriggered: root.now = Date.now() }
    function age(n): string {
        const t = times[n?.id];
        if (!t) return "";
        const m = Math.floor(Math.max(0, now - t) / 60000);
        return m < 1 ? "now" : m < 60 ? m + " min" : m < 1440 ? Math.floor(m / 60) + " h" : Math.floor(m / 1440) + " d";
    }
    readonly property var all: [...server.trackedNotifications.values].reverse()
    function hide(n) { popups = popups.filter(p => p !== n); }
    function clear() { for (const n of [...server.trackedNotifications.values]) n.dismiss(); }
    NotificationServer {
        id: server
        bodySupported: true
        actionsSupported: true
        imageSupported: true
        keepOnReload: true
        onNotification: n => {
            root.now = Date.now();
            root.times[n.id] = root.now;
            n.tracked = true;
            n.closed.connect(() => root.hide(n));
            if (!root.quiet || n.urgency === NotificationUrgency.Critical)
                root.popups = [n, ...root.popups].slice(0, Math.max(1, Config.notifications.max));
        }
    }
}
