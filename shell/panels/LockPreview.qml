import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services

// Settings > Lock > Preview: the lock screen without locking. Esc or a click closes it.
LazyLoader {
    active: LockState.preview && !LockState.locked
    PanelWindow {
        id: win
        screen: Quickshell.screens.find(s => s.name === Panels.screen) ?? Quickshell.screens[0]
        anchors { left: true; right: true; top: true; bottom: true }
        exclusionMode: ExclusionMode.Ignore
        color: "black"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "myshell-lock-preview"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        // Looks like Lock.qml to LockSurface, but checks nothing
        QtObject {
            id: pretend
            property string password: ""
            property string trying: ""
            property string message: ""
            property bool capsLock: false
            property bool checking: false
            property int fails: 0
            function readCaps() {}
            function clearBox() { LockState.preview = false; }
            function submit() { LockState.preview = false; }
        }
        LockSurface { anchors.fill: parent; lock: pretend }
        MouseArea { anchors.fill: parent; onClicked: LockState.preview = false }
        // Back to the settings page it came from
        Component.onDestruction: if (!LockState.locked) Panels.open("settings", "lock")
    }
}
