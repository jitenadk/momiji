# Making changes yourself

The other docs say *what* is where. This one says *how* to change it, step by step.

| Doc | Read it for |
|---|---|
| [CODEMAP.md](CODEMAP.md) | **Where is the code** for the bar, each panel, each widget; every file in one list |
| [FEATURES.md](FEATURES.md) | What everything does and how to use it |
| [KEYS.md](KEYS.md) | Every key |
| [SETTINGS.md](SETTINGS.md) | Every setting, its default, and where it is in the Settings panel |
| this file | How to change things, how QML works, what to do when something breaks |

## The loop: change, save, look
0. Once: `cd ~/momiji && ./install.sh --link`. Now Momiji runs from this folder instead of a copy, so keep the folder.
   (`./install.sh` goes back to a copy.)
1. Watch for errors in a terminal: `momiji --log -f` (not installed yet? `./try.sh` shows them itself).
2. Open the folder in your editor (`code ~/momiji`).
3. Change something and **save**. The shell reloads by itself within a second.
   For Hyprland files (`hypr/*.lua`), see [Keys](#keys) below.
4. Broken? The terminal names the file and line, like `@widgets/Clock.qml[24:13]: ...`.
   Fix it and save again, or undo with `git restore <file>`.

Make one small change at a time, and commit when it works (see the end of this file).

## QML in five minutes
Every `.qml` file is one thing on screen, made of nested objects:

```qml
import QtQuick
import qs.components              // use the files in shell/components (Button, Label...)
import qs.config                  // Config (settings) and Theme (colours)
import qs.services                // Audio, Net, Panels... (what the computer is doing)

Button {                          // an object; a file called Foo.qml is used as Foo { }
    id: root                      // a name, so other lines in this file can use it
    property int count: 0         // a variable of your own
    icon: "add"                   // set a property
    text: "Clicked " + count      // a *binding*: it updates whenever count changes
    tint: Theme.accent            // colours always come from Theme
    onClicked: count++            // on<Something>: runs when that happens
}
```

The parts you'll meet everywhere:

| You see | It means |
|---|---|
| `text: Audio.volume` | a binding: always shows the current volume, no code needed to update it |
| `onClicked: ...`, `onScrolled: d => ...` | runs when clicked; `d` is how far it scrolled (positive is up) |
| `anchors.fill: parent`, `anchors.centerIn: parent` | place it relative to the object it's in |
| `Row { }`, `Column { }`, `RowLayout { }` | put the things inside next to or under each other |
| `visible: Battery.present` | only show it when that is true |
| `a ? b : c` | if a then b, else c |
| `Config.bar.thickness` | a setting (from `settings.json`) |
| `Theme.accent`, `Theme.fs`, `Theme.radius` | the accent colour, the font size, the corner radius |
| `Panels.toggle("control")` | open or close a panel |
| `Quickshell.execDetached(["notify-send", "Hi"])` | run a program |
| `Behavior on x { NumberAnimation { } }` | animate whenever x changes |
| `pragma Singleton` at the top | there is one of it, used by name from anywhere (Config, Theme, the services) |

Icon names come from https://fonts.google.com/icons (use the name in lowercase with `_`, like `volume_up`).

## Recipes

### Make the bar taller, move it, change the gap
Settings > Bar, or in `~/.config/momiji/settings.json`:
```json
"bar": { "thickness": 44, "gap": 10, "position": "bottom" }
```

### Change the colours
Settings > Look picks a theme. To make your own, copy `shell/themes/nord.json` to
`shell/themes/mine.json` and change the colours; it appears in the list. `wallpaper` makes
colours from the wallpaper. The colour names (`accent`, `surface`, `text`...) are used through
`Theme` in `shell/config/Theme.qml`, which also has the see-through levels (`glass`, `card`, `tint`).

### Change the shape or the roundness
Settings > Look: Leaf, Round or Square, and Rounding. The shape rule itself is
`function corner()` in `shell/config/Theme.qml`.

### Change the clock format
`shell/widgets/Clock.qml`, the `Qt.formatDateTime(clock.date, ...)` lines. `"HH:mm"` is 17:03,
`"h:mm AP"` is 5:03 PM, `"ddd d"` is Mon 21, `"dddd d MMMM"` is Monday 21 December.

### Move, add or remove a widget
Settings > Widgets: click a widget to move or remove it; "Add here" on an island, then pick one.
Or edit the lists in `settings.json`: `"end": ["Tray", "Volume", "Status", "Session"]`.

### Change what clicking a widget does
Open `shell/widgets/<Name>.qml` and find `onClicked` (left click), `onRightClicked`, or
`onScrolled`. For example, to make the Clock open the side panel instead of the dashboard:
```qml
MouseArea { anchors.fill: parent; onClicked: Panels.toggle("sidebar") }
```

### Make a new widget
1. Create `shell/widgets/Greeting.qml`:
   ```qml
   import qs.components
   import qs.config
   import qs.services

   // Says hi. Click for the control center.
   Button {
       text: "Hi"
       tint: Theme.accent
       tip: "A tip shown when you point at it"
       onClicked: Panels.toggle("control")
   }
   ```
2. Settings > Widgets > Add here > Greeting.

A widget is any object. `Button` (clickable), `Pill` (a group of icons and text) and `Icon`
are the usual starting points; copy the closest existing widget and change it.
To hide it sometimes, give it `readonly property bool shown: <condition>`.

### Give a widget a hover card
A short tip: `tip: "text"` on a `Button` or `Pill`. A whole card: make
`shell/cards/GreetingCard.qml` (copy `ClockCard.qml`), then `tipCard: GreetingCard {}` on the
widget. Other objects use `HoverTip { card: GreetingCard {} }` inside them.

### Add a setting, and show it in Settings
1. `shell/config/Config.qml`, in a group, with a comment saying what it is:
   ```qml
   property string greeting: "Hi"      // what the Greeting widget says
   ```
2. Use it: `text: Config.bar.greeting`.
3. In `shell/panels/Settings.qml`, on the page you want, copy a similar line:
   ```qml
   Field { label: "Greeting"; value: Config.bar.greeting; onEdited: v => Config.bar.greeting = v }
   ```
   `Switch` is on/off, `Range` a slider, `Choice` a row of buttons, `Field` text.
4. Add it to [SETTINGS.md](SETTINGS.md) (the tables there are made from the comments in `Config.qml`).

### Add a command to the launcher
In `shell/panels/AppLauncher.qml`, inside `const cmds = [`, add a line:
```js
{ group: "Tools", name: "Open my notes", hint: "In the side panel", icon: "edit_note", run: () => Panels.open("sidebar", "notes"), keep: true },
```
`group` is the heading it goes under: put the line next to the others of its group (a new
name makes a new heading, where its first line is). `keep: true` means the launcher stays open
while the command opens a panel. Type `/` (or press `SUPER+SHIFT+Space`) to see it.

### Add a toggle to the control center
In `shell/panels/ControlCenter.qml`, next to the other `Switch { }` lines:
```qml
Switch { icon: "dark_mode"; title: "Dark"; active: Config.appearance.theme === "mocha"; onClicked: Config.appearance.theme = "mocha" }
```

### Change a panel's size, or which island it grows from
`shell/panels/ShellWindow.qml`. Each `Island` has a `panels:` list, like
`launcher: { w: 660, h: 540, item: launcher }`, and a `want:` list of the panels it opens.

### Make a new panel
1. Create `shell/panels/MyPanel.qml` with an `Item { }` as its root.
2. In `shell/panels/ShellWindow.qml`, choose an island: add `"mypanel"` to its `want:` list,
   `mypanel: { w: 400, h: 300, item: mine }` to its `panels:`, and
   `Component { id: mine; MyPanel {} }` next to the other `Component`s.
3. Open it with `Panels.toggle("mypanel")`, a key (below), or
   `momiji ipc call panel toggle mypanel`.

### Change the animations
Settings > Look: speed (0 turns them off) and motion (bouncy or calm). The curves are
`spring`, `exit` and `smooth` in `shell/config/Theme.qml`; how islands grow is in
`shell/components/Island.qml`. Hyprland's window animations are in `hypr/look.lua`.

### Change how much volume and brightness move
Settings > System > Volume step and Brightness step (`controls` in `settings.json`).

## Keys
Keys live in two Lua files:
- `hypr/shellbinds.lua`: anything that uses the shell (panels, sound, brightness, music, screenshots, lock).
- `hypr/keybinds.lua`: apps, windows, workspaces, hidden workspaces.

To pick a key for something new, follow the same rule as the others:

| Modifier | For |
|---|---|
| `SUPER + key` | opening or doing the main thing |
| `SUPER + SHIFT + key` | the other version of the same key, or moving something (a window, to a workspace) |
| `SUPER + ALT + key` | the window's size and place |
| `SUPER + CTRL + key` | music, recording, the system |

Leave out `SUPER` only for the usual ones (`ALT+Tab`, `Print`, `CTRL+ALT+Del`): without it,
a key is taken from every app. Before using a key, search for it in `SUPER+/`.

Each key is one line, under a `section("Heading")`, which is the heading it gets in `SUPER+/`:
```lua
section("Apps")
bind("SUPER + G", "steam", "Steam")                       -- run a program
bind("SUPER + SHIFT + G", "steam", "*Steam")              -- * also puts it under Most used
bind("SUPER + Y", shell("control"), "Control center")     -- open something in the shell
bind({ "SUPER + I", "XF86Tools" }, shell("settings"), "Settings")   -- two keys, one action
bind("SUPER + U", "brightnessctl s 100%", "Full brightness", { locked = true })
```
- Keys are joined with `+`: `SUPER`, `CTRL`, `ALT`, `SHIFT`, then the key: a letter, `Return`,
  `Space`, `Tab`, `Escape`, `Slash`, `bracketleft`, `F1`, `Print`, `mouse:272` (left button)...
  To learn a key's name, install `wev`, run it and press the key.
- Flags: `locked = true` works on the lock screen too, `repeating = true` repeats while held.
- `shell("name")` calls the shell; the names are in `shell/services/Shortcuts.qml`. For a new one,
  add a line there: `Key { name: "greet"; onPressed: Panels.toggle("control") }`.
- Changing what a key does: change its line. A key bound twice keeps the last one.

Save, and Hyprland reloads by itself (or run `hyprctl reload`, or press "Load the keys again" in
Settings > Keys). Check the file before logging out:
`Hyprland --verify-config --config ~/momiji/hypr/hyprland.lua`.
Then update [KEYS.md](KEYS.md): `python3 ~/momiji/docs/make-keys.py`.

**Only for you?** Put the line in `~/.config/momiji/keys.lua` instead. It loads last, so it replaces
Momiji's key, and updates never touch it. `bind`, `section`, `shell` and `settings` are ready to use there.

**While you try Momiji** (`./try.sh`), Hyprland still runs your own config. The shell loads
Momiji's keys over it after every reload, so `SUPER+/` shows them all. Settings > Keys
can limit that to the shell's own keys.

## When something breaks
- Read the log: `momiji --log`. The first error is usually the real one.
- `console.log("here", value)` prints there too.
- Saving a file with an error leaves the old shell running; fix it and save again.
- A widget that fails shows nothing and prints `Bar widget failed to load: Name`.
- Keys not working: open `SUPER+/`; if the key isn't there, press "Load the keys again" in
  Settings > Keys, and look for errors with `hyprctl eval 'dofile("'$HOME'/momiji/hypr/keybinds.lua")'`.
- Everything stuck: `SUPER+CTRL+ALT+R` restarts the shell (it keeps the lock screen up if locked).
- Stuck on the lock screen, or anywhere: `Ctrl+Alt+F3`, log in, `~/.local/share/momiji/rescue.sh` (FEATURES.md, Lock screen).
- Typing the password after a sleep feels slow: `momiji --log | grep "after a sleep"` says how long the slowest
  key took to show (under 50 ms is good). Momiji asks Hyprland to draw again after a wake (`redraw` in `services/Logind.qml`).
- A plain black lock screen with only the time and a password box is hyprlock, the spare one. It shows when the shell isn't
  running. Used `--link` and moved the folder? Run `./install.sh --link` again, then log out and in.
- Hyprland's "lock screen died" screen: `SUPER+ALT+L` brings up hyprlock in its place.
- An update broke something: `momiji --rollback`.
- `git diff` shows what you changed; `git restore <file>` throws that file's changes away.

## Save your work, and share it
```sh
cd ~/momiji
git status                  # what changed
git add -A
git commit -m "Add a greeting widget"
```
Commit after each small change that works, so there's always a good version to go back to.
For a big experiment, use a branch: `git switch -c my-idea` (and `git switch main` to go back).

To keep your version online, or offer a change to Momiji: press *Fork* on GitHub, push your branch
to the fork, and open a pull request.

**What belongs where:** anything true for everyone goes in this repo. Anything about you or your computer
(apps, screens, city, wallpaper, your own keys) goes in `~/.config/momiji/`, and notes and to-dos are in
`~/.local/state/momiji/`; neither is ever part of the repo. Never put passwords or keys in these files.

## Release a version
1. New or dropped package? Change its line in `packages`.
2. Raise the number in `VERSION`: the last part for fixes, the middle one for new things. Say what changed in `CHANGELOG.md`.
3. Commit, then `git tag v$(cat VERSION) && git push origin main --tags`. `momiji --update` gets whatever is on `main`.

## Keep the docs right
When you add something, add a line to the doc it belongs in:
a feature to [FEATURES.md](FEATURES.md), a file to the list in [CODEMAP.md](CODEMAP.md) (and a
first-line comment in the file saying what it is), a setting as a comment in `Config.qml` and in
[SETTINGS.md](SETTINGS.md), a key by running `docs/make-keys.py`.

## Learn more
- Quickshell: https://quickshell.org/docs/
- QML: https://doc.qt.io/qt-6/qmlapplications.html
- Hyprland's Lua config: https://wiki.hypr.land
- Icon names: https://fonts.google.com/icons
