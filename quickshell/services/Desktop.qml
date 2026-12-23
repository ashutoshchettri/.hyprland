pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

// Settings for the desktop outside the shell: mango options and monitor rules, and the GTK/Qt
// themes and fonts. Only values changed in Settings are written; the rest keep the repo's configs.
Singleton {
    id: root

    function get(key, fallback) {
        return Settings.wm[key] ?? fallback;
    }
    // values: { mango_key: value }
    function set(values) {
        Settings.wm = Object.assign({}, Settings.wm, values);
        apply.restart();
    }
    // rule: the part of a monitor_rule after the name; "" drops the override.
    function setMonitor(name, rule) {
        const next = Object.assign({}, Settings.monitors, { [name]: rule });
        if (rule === "")
            delete next[name];
        Settings.monitors = next;
        apply.restart();
    }

    // Sliders report every step: write once they stop.
    Timer {
        id: apply
        interval: 300
        onTriggered: {
            const rules = Object.entries(Settings.monitors).map(([n, r]) => `monitor_rule=name:^${n}$,${r}\n`);
            const options = Object.entries(Settings.wm).map(([k, v]) => `${k}=${v}\n`);
            file.setText("# Written by the shell's Settings; mango/config.conf includes it.\n" + rules.join("") + options.join(""));
        }
    }
    FileView {
        id: file
        path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/quickshell/mango.conf"
        printErrors: false
        onSaved: Mango.dispatch("reload_config")
    }

    // ---------- GTK and Qt: theme, cursor and font names ----------
    // gsettings for running apps, the ini files for the ones that read those.
    function theme(key, gtkKey, value) {
        Quickshell.execDetached(["sh", "-c", `gsettings set org.gnome.desktop.interface "$1" "$3"
            for f in "$HOME"/.config/gtk-3.0/settings.ini "$HOME"/.config/gtk-4.0/settings.ini; do
                [ -f "$f" ] && [ -n "$2" ] && sed -i "s|^$2=.*|$2=$4|" "$f"
            done`, "sh", key, gtkKey, String(value), sedSafe(value)]);
    }
    // Rewrites one line of qt6ct.conf; `pattern` keeps what it captures.
    function qt(pattern, value) {
        Quickshell.execDetached(["sh", "-c", `sed -i -E "s|$1|\\1$2|" "$HOME/.config/qt6ct/qt6ct.conf"`, "sh", pattern, sedSafe(value)]);
    }
    // foot and kitty name their font in their own configs.
    function terminalFont(family) {
        Quickshell.execDetached(["sh", "-c", `sed -i -E "s|^(font=)[^:]*|\\1$1|" "$HOME/.config/foot/foot.ini"
            sed -i -E "s|^(font_family +).*|\\1$1|" "$HOME/.config/kitty/kitty.conf"`, "sh", sedSafe(family)]);
    }
    function sedSafe(v) {
        return String(v).replace(/[\\&|]/g, "\\$&");
    }
}
