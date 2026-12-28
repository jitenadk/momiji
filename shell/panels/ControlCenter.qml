import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.components
import qs.config
import qs.services

// The control center (SUPER+A, or click the status icons): toggles, sliders, quick actions,
// music and notifications. It also shows the Wi-Fi, Bluetooth and sound pages (Panels.query picks one).
Item {
    id: root
    property string page: Panels.query || "main"
    Connections { target: Panels; function onQueryChanged() { root.page = Panels.query || "main"; } }

    component Switch: Tile { Layout.fillWidth: true; Layout.preferredWidth: 1; status: active ? "On" : "Off" }

    Loader {
        anchors { fill: parent; margins: 18 }
        sourceComponent: root.page === "wifi" ? wifi : root.page === "bluetooth" ? bluetooth : root.page === "sound" ? sound : main
    }
    Component { id: wifi; WifiMenu { onBack: root.page = "main" } }
    Component { id: bluetooth; BluetoothMenu { onBack: root.page = "main" } }
    Component { id: sound; AudioMenu { onBack: root.page = "main" } }

    Component {
        id: main
        ColumnLayout {
            spacing: 12
            SystemClock { id: clock; precision: SystemClock.Minutes }
            Component.onCompleted: Brightness.refresh()
            RowLayout {
                Column {
                    Layout.fillWidth: true
                    Label { text: Qt.formatDateTime(clock.date, Config.appearance.clock24 ? "HH:mm" : "h:mm AP"); font.pixelSize: 34; font.bold: true; color: Theme.accent }
                    Label { text: Qt.formatDateTime(clock.date, "dddd, d MMMM"); color: Theme.subtext }
                }
                Button { icon: "settings"; tip: "Settings"; base: Theme.card; implicitWidth: 42; implicitHeight: 42; onClicked: Panels.open("settings") }
                Button { icon: "power_settings_new"; tip: "Power menu"; tint: Theme.error; base: Theme.card; implicitWidth: 42; implicitHeight: 42; onClicked: Panels.open("session") }
            }
            GridLayout {
                columns: 2; columnSpacing: 8; rowSpacing: 8
                Switch {
                    menu: true; icon: Net.icon; title: Net.wired ? "Wired" : "Wi-Fi"
                    active: Net.wired || Net.active !== null; status: Net.name
                    onClicked: Net.toggleWifi(); onOpened: root.page = "wifi"
                }
                Switch {
                    menu: true; icon: Net.btIcon; title: "Bluetooth"
                    active: Net.bluetooth; status: !Net.bluetooth ? "Off" : Net.btDevice?.name ?? "On"
                    onClicked: Net.toggleBluetooth(); onOpened: root.page = "bluetooth"
                }
                Switch { icon: Audio.micMuted ? "mic_off" : "mic"; title: "Microphone"; active: !Audio.micMuted; status: active ? "On" : "Muted"; onClicked: Audio.toggleMic() }
                Switch {
                    icon: "do_not_disturb_on"; title: "Quiet"
                    active: Notifs.quiet
                    status: Config.notifications.doNotDisturb ? "No popups" : active ? "While gaming" : "Off"
                    onClicked: Config.notifications.doNotDisturb = !Config.notifications.doNotDisturb
                }
                Switch {
                    icon: "nightlight"; title: "Night light"
                    active: Config.nightLight.enabled
                    status: active ? Config.nightLight.temperature + " K" : "Off"
                    onClicked: Config.nightLight.enabled = !Config.nightLight.enabled
                }
                Switch { icon: "coffee"; title: "Keep awake"; active: Toggles.keepAwake; onClicked: Toggles.keepAwake = !Toggles.keepAwake }
                Switch { icon: "sports_esports"; title: "Game mode"; active: Toggles.gameMode; onClicked: Toggles.gameMode = !Toggles.gameMode }
                Switch { icon: "hide_source"; title: "Hide the bar"; active: Panels.barHidden; status: active ? "Hidden" : "Off"; onClicked: Panels.barHidden = !Panels.barHidden }
            }
            // Power profile. Auto follows the charger, the battery, game mode and how busy the CPU is;
            // the profile it chose is coloured. Hidden when the computer has no power profiles service.
            ColumnLayout {
                visible: Power.available
                spacing: 6
                Segments {
                    Layout.fillWidth: true
                    // Only the profiles this computer has (Power.choices)
                    model: [{ id: -1, icon: "auto_mode", text: "Auto", tip: "Picks one by itself" }].concat(Power.choices.map(p => ({ id: p, icon: Power.icons[p], tip: Power.names[p] })))
                    current: Power.auto ? -1 : Power.profile
                    hinted: Power.profile
                    onPicked: id => id === -1 ? Power.setAuto() : Power.pick(id)
                }
                Label {
                    Layout.fillWidth: true
                    text: Power.name + (Power.auto ? "  ·  " + Power.reason : "  ·  picked by hand")
                        + (Power.firmware ? "  ·  firmware: " + Power.firmware : "") + (Power.degraded ? "  ·  held back: " + Power.degraded : "")
                    color: Theme.subtext
                    font.pixelSize: Theme.fs - 2
                    horizontalAlignment: Text.AlignHCenter
                }
            }
            RowLayout {
                spacing: 6
                Slider { Layout.fillWidth: true; icon: Audio.icon; value: Audio.muted ? 0 : Audio.volume; text: Audio.muted ? "muted" : Math.round(Audio.volume * 100); onMoved: v => Audio.setVolume(v) }
                Button { icon: "tune"; tip: "Speakers, microphones and apps"; implicitWidth: 38; implicitHeight: 38; base: Theme.card; onClicked: root.page = "sound" }
            }
            Slider { Layout.fillWidth: true; visible: Brightness.available; icon: "brightness_medium"; value: Brightness.value; text: Math.round(Brightness.value * 100); onMoved: v => Brightness.set(v) }
            // Microphone level, while the microphone is on (like the warmth below)
            Slider { Layout.fillWidth: true; visible: Audio.source !== null && !Audio.micMuted; icon: "mic"; value: Audio.micVolume; text: Math.round(Audio.micVolume * 100); onMoved: v => Audio.setMicVolume(v) }
            // Warmth, while the night light is on (left is warmer)
            Slider {
                Layout.fillWidth: true
                visible: Config.nightLight.enabled
                icon: "nightlight"
                value: (Config.nightLight.temperature - 2500) / 3500
                text: Config.nightLight.temperature + " K"
                onMoved: v => Config.nightLight.temperature = Math.round((2500 + v * 3500) / 100) * 100
            }
            // Quick actions. The panel closes first, so it isn't in the picture.
            RowLayout {
                spacing: 6
                readonly property string scripts: Quickshell.shellPath("../hypr/scripts/")
                component Action: Button {
                    property var run
                    property bool keep: false
                    Layout.fillWidth: true
                    implicitHeight: 40
                    base: Theme.card
                    onClicked: { if (!keep) Panels.close(); run(); }
                }
                Action { icon: "screenshot_region"; tip: "Screenshot an area"; run: () => Quickshell.execDetached(["sh", "-c", "sleep 0.4; exec \"$0\" area", parent.scripts + "screenshot.sh"]) }
                Action { tip: Toggles.recording ? "Stop recording" : "Record the screen"; icon: Toggles.recording ? "stop_circle" : "screen_record"; tint: Toggles.recording ? Theme.error : Theme.text; run: () => Toggles.toggleRecording() }
                Action { icon: "colorize"; tip: "Pick a colour"; run: () => Quickshell.execDetached(["sh", "-c", "sleep 0.4; hyprpicker -a"]) }
                Action { icon: "wallpaper"; tip: "Wallpapers"; keep: true; run: () => Panels.open("wallpapers") }
                Action { tip: "Side panel"; icon: Config.sidebar.side === "left" ? "left_panel_open" : "right_panel_open"; keep: true; run: () => Panels.open("sidebar") }
                Action { icon: "keyboard"; tip: "Every key"; keep: true; run: () => Panels.open("keys") }
                Action { icon: "lock"; tip: "Lock"; run: () => LockState.locked = true }
            }
            Shaped {
                Layout.fillWidth: true
                visible: Player.active !== null
                implicitHeight: 84
                radius: Theme.radius
                color: Theme.card
                Cover { id: art; x: 12; y: 12; width: 60; height: 60; source: Player.active?.trackArtUrl ?? "" }
                Column {
                    anchors { left: art.right; right: controls.left; margins: 10; verticalCenter: parent.verticalCenter }
                    Label { width: parent.width; text: Player.title; font.bold: true }
                    Label { width: parent.width; text: Player.artist; color: Theme.subtext }
                }
                Row {
                    id: controls
                    anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                    Button { implicitWidth: 34; icon: "skip_previous"; onClicked: Player.active.previous() }
                    Button { implicitWidth: 34; icon: Player.active?.isPlaying ? "pause" : "play_arrow"; active: true; onClicked: Player.active.togglePlaying() }
                    Button { implicitWidth: 34; icon: "skip_next"; onClicked: Player.active.next() }
                }
            }
            RowLayout {
                Label { Layout.fillWidth: true; text: "Notifications"; font.bold: true }
                Button { visible: Notifs.all.length > 0; text: "Clear"; implicitHeight: 28; onClicked: Notifs.clear() }
            }
            ListView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                spacing: 8
                model: ScriptModel { values: Notifs.all }
                boundsBehavior: Flickable.StopAtBounds
                remove: Transition { NumberAnimation { properties: "opacity"; to: 0; duration: Theme.dur(160) } }
                displaced: Transition { NumberAnimation { properties: "y"; duration: Theme.dur(300); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }
                delegate: NotificationCard { required property var modelData; notif: modelData; showApp: true; width: ListView.view.width }
                Label { anchors.centerIn: parent; visible: parent.count === 0; text: "All caught up"; color: Theme.subtext }
            }
        }
    }
}
