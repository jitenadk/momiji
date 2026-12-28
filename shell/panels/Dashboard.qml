import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import Quickshell
import qs.components
import qs.config
import qs.services

// Drops from the top: time and weather, calendar, music, and the computer's health
RowLayout {
    id: root
    anchors { fill: parent; margins: 18 }
    spacing: 14
    Component.onCompleted: SysInfo.users++
    Component.onDestruction: SysInfo.users--
    SystemClock { id: clock; precision: SystemClock.Seconds }

    component Card: Shaped {
        Layout.fillHeight: true
        radius: Theme.radius
        color: Theme.card
    }

    // Time and weather
    Card {
        Layout.preferredWidth: 250
        Column {
            anchors { fill: parent; margins: 16 }
            spacing: 4
            Label { text: Qt.formatTime(clock.date, Config.appearance.clock24 ? "HH:mm" : "h:mm AP"); font.pixelSize: 46; font.bold: true; color: Theme.accent }
            Label { text: Qt.formatDate(clock.date, "dddd, d MMMM"); color: Theme.subtext }
            Item { width: 1; height: 22 }
            Row {
                visible: Weather.ready
                spacing: 12
                Icon { text: Weather.icon; size: 52; color: Theme.secondary; filled: true }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    Label { width: Math.min(implicitWidth, 150); wrapMode: Text.Wrap; maximumLineCount: 2; text: Math.round(Weather.temperature) + Weather.unit + "  " + Weather.description; font.bold: true }
                    Label { text: Weather.place; color: Theme.subtext; font.pixelSize: Theme.fs - 1 }
                }
            }
            Item { width: 1; height: 10 }
            Row {
                visible: Weather.ready
                width: parent.width
                Repeater {
                    model: Weather.days.slice(1)
                    Column {
                        required property var modelData
                        width: parent.width / 3
                        spacing: 5
                        Label { anchors.horizontalCenter: parent.horizontalCenter; text: Weather.dayName(modelData.date); color: Theme.subtext; font.pixelSize: Theme.fs - 2 }
                        Icon { anchors.horizontalCenter: parent.horizontalCenter; text: Weather.iconFor(modelData.code, true); size: 28; color: Theme.secondary }
                        Label { anchors.horizontalCenter: parent.horizontalCenter; text: Math.round(modelData.high) + "° " + Math.round(modelData.low) + "°"; font.pixelSize: Theme.fs - 1 }
                    }
                }
            }
            Label {
                visible: !Weather.ready
                width: parent.width
                wrapMode: Text.Wrap
                color: Theme.subtext
                text: !Config.weather.city ? "Set your city in Settings > System to see the weather." : Weather.error || "Getting the weather…"
            }
        }
    }

    Card {
        Layout.preferredWidth: 256
        Calendar { anchors { fill: parent; margins: 14 } }
    }

    // Music
    Card {
        id: music
        Layout.fillWidth: true
        Layout.minimumWidth: 220
        readonly property var player: Player.active
        readonly property real length: player?.length ?? 0
        Timer { interval: 1000; repeat: true; running: music.player?.isPlaying ?? false; onTriggered: music.player.positionChanged() }
        function time(s) { s = Math.max(0, Math.floor(s)); return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0"); }
        // Nothing playing
        Column {
            anchors.centerIn: parent
            visible: !music.player
            spacing: 8
            Icon { anchors.horizontalCenter: parent.horizontalCenter; text: "music_note"; size: 44; color: Theme.accent; opacity: 0.6 }
            Label { anchors.horizontalCenter: parent.horizontalCenter; text: "Nothing playing"; font.weight: Font.DemiBold }
            Label { anchors.horizontalCenter: parent.horizontalCenter; width: music.width - 24; wrapMode: Text.Wrap; horizontalAlignment: Text.AlignHCenter; text: "Super + M opens your music"; color: Theme.subtext; font.pixelSize: Theme.fs - 2 }
        }
        Column {
            anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; margins: 16 }
            visible: music.player !== null
            spacing: 5
            Cover { anchors.horizontalCenter: parent.horizontalCenter; width: 112; height: 112; source: music.player?.trackArtUrl ?? "" }
            Item { width: 1; height: 3 }
            Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: Player.title; font.bold: true; font.pixelSize: Theme.fs + 1 }
            Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: Player.artist; color: Theme.subtext }
            // Where it is in the song; click to jump
            Item {
                visible: music.length > 0
                width: parent.width; height: 30
                Rectangle {
                    id: line
                    y: 6; width: parent.width; height: 5; radius: 3
                    color: Theme.tint
                    Rectangle { height: parent.height; radius: 3; color: Theme.accent; width: parent.width * Math.max(0, Math.min(1, (music.player?.position ?? 0) / (music.length || 1))) }
                }
                Label { anchors { left: parent.left; bottom: parent.bottom } text: music.time(music.player?.position ?? 0); color: Theme.subtext; font { family: Theme.mono; pixelSize: Theme.fs - 3 } }
                Label { anchors { right: parent.right; bottom: parent.bottom } text: music.time(music.length); color: Theme.subtext; font { family: Theme.mono; pixelSize: Theme.fs - 3 } }
                MouseArea {
                    anchors { left: parent.left; right: parent.right; top: parent.top }
                    height: 17
                    enabled: music.player?.canSeek ?? false
                    cursorShape: Qt.PointingHandCursor
                    onClicked: e => music.player.position = music.length * e.x / width
                }
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 6
                Button { icon: "skip_previous"; implicitWidth: 40; implicitHeight: 38; onClicked: Player.active?.previous() }
                Button { icon: Player.active?.isPlaying ? "pause" : "play_arrow"; active: true; implicitWidth: 56; implicitHeight: 38; onClicked: Player.active?.togglePlaying() }
                Button { icon: "skip_next"; implicitWidth: 40; implicitHeight: 38; onClicked: Player.active?.next() }
            }
        }
    }

    // Health of the computer: four rings. Click for the System tab.
    Card {
        id: health
        Layout.preferredWidth: 220
        component Meter: Column {
            id: meter
            property string label
            property string icon
            property real value
            property string detail: Math.round(value * 100) + "%"
            property color tint: Theme.accent
            width: 92
            spacing: 6
            Ring {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 80; height: 80; thickness: 6
                value: meter.value
                tint: meter.value > 0.9 ? Theme.error : meter.tint
                Column {
                    anchors.centerIn: parent
                    Icon { anchors.horizontalCenter: parent.horizontalCenter; text: meter.icon; size: 16; color: Theme.subtext }
                    Label { anchors.horizontalCenter: parent.horizontalCenter; text: meter.detail; font { family: Theme.mono; pixelSize: Theme.fs; weight: Font.DemiBold } }
                }
            }
            Label { anchors.horizontalCenter: parent.horizontalCenter; text: meter.label; color: Theme.subtext; font.pixelSize: Theme.fs - 2 }
        }
        Column {
            anchors.centerIn: parent
            spacing: 14
            Grid {
                columns: 2; columnSpacing: 8; rowSpacing: 14
                Meter { label: "Processor"; icon: "memory"; value: SysInfo.cpu }
                Meter { label: "Memory"; icon: "memory_alt"; value: SysInfo.ram; tint: Theme.secondary }
                Meter { label: "Disk"; icon: "hard_drive"; value: SysInfo.disk; tint: Theme.secondary }
                Meter { label: "Heat"; icon: "device_thermostat"; value: SysInfo.temp / 100; detail: SysInfo.temp ? Math.round(SysInfo.temp) + "°" : "—" }
            }
            Label { anchors.horizontalCenter: parent.horizontalCenter; text: "Up for " + SysInfo.uptime; color: Theme.subtext; font.pixelSize: Theme.fs - 2 }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Panels.open("sidebar", "system") }
    }
}
