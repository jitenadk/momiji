import QtQuick
import qs.config

// A row of choices with one highlight that slides to the chosen one.
// model: [{ id, icon, text, tip }] (icon, text and tip can each be left out)
Shaped {
    id: root
    property var model: []
    property var current                // the chosen id
    property var hinted: undefined      // an id to colour as well, without choosing it
    signal picked(var id)
    readonly property int index: model.findIndex(m => m.id === current)
    readonly property real cell: model.length ? width / model.length : width
    implicitHeight: 44
    implicitWidth: 300
    radius: Theme.radius
    color: Theme.card

    Shaped {
        visible: root.index >= 0
        x: root.index * root.cell + 3; y: 3
        width: root.cell - 6; height: parent.height - 6
        radius: Math.max(0, root.radius - 2)
        color: Theme.accent
        Behavior on x { NumberAnimation { duration: Theme.dur(420); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }
    }
    Row {
        anchors.fill: parent
        Repeater {
            model: root.model
            Item {
                id: entry
                required property var modelData
                required property int index
                readonly property bool on: root.index === index
                readonly property color fg: on ? Theme.onAccent : modelData.id === root.hinted ? Theme.accent : area.containsMouse ? Theme.text : Theme.subtext
                width: root.cell; height: root.height
                Row {
                    anchors.centerIn: parent
                    spacing: 6
                    Icon { visible: text; text: entry.modelData.icon ?? ""; size: Theme.fs + 5; color: entry.fg; filled: entry.on; anchors.verticalCenter: parent.verticalCenter }
                    Label { visible: text; text: entry.modelData.text ?? ""; color: entry.fg; font { weight: Font.DemiBold; pixelSize: Theme.fs - 1 } anchors.verticalCenter: parent.verticalCenter }
                }
                HoverTip { text: entry.modelData.tip ?? "" }
                MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.picked(entry.modelData.id) }
            }
        }
    }
}
