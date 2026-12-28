import QtQuick
import qs.config

// A control center switch: icon, name and state. With menu: true it also has an arrow
// that opens its list (opened()).
Shaped {
    id: root
    property string icon
    property string title
    property string status
    property bool active: false
    property bool menu: false
    signal clicked()
    signal opened()
    readonly property color fg: active ? Theme.onAccent : Theme.text
    implicitHeight: 58
    radius: Theme.radius
    color: active ? (area.containsMouse ? Qt.lighter(Theme.accent, 1.06) : Theme.accent) : area.containsMouse ? Qt.lighter(Theme.card, 1.3) : Theme.card
    Behavior on color { ColorAnimation { duration: Theme.dur(180) } }
    scale: area.pressed ? 0.96 : 1
    Behavior on scale { NumberAnimation { duration: Theme.dur(area.pressed ? 90 : 380); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }

    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.clicked() }
    Rectangle {
        id: badge
        x: 11; anchors.verticalCenter: parent.verticalCenter
        width: 36; height: 36
        radius: Theme.shape === "square" ? 4 : 18
        color: root.active ? Qt.alpha(Theme.onAccent, 0.14) : Theme.tint
        Icon { anchors.centerIn: parent; text: root.icon; color: root.fg; filled: root.active; size: Theme.fs + 7 }
    }
    Column {
        anchors { left: badge.right; leftMargin: 10; right: root.menu ? arrow.left : parent.right; rightMargin: root.menu ? 2 : 10; verticalCenter: parent.verticalCenter }
        spacing: 1
        Label { width: parent.width; text: root.title; color: root.fg; font.weight: Font.DemiBold }
        Label { width: parent.width; text: root.status; color: root.active ? Qt.alpha(Theme.onAccent, 0.75) : Theme.subtext; font.pixelSize: Theme.fs - 2 }
    }
    Item {
        id: arrow
        visible: root.menu
        anchors { right: parent.right; top: parent.top; bottom: parent.bottom }
        width: 34
        Rectangle { anchors.verticalCenter: parent.verticalCenter; width: 1; height: 26; color: Qt.alpha(root.fg, 0.18) }
        Icon { anchors.centerIn: parent; anchors.horizontalCenterOffset: into.containsMouse ? 2 : 0; text: "chevron_right"; color: root.fg; Behavior on anchors.horizontalCenterOffset { NumberAnimation { duration: Theme.dur(160) } } }
        MouseArea { id: into; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.opened() }
    }
}
