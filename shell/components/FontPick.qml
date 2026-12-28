import QtQuick
import qs.config

// Pick a font: a few to click, each written in itself, or type the name of any installed one.
// Empty = the shell's font.
Column {
    id: pick
    property string label
    property string value
    signal picked(string v)
    readonly property var installed: Qt.fontFamilies()
    width: parent?.width ?? 0
    spacing: 6
    Field { label: pick.label; hint: "Same as the shell. Or type any installed font"; value: pick.value; onEdited: v => pick.picked(v) }
    Flow {
        width: parent.width; spacing: 6
        Repeater {
            model: ["", "Anurati", "Google Sans Flex", "Rubik", "JetBrainsMono NF"].filter(f => !f || pick.installed.includes(f))
            Button {
                id: choice
                required property string modelData
                base: Theme.card; active: pick.value === modelData
                implicitWidth: sample.implicitWidth + 24
                onClicked: pick.picked(modelData)
                Label { id: sample; anchors.centerIn: parent; text: choice.modelData === "Anurati" ? "ANURATI" : choice.modelData || "Same as the shell"; color: choice.fg; font.family: choice.modelData || Config.appearance.font }
            }
        }
    }
    Label {
        width: pick.width; wrapMode: Text.Wrap; font.pixelSize: Theme.fs - 2
        visible: pick.value && !pick.installed.includes(pick.value); text: "“" + pick.value + "” isn't installed, so the shell's font is used."; color: Theme.error }
}
