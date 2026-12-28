import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Widgets
import qs.components
import qs.config
import qs.services

// One notification: icon or picture, title, how long ago, text and its buttons.
// Click runs its main action if it has one (opening the message, say), and dismisses it.
// Used by the popups, the control center and the side panel.
Shaped {
    id: root
    required property var notif
    property bool showApp: false        // the app's name over the title
    readonly property bool urgent: notif?.urgency === NotificationUrgency.Critical
    readonly property string picture: notif?.image ?? ""
    readonly property string appIcon: notif?.appIcon ? Quickshell.iconPath(notif.appIcon, true) : ""
    // "default" is the click on the notification itself, not a button
    readonly property var main: notif?.actions.find(a => a.identifier === "default") ?? null
    readonly property var buttons: notif?.actions.filter(a => a.identifier !== "default" && a.text) ?? []
    implicitHeight: Math.max(col.implicitHeight, badge.height) + 24
    radius: Theme.radius
    color: Theme.card
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            // Running an action closes the notification too, unless it asks to stay (resident)
            const n = root.notif, run = root.main, stays = n?.resident ?? false;
            run?.invoke();
            if (!run || stays) n?.dismiss();
        }
    }
    Item {
        id: badge
        x: 12; y: 12
        width: 38; height: 38
        Rectangle {
            anchors.fill: parent
            visible: !root.picture
            radius: Theme.shape === "square" ? 4 : 19
            color: root.urgent ? Qt.alpha(Theme.error, 0.2) : Qt.alpha(Theme.accent, 0.14)
            Icon { anchors.centerIn: parent; visible: !root.appIcon; text: root.urgent ? "priority_high" : "notifications"; color: root.urgent ? Theme.error : Theme.accent; filled: true }
            IconImage { anchors.centerIn: parent; visible: root.appIcon; implicitSize: 24; source: root.appIcon }
        }
        Cover { anchors.fill: parent; visible: root.picture; source: root.picture; icon: "image"; radius: 10 }
    }
    Column {
        id: col
        anchors { left: badge.right; right: parent.right; top: parent.top; margins: 12 }
        spacing: 3
        Label { width: parent.width - 24; visible: root.showApp && text; text: root.notif?.appName ?? ""; color: Theme.accent; font { pixelSize: Theme.fs - 2; weight: Font.DemiBold } }
        Item {
            width: parent.width; height: title.implicitHeight
            Label { id: title; anchors { left: parent.left; right: age.left; rightMargin: 8 } text: root.notif?.summary ?? ""; font.bold: true; color: root.urgent ? Theme.error : Theme.text }
            Label { id: age; anchors { right: parent.right; baseline: title.baseline } text: Notifs.age(root.notif); color: Theme.subtext; font.pixelSize: Theme.fs - 3 }
        }
        Label {
            width: parent.width
            visible: text
            text: root.notif?.body ?? ""
            textFormat: Text.StyledText
            color: Theme.subtext
            linkColor: Theme.accent
            wrapMode: Text.Wrap
            maximumLineCount: 4
        }
        Flow {
            width: parent.width
            spacing: 6
            topPadding: 5
            visible: root.buttons.length > 0
            Repeater {
                model: root.buttons
                Button {
                    required property var modelData
                    implicitHeight: 28
                    base: Theme.surfaceHigh
                    text: modelData.text
                    onClicked: modelData.invoke()
                }
            }
        }
    }
}
