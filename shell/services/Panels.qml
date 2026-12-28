pragma Singleton
import Quickshell
import Quickshell.Hyprland

// Which panel is open, and on which screen. Only one is open at a time.
Singleton {
    property string current: ""
    property string screen: ""
    property string query: ""       // what the panel starts with: launcher text, or a page
    property bool barHidden: false
    // The same key again closes it. A key for another mode of the same panel switches to it.
    function toggle(name: string, text = "") {
        if (current === name && query === text) return close();
        open(name, text);
    }
    // A name that isn't a panel would take the keyboard with nothing on screen, so it is ignored.
    readonly property var names: ["launcher", "dashboard", "control", "settings", "keys", "wallpapers", "session", "sidebar"]
    function open(name: string, text = "") {
        if (!names.includes(name)) return console.warn("No panel called", name, "- there are:", names.join(", "));
        screen = Hyprland.focusedMonitor?.name ?? Quickshell.screens[0].name;
        query = text;
        current = name;
    }
    function close() { current = ""; }
}
