import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs.components
import qs.config
import qs.services

// New notifications slide in from the side and wait; hovering pauses them
Column {
    id: root
    property bool hidden: false
    property bool fromLeft: false     // slide in from the left edge instead
    width: 360
    spacing: 10
    visible: !hidden
    move: Transition { NumberAnimation { properties: "y"; duration: Theme.dur(300); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.smooth } }
    Repeater {
        // ScriptModel keeps the ones already there when a new one comes, so they don't start over
        model: ScriptModel { values: Notifs.popups }
        Item {
            id: pop
            required property var modelData
            width: root.width
            height: card.implicitHeight
            Glass { id: glass; width: parent.width; height: parent.height; radius: Theme.radius + 4; x: slide.x; opacity: slide.opacity; flip: !root.fromLeft }
            Item {
                id: slide
                width: parent.width; height: parent.height
                x: root.fromLeft ? -root.width - 30 : root.width + 30
                opacity: 0
                Component.onCompleted: { x = 0; opacity = 1; }
                Behavior on x { NumberAnimation { duration: Theme.dur(520); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }
                Behavior on opacity { NumberAnimation { duration: Theme.dur(240) } }
                NotificationCard {
                    id: card
                    notif: pop.modelData
                    width: parent.width
                    color: "transparent"
                    showApp: true
                }
                // Time left
                Rectangle {
                    visible: !pop.stays
                    x: Theme.radius; anchors.bottom: parent.bottom; anchors.bottomMargin: 1
                    width: (parent.width - 2 * Theme.radius) * life.left
                    height: 2; radius: 1
                    color: Qt.alpha(Theme.accent, 0.7)
                }
                HoverHandler { id: hover; onHoveredChanged: if (!hovered && !pop.stays) countdown.restart() }
            }
            // The timer decides when it goes (hovering holds it, leaving starts over); the line only shows it
            // Urgent ones (battery almost empty) stay until you dismiss them.
            readonly property bool stays: modelData?.urgency === NotificationUrgency.Critical
            Timer { interval: Config.notifications.timeout; running: !hover.hovered && !pop.stays; onTriggered: Notifs.hide(pop.modelData) }
            QtObject { id: life; property real left: 1 }
            NumberAnimation {
                id: countdown
                target: life; property: "left"; from: 1; to: 0
                duration: Config.notifications.timeout
                running: !pop.stays
                paused: running && hover.hovered
            }
        }
    }
}
