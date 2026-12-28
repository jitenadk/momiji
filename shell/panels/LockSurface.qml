import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.components
import qs.config
import qs.services

// What one monitor shows while locked: wallpaper, day and time, password box, music, battery.
// Its looks are in Settings > Lock (Config.lock). Settings can also show it without locking
// (panels/LockPreview.qml), so lock is either the real one (Lock.qml) or a pretend one.
Item {
    id: root
    required property var lock
    readonly property var set: Config.lock
    SystemClock { id: clock; precision: SystemClock.Minutes }

    // For the first 30 seconds after a sleep, measure how long a key takes to show, and write the
    // slowest to the log (qs log). Only the time: nothing about the password.
    property real keyAt: 0
    property real slowest: 0
    Connections {
        target: root.Window.window
        enabled: root.keyAt > 0
        function onFrameSwapped() {
            const took = Date.now() - root.keyAt;
            root.keyAt = 0;
            if (took > root.slowest) { root.slowest = took; console.info("Lock screen after a sleep: slowest key so far took", took, "ms to show"); }
        }
    }
    Connections { target: LockState; function onWokeAtChanged() { root.slowest = 0; root.keyAt = 0; } }

    // Sleep takes the keyboards away and brings them back. Qt then leaves the window inactive and drops
    // every key until you click the password box, so the box takes the focus back by itself.
    Timer { interval: 50; repeat: true; running: LockState.locked && !input.activeFocus; onTriggered: input.forceActiveFocus() }

    // Colours: the shell's own, or a theme only for this screen (Config.lock.theme)
    property var own: null
    FileView {
        path: root.set.theme === "same" ? "" : Quickshell.shellPath("themes/" + root.set.theme + ".json")
        blockLoading: true
        printErrors: false
        onPathChanged: if (!path) root.own = null
        onLoaded: { try { root.own = JSON.parse(text()); } catch (e) { root.own = null; } }
        onLoadFailed: root.own = null
    }
    readonly property color bg: own?.bg ?? Theme.bg
    readonly property color fg: own?.text ?? Theme.text
    readonly property color subtext: own?.subtext ?? Theme.subtext
    readonly property color accent: own?.accent ?? Theme.accent
    readonly property color onAccent: own?.onAccent ?? Theme.onAccent
    readonly property color error: own?.error ?? Theme.error
    readonly property bool light: bg.hslLightness > 0.5

    // A font that isn't installed falls back to the shell's
    function font(name: string): string { return name && Qt.fontFamilies().includes(name) ? name : Config.appearance.font; }

    // Wallpaper, softly blurred and darkened toward the bottom. Drawn once and kept (layer):
    // without that, the whole blur was worked out again for every key and every cursor blink.
    Item {
        anchors.fill: parent
        layer.enabled: true
        Rectangle { anchors.fill: parent; color: root.bg }
        Image {
            id: paper
            anchors.fill: parent
            source: Config.picture ? "file://" + Config.picture : ""
            fillMode: Image.PreserveAspectCrop
            sourceSize: Qt.size(root.width, 0)
            visible: false
        }
        MultiEffect {
            anchors.fill: parent
            visible: paper.status === Image.Ready
            source: paper
            blurEnabled: root.set.blur > 0
            blur: root.set.blur
            blurMax: 48
            brightness: root.light ? 0.08 : -0.12
            saturation: 0.1
        }
        // A light theme's dark text needs a lighter picture under it
        Rectangle { anchors.fill: parent; color: root.bg; opacity: Math.max(root.light ? 0.45 : 0, root.set.dim) }
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.35; color: "transparent" }
                GradientStop { position: 1.0; color: Qt.alpha(root.bg, 0.85) }
            }
        }
    }

    // Large text, fitted to the screen's width, with a soft shadow. Kept until it changes.
    component Big: Item {
        id: big
        property string text
        property string family
        property real size
        property real spacing: 0
        property int weight: Font.Normal
        anchors.horizontalCenter: parent?.horizontalCenter
        width: root.width * 0.86
        height: words.implicitHeight
        layer.enabled: true
        Text {
            id: words
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            fontSizeMode: Text.HorizontalFit
            minimumPixelSize: 20
            text: big.text
            color: root.fg
            // letterSpacing also adds a gap after the last letter; the padding evens it out
            leftPadding: big.spacing
            font { family: big.family; pixelSize: Math.max(20, Math.round(big.size)); weight: big.weight; letterSpacing: big.spacing }
            layer.enabled: true
            layer.effect: MultiEffect { shadowEnabled: true; shadowBlur: 0.8; shadowOpacity: root.light ? 0.15 : 0.5 }
        }
    }

    Item {
        id: content
        anchors.fill: parent
        opacity: 0
        scale: 0.97
        Component.onCompleted: { opacity = 1; scale = 1; }
        Behavior on opacity { NumberAnimation { duration: Theme.dur(500); easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: Theme.dur(500); easing.type: Easing.OutCubic } }

        // The styles (Config.lock.style): day = the day large, the time under it;
        // time = the time large; minimal = a small time and nothing else but the password box
        Column {
            readonly property string style: root.set.style
            // Very large sizes: the whole block shrinks rather than run into your picture
            transformOrigin: Item.Top
            scale: Math.min(1, (entry.y - y - 24) / Math.max(1, height))
            anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: root.height * (style === "minimal" ? 0.24 : 0.15) }
            width: parent.width
            spacing: root.height * 0.018
            Big {
                visible: parent.style === "day"
                text: Qt.formatDate(clock.date, "dddd").toUpperCase()
                family: root.font(root.set.dayFont)
                size: root.height * root.set.daySize / 100
                spacing: size * 0.08
            }
            Big {
                text: Qt.formatTime(clock.date, Config.appearance.clock24 ? "HH:mm" : "h:mm AP")
                family: root.font(root.set.timeFont)
                weight: Font.Light
                size: root.height * root.set.timeSize / 100 * (parent.style === "time" ? 1.4 : parent.style === "minimal" ? 0.7 : 1)
            }
            Rectangle {
                visible: root.set.date && parent.style !== "minimal"
                anchors.horizontalCenter: parent.horizontalCenter
                width: date.implicitWidth + 36; height: date.implicitHeight + 18; radius: height / 2
                color: Qt.alpha(root.bg, 0.55)
                Label { id: date; anchors.centerIn: parent; text: Qt.formatDate(clock.date, parent.parent.style === "day" ? "d MMMM yyyy" : "dddd, d MMMM"); font.pixelSize: Theme.fs + 3; color: root.accent }
            }
        }

        // Password box
        Column {
            id: entry
            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: parent.height * 0.14 - 20 }
            spacing: 12
            // Your picture (~/.face, where other login screens look too), if there is one
            ClippingRectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: root.set.picture && face.status === Image.Ready
                width: 84; height: 84; radius: 42
                color: "transparent"
                border { width: 2; color: Qt.alpha(root.accent, 0.8) }
                Image { id: face; anchors.fill: parent; source: "file://" + Quickshell.env("HOME") + "/.face"; sourceSize: Qt.size(168, 168); fillMode: Image.PreserveAspectCrop }
            }
            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: root.set.picture
                text: "Hi, " + Quickshell.env("USER")
                color: root.fg
                font { pixelSize: Theme.fs + 4; weight: Font.DemiBold }
            }
            Rectangle {
                id: box
                anchors.horizontalCenter: parent.horizontalCenter
                width: 340; height: 56
                radius: 28
                color: Qt.alpha(root.bg, 0.75)
                border { width: 2; color: root.lock.message ? root.error : input.text || root.lock.checking ? root.accent : Qt.alpha(root.fg, 0.15) }
                Behavior on border.color { ColorAnimation { duration: Theme.dur(200) } }

                // Shake on a wrong password
                property int fails: root.lock.fails
                onFailsChanged: if (fails > 0) shake.restart()
                transform: Translate { id: nudge }
                SequentialAnimation {
                    id: shake
                    NumberAnimation { target: nudge; property: "x"; to: -14; duration: 50 }
                    NumberAnimation { target: nudge; property: "x"; to: 12; duration: 70 }
                    NumberAnimation { target: nudge; property: "x"; to: -8; duration: 70 }
                    NumberAnimation { target: nudge; property: "x"; to: 0; duration: 60 }
                }

                Icon { id: key; x: 18; anchors.verticalCenter: parent.verticalCenter; text: "lock"; color: root.accent; filled: true }
                TextInput {
                    id: input
                    anchors { left: key.right; right: go.left; margins: 12; top: parent.top; bottom: parent.bottom }
                    verticalAlignment: TextInput.AlignVCenter
                    echoMode: TextInput.Password
                    passwordCharacter: "●"
                    font { family: Config.appearance.font; pixelSize: Theme.fs + 3; letterSpacing: 2 }
                    color: root.fg
                    clip: true
                    focus: true         // stays on during a check, so no key is lost
                    text: root.lock.password
                    onTextEdited: { if (!root.keyAt && Date.now() - LockState.wokeAt < 30000) root.keyAt = Date.now(); root.lock.password = text; root.lock.message = ""; }
                    onAccepted: root.lock.submit()
                    Keys.onEscapePressed: root.lock.clearBox()
                    Keys.onPressed: e => { if (e.key === Qt.Key_CapsLock) capsSoon.restart(); e.accepted = false; }
                    Timer { id: capsSoon; interval: 120; onTriggered: root.lock.readCaps() }
                    Component.onCompleted: forceActiveFocus()
                    Label {
                        anchors.fill: parent
                        visible: !parent.text
                        verticalAlignment: Text.AlignVCenter
                        // During a check: the dots of the password being checked
                        readonly property bool busy: root.lock.checking && root.lock.trying !== ""
                        text: busy ? "●".repeat(root.lock.trying.length) : "Password"
                        color: busy ? root.fg : root.subtext
                        font { letterSpacing: busy ? 2 : 0; pixelSize: busy ? Theme.fs + 3 : Theme.fs }
                    }
                }
                Rectangle {
                    id: go
                    readonly property bool on: input.text.length > 0 || root.lock.checking
                    anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                    width: 40; height: 40; radius: 20
                    color: on ? root.accent : over.containsMouse ? Qt.alpha(root.fg, 0.1) : "transparent"
                    Behavior on color { ColorAnimation { duration: Theme.dur(150) } }
                    Icon { anchors.centerIn: parent; text: root.lock.checking ? "hourglass_top" : "arrow_forward"; color: go.on ? root.onAccent : root.fg; filled: go.on }
                    MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.lock.submit() }
                }
            }
            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 560; height: 40      // room for two lines, so the box never moves
                wrapMode: Text.Wrap
                horizontalAlignment: Text.AlignHCenter
                text: root.lock.message || (root.lock.capsLock ? "Caps Lock is on" : "")
                color: root.lock.message ? root.error : root.accent
            }
        }

        // What's playing, bottom left. Hidden while nothing plays, unless you paused it right here
        Row {
            id: music
            property bool pausedHere: false
            readonly property bool playing: Player.active?.isPlaying ?? false
            readonly property bool on: root.set.music && Player.active !== null && (playing || pausedHere)
            onPlayingChanged: if (playing) pausedHere = false
            opacity: on ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Theme.dur(250) } }
            anchors { left: parent.left; bottom: parent.bottom; margins: 28 }
            spacing: 12
            Cover { width: 52; height: 52; source: Player.active?.trackArtUrl ?? "" }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                Label { width: Math.min(implicitWidth, 260); text: Player.title; color: root.fg; font.weight: Font.DemiBold }
                Label { width: Math.min(implicitWidth, 260); text: Player.artist; color: root.subtext; font.pixelSize: Theme.fs - 1 }
            }
            Button {
                anchors.verticalCenter: parent.verticalCenter
                icon: music.playing ? "pause" : "play_arrow"; tint: root.fg
                implicitWidth: 38; implicitHeight: 38; base: Qt.alpha(root.bg, 0.5)
                onClicked: { music.pausedHere = music.playing; Player.active?.togglePlaying(); }
            }
            Button { anchors.verticalCenter: parent.verticalCenter; icon: "skip_next"; tint: root.fg; implicitWidth: 38; implicitHeight: 38; base: Qt.alpha(root.bg, 0.5); onClicked: Player.active?.next() }
        }

        // Battery, bottom right
        Row {
            visible: Battery.present
            anchors { right: parent.right; bottom: parent.bottom; margins: 28 }
            spacing: 6
            Icon { text: Battery.charging ? "battery_charging_full" : "battery_full"; color: root.subtext; filled: true }
            Label { text: Battery.percent + "%"; color: root.subtext }
        }
    }
}
