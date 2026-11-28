pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Who is logged in, for the dashboard: name, user@host and the avatar at
// ~/.face (the standard location login screens also read).
Singleton {
    id: root

    readonly property string user: Quickshell.env("USER")
    readonly property string home: Quickshell.env("HOME")
    property string host: ""
    property string fullName: ""
    readonly property string name: fullName || user
    readonly property string facePath: `${home}/.face`
    property int version: 0 // bumped after a new avatar is copied, to reload the image
    readonly property string avatar: `file://${facePath}?v=${version}`

    function setAvatar(path) {
        copy.command = ["cp", "--", path, facePath];
        copy.running = true;
    }

    FileView {
        path: "/etc/hostname"
        onLoaded: root.host = text().trim()
    }
    // GECOS full name from passwd, if set.
    Process {
        running: true
        command: ["getent", "passwd", root.user]
        stdout: StdioCollector {
            onStreamFinished: root.fullName = (text.split(":")[4] ?? "").split(",")[0].trim()
        }
    }
    Process {
        id: copy
        onExited: root.version++
    }
}
