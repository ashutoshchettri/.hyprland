import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

// Settings > Themes: icons, cursor and fonts for GTK and Qt apps (and the cursor for mango), and the ASCII wallpaper.
Page {
    id: root
    heading: "Themes"

    property bool active: false
    property var icons: []
    property var cursors: []
    property var now: ({})
    readonly property var families: Qt.fontFamilies()
    onActiveChanged: if (active)
        read.running = true

    function split(font) {
        const m = (font ?? "").match(/^(.*) (\d+)$/);
        return m ? { family: m[1], size: Number(m[2]) } : { family: font ?? "", size: 10 };
    }
    function remember(key, value) {
        now = Object.assign({}, now, { [key]: value });
    }
    function font(key, gtkKey, qtKey, family, size) {
        remember(key, `${family} ${size}`);
        Desktop.theme(key, gtkKey, `${family} ${size}`);
        Desktop.qt(`^(${qtKey}=")[^,]*,[^,]*`, `${family},${size}`);
    }

    // One line per theme ("icon name" / "cursor name") and per current setting ("key value").
    Process {
        id: read
        command: ["sh", "-c", `for d in /usr/share/icons/* "$HOME"/.icons/* "$HOME"/.local/share/icons/*; do
                [ -d "$d/cursors" ] && echo "cursor \${d##*/}"
                grep -qs '^Directories=.*apps' "$d/index.theme" && echo "icon \${d##*/}"
            done
            for k in icon-theme cursor-theme cursor-size font-name monospace-font-name; do
                echo "$k $(gsettings get org.gnome.desktop.interface $k | tr -d "'")"
            done`]
        stdout: StdioCollector {
            onStreamFinished: {
                const icons = new Set(), cursors = new Set(), now = {};
                for (const line of text.trim().split("\n")) {
                    const i = line.indexOf(" "), key = line.slice(0, i), value = line.slice(i + 1);
                    if (key === "icon")
                        icons.add(value);
                    else if (key === "cursor")
                        cursors.add(value);
                    else
                        now[key] = value;
                }
                root.icons = [...icons].sort();
                root.cursors = [...cursors].sort();
                root.now = now;
            }
        }
    }

    Process {
        id: ascii
        property string error: ""
        command: [`${Quickshell.env("HOME")}/.config/hypr/scripts/ascii-wallpaper.py`, "color"]
        function make(style) {
            error = "";
            command = [command[0], style];
            running = true;
        }
        stderr: StdioCollector {
            onStreamFinished: ascii.error = text.trim().split("\n").pop()
        }
    }
    Group {
        Line {
            label: "ASCII wallpaper"
            hint: ascii.running ? "Drawing…" : ascii.error || "Redraws the current wallpaper as text"
            Repeater {
                model: ["color", "mono", "original"]
                delegate: Choice {
                    required property string modelData
                    text: modelData[0].toUpperCase() + modelData.slice(1)
                    enabled: !ascii.running
                    onClicked: ascii.make(modelData)
                }
            }
        }
    }

    Picker {
        label: "Icon theme"
        value: root.now["icon-theme"] ?? ""
        options: root.icons
        onPicked: v => {
            root.remember("icon-theme", v);
            Desktop.theme("icon-theme", "gtk-icon-theme-name", v);
            Desktop.qt("^(icon_theme=).*", v);
        }
    }
    Picker {
        label: "Cursor theme"
        value: root.now["cursor-theme"] ?? ""
        options: root.cursors
        onPicked: v => {
            root.remember("cursor-theme", v);
            Desktop.theme("cursor-theme", "gtk-cursor-theme-name", v);
            Desktop.set({ cursor_theme: v });
        }
    }
    Group {
        Tune {
            label: "Cursor size"
            from: 16
            to: 48
            current: Number(root.now["cursor-size"] ?? 24)
            unit: " px"
            onPicked: v => {
                const size = Math.round(v / 4) * 4;
                if (size === current)
                    return;
                root.remember("cursor-size", size);
                Desktop.theme("cursor-size", "gtk-cursor-theme-size", size);
                Desktop.set({ cursor_size: size });
            }
        }
    }

    Picker {
        label: "App font"
        value: root.split(root.now["font-name"]).family
        options: root.families
        onPicked: v => root.font("font-name", "gtk-font-name", "general", v, root.split(root.now["font-name"]).size)
    }
    Picker {
        label: "Monospace font"
        value: root.split(root.now["monospace-font-name"]).family
        options: root.families.filter(f => /mono|code|console|term/i.test(f))
        onPicked: v => {
            root.font("monospace-font-name", "", "fixed", v, root.split(root.now["monospace-font-name"]).size);
            Desktop.terminalFont(v);
        }
    }
    Group {
        Tune {
            label: "App font size"
            from: 8
            to: 16
            current: root.split(root.now["font-name"]).size
            unit: " pt"
            onPicked: v => {
                if (Math.round(v) !== current)
                    root.font("font-name", "gtk-font-name", "general", root.split(root.now["font-name"]).family, Math.round(v));
            }
        }
    }
}
