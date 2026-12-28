import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services

// Lock, sleep, log out, restart, shut down. The last three ask for a second click.
// Keys: arrows or Tab to move, Enter to choose, Esc to close.
Item {
    id: root
    property string armed: ""
    property int at: 0              // the one the keys are on
    property bool keys: false       // show where the keys are, once they're used
    focus: true
    Component.onCompleted: forceActiveFocus()
    function step(by) { at = keys ? (at + by + choices.count) % choices.count : at; keys = true; armed = ""; }
    function choose(entry) {
        if (entry.ask && armed !== entry.id) { armed = entry.id; return; }
        Panels.close();
        if (entry.id === "lock") LockState.locked = true;
        else Quickshell.execDetached(["sh", "-c", Config.session[entry.id]]);
    }
    Keys.onLeftPressed: step(-1)
    Keys.onUpPressed: step(-1)
    Keys.onBacktabPressed: step(-1)
    Keys.onRightPressed: step(1)
    Keys.onDownPressed: step(1)
    Keys.onTabPressed: step(1)
    Keys.onReturnPressed: if (keys) choose(choices.model[at])
    Keys.onEnterPressed: if (keys) choose(choices.model[at])
    Grid {
        anchors.centerIn: parent
        columns: Config.vertical ? 1 : 5
        spacing: 12
        Repeater {
            id: choices
            model: [
                { id: "lock", icon: "lock", name: "Lock" }, { id: "suspend", icon: "bedtime", name: "Sleep" },
                { id: "logout", icon: "logout", name: "Log out", ask: true },
                { id: "reboot", icon: "restart_alt", name: "Restart", ask: true },
                { id: "shutdown", icon: "power_settings_new", name: "Shut down", ask: true }
            ]
            Column {
                id: entry
                required property var modelData
                required property int index
                spacing: 6
                Button {
                    id: b
                    implicitWidth: 68; implicitHeight: 68
                    radius: root.armed === entry.modelData.id ? 34 : Theme.radius + 2
                    Behavior on radius { NumberAnimation { duration: Theme.dur(250) } }
                    base: Theme.card
                    tint: entry.modelData.id === "shutdown" ? Theme.error : Theme.text
                    active: root.armed === entry.modelData.id
                    icon: active ? "check" : entry.modelData.icon
                    border { width: root.keys && root.at === entry.index && !active ? 2 : 0; color: Theme.accent }
                    onClicked: root.choose(entry.modelData)
                }
                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.armed === entry.modelData.id ? "Sure?" : entry.modelData.name
                    font.pixelSize: Theme.fs - 2
                    color: root.armed === entry.modelData.id ? Theme.accent : Theme.subtext
                }
            }
        }
    }
}
