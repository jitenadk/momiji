pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// How often you open each app from the launcher, so the ones you use come first.
// Kept on this computer in ~/.local/state/myshell/apps.json; delete it to start over.
Singleton {
    id: root
    readonly property string path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/myshell/apps.json"
    property var counts: ({})
    function of(id: string): int { return counts[id] ?? 0; }
    function add(id: string) {
        counts = Object.assign({}, counts, { [id]: of(id) + 1 });
        file.setText(JSON.stringify(counts, null, 2) + "\n");
    }
    Process { running: true; command: ["mkdir", "-p", root.path.replace(/\/[^/]*$/, "")] }
    FileView {
        id: file
        path: root.path
        blockLoading: true
        printErrors: false
        onLoaded: { try { root.counts = JSON.parse(text()); } catch (e) { root.counts = {}; } }
    }
}
