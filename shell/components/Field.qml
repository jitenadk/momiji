import QtQuick
import QtQuick.Layouts
import qs.config

// A named text box for settings. edited(v) comes on Enter or when you leave it.
RowLayout {
    id: field
    property string label
    property string value
    property string hint
    signal edited(string v)
    width: parent?.width ?? 0
    Label { text: field.label; Layout.preferredWidth: 220 }
    Shaped {
        Layout.fillWidth: true
        implicitHeight: 36
        radius: Math.min(height / 2, Theme.radius)
        color: Theme.card
        TextInput {
            anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
            verticalAlignment: TextInput.AlignVCenter
            text: field.value
            color: Theme.text
            font { family: Config.appearance.font; pixelSize: Theme.fs }
            clip: true
            onEditingFinished: if (text.trim() !== field.value) field.edited(text.trim())
            Label { anchors.fill: parent; visible: !parent.text; text: field.hint; color: Theme.subtext }
        }
    }
}
