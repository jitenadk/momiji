import QtQuick
import Quickshell.Widgets
import qs.config

// A picture cut to rounded corners, with an icon while there is none (album covers)
ClippingRectangle {
    id: root
    property string source
    property string icon: "music_note"
    readonly property bool ready: art.status === Image.Ready
    implicitWidth: 60; implicitHeight: 60
    radius: Theme.corner(Theme.radius, 0) * 0.7
    color: Theme.surfaceHigh
    Image { id: art; anchors.fill: parent; source: root.source; sourceSize: Qt.size(root.width * 2, 0); fillMode: Image.PreserveAspectCrop; asynchronous: true }
    Icon { anchors.centerIn: parent; visible: !root.ready; text: root.icon; size: root.height * 0.45; color: Theme.accent }
}
