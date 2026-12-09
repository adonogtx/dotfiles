// Power section of the Control Center (pill-spec.md, Power section).
// Lock and Suspend act on the first click. Log out, Restart and Shut down arm on the first
// click (tile background, icon in label, "Click again" in label) and act on a second click
// within 3 s; the timeout or a click on another row disarms.
// Lock is the Super + Ctrl + Q command and Log out the Super + Shift + E dispatcher
// (hypr/modules/binds.lua). hypridle locks before sleep, so Suspend needs no lock of its own.
// The pill closes first; the action runs 300 ms later from a detached sh, because this
// section is unloaded while the pill closes.
import Quickshell
import QtQuick

Column {
    id: section
    property var panel
    spacing: Theme.blockGap

    property string armed: ""

    readonly property var commands: ({
        lock: ["loginctl", "lock-session"],
        suspend: ["systemctl", "suspend"],
        logout: ["hyprctl", "eval", "hl.dispatch(hl.dsp.exit())"],
        restart: ["systemctl", "reboot"],
        shutdown: ["systemctl", "poweroff"]
    })

    function run(key) {
        armed = ""
        disarm.stop()
        if (panel && panel.host) panel.host.dismissed()
        Quickshell.execDetached(["sh", "-c", "sleep 0.3; exec \"$0\" \"$@\""].concat(commands[key]))
    }

    function choose(key, confirm) {
        if (!confirm || armed === key) { run(key); return }
        armed = key
        disarm.restart()
    }

    Timer { id: disarm; interval: 3000; onTriggered: section.armed = "" }

    Column {
        width: parent.width
        spacing: 2
        Repeater {
            model: [
                { key: "lock", icon: "lock", name: "Lock" },
                { key: "suspend", icon: "moon", name: "Suspend" }
            ]
            ListItem {
                required property var modelData
                width: parent.width
                icon: modelData.icon
                text: modelData.name
                onActivated: section.choose(modelData.key, false)
            }
        }
    }

    Hairline {}

    Column {
        width: parent.width
        spacing: 2
        Repeater {
            model: [
                { key: "logout", icon: "logout", name: "Log out" },
                { key: "restart", icon: "refresh", name: "Restart" },
                { key: "shutdown", icon: "power", name: "Shut down" }
            ]
            ListItem {
                required property var modelData
                readonly property bool isArmed: section.armed === modelData.key
                width: parent.width
                icon: modelData.icon
                text: modelData.name
                current: isArmed
                note: isArmed ? "Click again" : ""
                noteColor: Theme.label
                onActivated: section.choose(modelData.key, true)
            }
        }
    }
}
