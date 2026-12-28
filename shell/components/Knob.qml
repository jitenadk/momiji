import QtQuick
import qs.config

// An on/off switch
Rectangle {
    id: root
    property bool on: false
    signal toggled()
    implicitWidth: 46; implicitHeight: 26
    radius: Theme.shape === "square" ? 4 : 13
    color: on ? Theme.accent : area.containsMouse ? Qt.alpha(Theme.text, 0.18) : Qt.alpha(Theme.text, 0.11)
    Behavior on color { ColorAnimation { duration: Theme.dur(200) } }
    Rectangle {
        y: 4; height: 18
        width: area.pressed ? 24 : 18
        x: root.on ? root.width - width - 4 : 4
        radius: Theme.shape === "square" ? 3 : 9
        color: root.on ? Theme.onAccent : Theme.subtext
        Behavior on x { NumberAnimation { duration: Theme.dur(320); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }
        Behavior on width { NumberAnimation { duration: Theme.dur(160) } }
    }
    MouseArea { id: area; anchors { fill: parent; margins: -4 } hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.toggled() }
}
