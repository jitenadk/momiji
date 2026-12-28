import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.Pam
import qs.config
import qs.services

// The lock screen. One surface per monitor; they share one password check.
//
// The system needs about two seconds to say no to a wrong password. You can type the next try
// meanwhile: nothing you type is lost, and Enter then waits its turn (queued).
// Most systems (pam_faillock) also refuse every password, the right one too, for some minutes
// after a few wrong ones in a row. The lock screen says so, and warns before the last try.
Scope {
    id: root
    property string password: ""    // what is in the box
    property string trying: ""      // what is being checked
    property bool queued: false     // Enter was pressed during a check: try the box next
    property string message: ""     // in red under the box
    property string blocked: ""     // what the system says when it refuses every password
    property bool capsLock: false
    property int fails: 0           // the surfaces shake when this goes up
    readonly property bool checking: pam.active

    function lock() { LockState.locked = true; }
    function clearBox() { password = ""; }
    function submit() {
        if (!password) return;
        if (pam.active) { queued = true; return; }
        queued = false;
        message = "";
        blocked = "";
        trying = password;
        password = "";
        if (!pam.start()) failed("Couldn't start the password check. " + rescue);
    }
    readonly property string rescue: "Press Ctrl+Alt+F3, log in, and run: " + Config.shorten(Quickshell.shellPath("../rescue.sh")).replace("shell/../", "")
    function failed(why: string) {
        trying = "";
        message = why;
        fails++;
        if (queued) Qt.callLater(submit);
    }
    function refused(why: string) {
        // Blocked: trying again can't help, so don't
        if (blocked) queued = false;
        const more = queued;
        failed(blocked || why);
        if (!more) tally.running = true;
    }
    // Start clean each time
    Connections {
        target: LockState
        function onLockedChanged() {
            root.password = ""; root.trying = ""; root.queued = false; root.message = ""; root.blocked = "";
            if (LockState.locked) root.readCaps();
        }
    }

    // How many wrong tries in a row the system has counted, and how many it allows
    Process {
        id: tally
        command: ["sh", "-c", "grep -qs pam_faillock /etc/pam.d/* || exit 0; "
            + "n=$(faillock --user \"$(id -un)\" 2>/dev/null | grep -c ' V$'); "
            + "d=$(sed -n 's/^ *deny *= *//p' /etc/security/faillock.conf 2>/dev/null | tail -1); echo \"$n ${d:-3}\""]
        stdout: StdioCollector {
            onStreamFinished: {
                const [n, most] = text.trim().split(" ").map(Number);
                if (!n || !most || root.blocked || root.checking || !root.message) return;
                if (n >= most) root.message = "Too many wrong tries: the system refuses every password for a while";
                else if (most - n === 1) root.message = "Wrong password. One more and the system blocks sign-in for a while";
            }
        }
    }
    function readCaps() { caps.running = true; }
    Process {
        id: caps
        command: ["sh", "-c", "cat /sys/class/leds/*::capslock/brightness 2>/dev/null"]
        stdout: StdioCollector { onStreamFinished: root.capsLock = /[1-9]/.test(text) }
    }

    IpcHandler {
        target: "lock"
        function lock(): void { root.lock(); }
        function isLocked(): bool { return LockState.locked; }
    }
    GlobalShortcut { appid: "momiji"; name: "lock"; onPressed: root.lock() }

    PamContext {
        id: pam
        // The system's own login rule in /etc/pam.d, the same one hyprlock uses.
        // (A rule file in this repo can't "include login": PAM would look for login here too.)
        config: "login"
        onPamMessage: {
            if (responseRequired) respond(root.trying);
            // Words from the system, like "The account is locked due to 3 failed logins."
            else if (message.trim()) root.blocked = (root.blocked + " " + message.trim()).trim();
        }
        onCompleted: result => {
            if (result === PamResult.Success) {
                root.trying = "";
                root.fails = 0;
                LockState.locked = false;
                return;
            }
            root.refused(result === PamResult.MaxTries ? "Too many tries. Wait a bit, then try again." : "Wrong password");
        }
        // The check itself broke (not a wrong password). Say how to get out.
        onError: e => {
            console.warn("Lock screen: password check failed:", PamError.toString(e));
            // Some systems' login rules answer a wrong password this way ("permission denied")
            if (e === PamError.TryAuthFailed) return root.refused("Wrong password, or the system refused it");
            root.queued = false;
            root.failed("Couldn't check the password. " + root.rescue);
        }
    }

    // Bound, not set on change, so it is also right after a restart while locked
    Binding { target: LockState; property: "secure"; value: sessionLock.secure }

    WlSessionLock {
        id: sessionLock
        locked: LockState.locked
        WlSessionLockSurface {
            color: "black"
            LockSurface { anchors.fill: parent; lock: root }
        }
    }
}
