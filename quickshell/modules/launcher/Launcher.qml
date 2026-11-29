import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Widgets
import qs.services
import qs.components

// Centered popup with modes: apps, windows, clipboard, emoji, keybinds and
// wallpapers (plus a hidden avatar picker opened from the dashboard).
// Tab / Shift+Tab cycle the visible modes; each mode can also be opened
// directly over IPC (`qs ipc call launcher <mode>`).
Item {
    id: root

    property bool open: false
    readonly property Item panel: panelRect
    readonly property bool shown: panelRect.opacity > 0.001 // the window maps only while true
    readonly property string mode: Visibility.launcherMode
    readonly property bool imageGrid: mode === "wallpapers" || mode === "avatar"
    readonly property string home: Quickshell.env("HOME")
    readonly property string query: search.text.trim().toLowerCase()

    readonly property var modes: [
        { id: "apps", icon: "󰀻", label: "Apps", hint: "Search apps" },
        { id: "windows", icon: "󰖯", label: "Windows", hint: "Search open windows" },
        { id: "clipboard", icon: "󰅍", label: "Clipboard", hint: "Search clipboard history" },
        { id: "emoji", icon: "󰞅", label: "Emoji", hint: "Search emoji" },
        { id: "keybinds", icon: "󰌌", label: "Keys", hint: "Search keybinds" },
        { id: "wallpapers", icon: "󰸉", label: "Wallpapers", hint: "Search wallpapers" },
        { id: "avatar", icon: "󰀄", label: "Avatar", hint: "Pick a profile picture from ~/Pictures", hidden: true }
    ]
    readonly property var current: modes.find(m => m.id === mode) ?? modes[0]

    property list<string> wallFiles: []
    property list<string> clipLines: []
    property list<string> emojiLines: []
    property var binds: []
    property bool confirmWipe: false

    readonly property var apps: {
        const all = DesktopEntries.applications.values.filter(e => !e.noDisplay);
        if (!query)
            return all.sort((a, b) => a.name.localeCompare(b.name));
        return all.map(e => ({ e, s: score(e, query) }))
            .filter(x => x.s > 0)
            .sort((a, b) => b.s - a.s || a.e.name.localeCompare(b.e.name))
            .map(x => x.e);
    }
    readonly property var walls: wallFiles.filter(f => f.slice(f.lastIndexOf("/") + 1).toLowerCase().includes(query))

    // Rows for every list mode: { image | glyph | emoji, title, subtitle, hint, run }.
    readonly property var items: {
        if (mode === "apps")
            return apps.map(e => ({
                image: Quickshell.iconPath(e.icon, "application-x-executable"),
                title: e.name,
                subtitle: e.comment || e.genericName,
                run: () => launch(e)
            }));
        let xs = [];
        if (mode === "windows") {
            xs = Hyprland.toplevels.values.map(t => {
                const cls = t.lastIpcObject?.class ?? t.wayland?.appId ?? "";
                const entry = DesktopEntries.heuristicLookup(cls);
                return {
                    image: Quickshell.iconPath(entry?.icon ?? cls, "application-x-executable"),
                    title: t.title || cls,
                    subtitle: entry?.name ?? cls,
                    hint: t.workspace ? `workspace ${t.workspace.id}` : "",
                    run: () => {
                        Visibility.closeAll();
                        t.wayland?.activate();
                    }
                };
            });
        } else if (mode === "clipboard") {
            xs = clipLines.map(line => ({
                glyph: "󰅍",
                title: line.slice(line.indexOf("\t") + 1).replace(/\s+/g, " ").slice(0, 200),
                run: () => copyClip(line)
            }));
        } else if (mode === "emoji") {
            xs = emojiLines.map(line => {
                const sp = line.indexOf(" ");
                const ch = line.slice(0, sp);
                return { emoji: ch, title: line.slice(sp + 1), run: () => copyText(ch) };
            });
        } else if (mode === "keybinds") {
            xs = binds.map(b => ({ glyph: "󰌌", title: b.description, hint: combo(b), run: () => Visibility.closeAll() }));
        }
        return query ? xs.filter(x => `${x.title} ${x.subtitle ?? ""} ${x.hint ?? ""}`.toLowerCase().includes(query)) : xs;
    }

    function score(e, q) {
        const name = e.name.toLowerCase();
        if (name.startsWith(q))
            return 4;
        if (name.split(/\s+/).some(w => w.startsWith(q)))
            return 3;
        if (name.includes(q))
            return 2;
        if ([e.genericName, e.comment, ...e.keywords].join(" ").toLowerCase().includes(q))
            return 1;
        let i = 0;
        for (const c of name)
            if (c === q[i])
                i++;
        return i === q.length ? 0.5 : 0;
    }
    function combo(b) {
        const mods = [[64, "SUPER"], [4, "CTRL"], [8, "ALT"], [1, "SHIFT"]].filter(([m]) => b.modmask & m).map(([, n]) => n);
        return [...mods, b.key].join(" + ");
    }
    function launch(e) {
        Visibility.closeAll();
        // DesktopEntry.execute() does not honour Terminal=true.
        if (e.runInTerminal)
            Quickshell.execDetached(["footclient", ...e.command]);
        else
            e.execute();
    }
    function copyText(s) {
        Visibility.closeAll();
        Quickshell.execDetached(["wl-copy", s]);
    }
    // The cliphist line is passed as an argument, never spliced into the script.
    function copyClip(line) {
        Visibility.closeAll();
        Quickshell.execDetached(["sh", "-c", 'printf "%s" "$1" | cliphist decode | wl-copy', "sh", line]);
    }
    function setWallpaper(path) {
        Visibility.closeAll();
        Quickshell.execDetached([`${home}/.config/hypr/scripts/wallpaper.sh`, "set", path]);
    }
    function setMode(id) {
        Visibility.launcherMode = id;
    }
    function cycle(step) {
        const shown = modes.filter(m => !m.hidden);
        const i = shown.findIndex(m => m.id === mode);
        setMode(shown[(i + step + shown.length) % shown.length].id);
    }
    function pickImage(path) {
        if (mode === "avatar") {
            Visibility.closeAll();
            Profile.setAvatar(path);
        } else {
            setWallpaper(path);
        }
    }
    function activate() {
        if (imageGrid) {
            if (grid.currentIndex >= 0 && grid.currentIndex < walls.length)
                pickImage(walls[grid.currentIndex]);
        } else if (list.currentIndex >= 0 && list.currentIndex < items.length) {
            items[list.currentIndex].run();
        }
    }
    // New results (typing, mode switch) select the first one. Deferred: the
    // views update their models after this, and a filtered ListView otherwise
    // keeps its selection on the last row.
    onItemsChanged: Qt.callLater(() => list.currentIndex = 0)
    onWallsChanged: Qt.callLater(() => grid.currentIndex = 0)

    function reset() {
        search.text = "";
        list.currentIndex = 0;
        grid.currentIndex = 0;
        confirmWipe = false;
        if (imageGrid)
            wallProc.running = true;
        else if (mode === "clipboard")
            clipProc.running = true;
        else if (mode === "keybinds")
            bindProc.running = true;
        else if (mode === "windows")
            Hyprland.refreshToplevels();
        search.forceActiveFocus();
    }

    implicitWidth: panelRect.width
    implicitHeight: panelRect.height

    onOpenChanged: if (open)
        reset()
    onModeChanged: if (open)
        reset()

    Process {
        id: wallProc
        // Wallpapers: the wallpaper folder; avatar: ~/Pictures, 3 levels deep, minus screenshots.
        command: ["find", root.mode === "avatar" ? `${root.home}/Pictures` : `${root.home}/Pictures/Wallpapers`,
            "-maxdepth", root.mode === "avatar" ? "3" : "1", "-type", "f",
            "-not", "-path", "*/Screenshots/*", // screenshots aren't avatar material
            "(", "-iname", "*.jpg", "-o", "-iname", "*.jpeg", "-o", "-iname", "*.png", "-o", "-iname", "*.webp", "-o", "-iname", "*.gif", ")"]
        stdout: StdioCollector {
            onStreamFinished: root.wallFiles = text.split("\n").filter(s => s).sort()
        }
    }
    Process {
        id: clipProc
        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: root.clipLines = text.split("\n").filter(s => s)
        }
    }
    Process {
        id: bindProc
        command: ["hyprctl", "binds", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.binds = JSON.parse(text).filter(b => b.has_description && b.description);
                } catch (e) {
                    console.warn(`launcher: unreadable hyprctl binds output: ${e}`);
                }
            }
        }
    }
    Process {
        id: wipeProc
        command: ["cliphist", "wipe"]
        onExited: clipProc.running = true
    }
    FileView {
        path: Quickshell.shellPath("data/emoji.txt")
        onLoaded: root.emojiLines = text().split("\n").filter(s => s.includes(" "))
    }

    Rectangle {
        id: panelRect

        anchors.centerIn: parent
        width: 825
        height: content.implicitHeight + Style.padding * 2
        // No visible toggle: content stays prepared so the first frame doesn't stall.
        opacity: root.open ? 1 : 0
        scale: root.open ? 1 : 0.92
        clip: true
        color: Colors.alpha(Colors.surface, Style.panelAlpha)
        radius: Style.radius
        border.width: 1
        border.color: Colors.surfaceContainerHighest
        Behavior on opacity { Anim { duration: Style.animFast } }
        Behavior on scale { Anim {} }
        Behavior on height { Anim { duration: Style.animFast } }

        ColumnLayout {
            id: content
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: Style.padding
            spacing: 12

            ListView {
                id: list
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(count, 8) * 65
                visible: !root.imageGrid && count > 0
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                highlightMoveDuration: Style.animFast
                model: ScriptModel {
                    values: root.imageGrid ? [] : root.items
                }
                highlight: Rectangle {
                    radius: Style.radiusSmall
                    color: Colors.surfaceContainerHigh
                }
                delegate: Item {
                    id: row
                    required property var modelData
                    required property int index
                    width: list.width
                    height: 65
                    Accessible.role: Accessible.ListItem
                    Accessible.name: modelData.title

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 16
                        spacing: 14

                        Item {
                            implicitWidth: 40
                            implicitHeight: 40
                            IconImage {
                                anchors.fill: parent
                                visible: row.modelData.image !== undefined
                                source: row.modelData.image ?? ""
                                asynchronous: true
                            }
                            Icon {
                                anchors.centerIn: parent
                                visible: row.modelData.glyph !== undefined
                                text: row.modelData.glyph ?? ""
                                color: Colors.primary
                                font.pixelSize: 22
                            }
                            Text {
                                anchors.centerIn: parent
                                visible: row.modelData.emoji !== undefined
                                text: row.modelData.emoji ?? ""
                                font.pixelSize: 28
                            }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0
                            StyledText {
                                Layout.fillWidth: true
                                text: row.modelData.title
                                elide: Text.ElideRight
                                textFormat: Text.PlainText
                            }
                            StyledText {
                                Layout.fillWidth: true
                                visible: text !== ""
                                text: row.modelData.subtitle ?? ""
                                color: Colors.textVariant
                                font.pixelSize: 14
                                elide: Text.ElideRight
                                textFormat: Text.PlainText
                            }
                        }
                        StyledText {
                            visible: text !== ""
                            text: row.modelData.hint ?? ""
                            color: Colors.textVariant
                            font.pixelSize: 14
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: list.currentIndex = row.index
                        onClicked: row.modelData.run()
                    }
                }
            }

            GridView {
                id: grid
                readonly property int columns: 4
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(3, Math.ceil(count / columns)) * cellHeight
                visible: root.imageGrid && count > 0
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                cellWidth: width / columns
                cellHeight: Math.round(cellWidth * 0.66)
                model: ScriptModel {
                    values: root.imageGrid ? root.walls : []
                }
                delegate: Item {
                    id: wall
                    required property string modelData
                    required property int index
                    width: grid.cellWidth
                    height: grid.cellHeight
                    Accessible.role: Accessible.ListItem
                    Accessible.name: modelData.slice(modelData.lastIndexOf("/") + 1)

                    ClippingRectangle {
                        anchors.fill: parent
                        anchors.margins: 4
                        radius: Style.radiusSmall
                        color: Colors.surfaceContainerHigh
                        Image {
                            anchors.fill: parent
                            source: `file://${wall.modelData}`
                            sourceSize.width: 400
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                        }
                    }
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 2
                        radius: Style.radiusSmall + 2
                        color: "transparent"
                        border.width: 3
                        border.color: Colors.primary
                        visible: wall.GridView.isCurrentItem
                    }
                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: grid.currentIndex = wall.index
                        onClicked: root.pickImage(wall.modelData)
                    }
                }
            }

            StyledText {
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 8
                Layout.bottomMargin: 8
                visible: root.imageGrid ? grid.count === 0 : list.count === 0
                text: root.imageGrid && root.wallFiles.length === 0 ? (root.mode === "avatar" ? "No images in ~/Pictures" : "No images in ~/Pictures/Wallpapers")
                    : root.mode === "clipboard" && root.clipLines.length === 0 ? "Clipboard history is empty"
                    : "No results"
                color: Colors.textVariant
            }

            // Mode tabs
            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Repeater {
                    model: root.modes.filter(m => !m.hidden)
                    delegate: Rectangle {
                        id: tab
                        required property var modelData
                        readonly property bool active: root.mode === modelData.id

                        implicitHeight: 36
                        implicitWidth: tabRow.implicitWidth + 24
                        radius: height / 2
                        color: active ? Colors.primary : tabMouse.containsMouse ? Colors.alpha(Colors.surfaceContainerHigh, Style.cardAlpha) : "transparent"
                        Behavior on color { CAnim {} }
                        Accessible.role: Accessible.PageTab
                        Accessible.name: modelData.label
                        Accessible.selected: active

                        RowLayout {
                            id: tabRow
                            anchors.centerIn: parent
                            spacing: 6
                            Icon {
                                text: tab.modelData.icon
                                font.pixelSize: 15
                                color: tab.active ? Colors.textOnPrimary : Colors.textVariant
                            }
                            StyledText {
                                text: tab.modelData.label
                                font.pixelSize: 13
                                color: tab.active ? Colors.textOnPrimary : Colors.textVariant
                            }
                        }
                        MouseArea {
                            id: tabMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.setMode(tab.modelData.id)
                        }
                    }
                }
                Item { Layout.fillWidth: true }
                // Clear clipboard history: second click within 3 s confirms.
                Rectangle {
                    visible: root.mode === "clipboard" && root.clipLines.length > 0
                    implicitHeight: 36
                    implicitWidth: wipeLabel.implicitWidth + 24
                    radius: height / 2
                    color: root.confirmWipe ? Colors.error : wipeMouse.containsMouse ? Colors.alpha(Colors.surfaceContainerHigh, Style.cardAlpha) : "transparent"
                    Behavior on color { CAnim {} }
                    Accessible.role: Accessible.Button
                    Accessible.name: "Clear clipboard history"
                    StyledText {
                        id: wipeLabel
                        anchors.centerIn: parent
                        text: root.confirmWipe ? "Click again to clear" : "Clear history"
                        font.pixelSize: 13
                        color: root.confirmWipe ? Colors.textOnError : Colors.textVariant
                    }
                    MouseArea {
                        id: wipeMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (!root.confirmWipe) {
                                root.confirmWipe = true;
                                disarm.restart();
                                return;
                            }
                            root.confirmWipe = false;
                            wipeProc.running = true;
                        }
                    }
                    Timer {
                        id: disarm
                        interval: 3000
                        onTriggered: root.confirmWipe = false
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 58
                radius: height / 2
                color: Colors.alpha(Colors.surfaceContainer, Style.cardAlpha)

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 18
                    anchors.rightMargin: 18
                    spacing: 12

                    Icon {
                        text: root.current.icon
                        color: Colors.primary
                    }
                    TextInput {
                        id: search
                        Layout.fillWidth: true
                        color: Colors.text
                        selectionColor: Colors.primary
                        selectedTextColor: Colors.textOnPrimary
                        font.family: Style.font
                        font.pixelSize: 18
                        clip: true
                        Accessible.role: Accessible.EditableText
                        Accessible.name: root.current.hint

                        Keys.onPressed: e => {
                            switch (e.key) {
                            case Qt.Key_Escape:
                                Visibility.closeAll();
                                break;
                            case Qt.Key_Tab:
                                root.cycle(1);
                                break;
                            case Qt.Key_Backtab:
                                root.cycle(-1);
                                break;
                            case Qt.Key_Return:
                            case Qt.Key_Enter:
                                root.activate();
                                break;
                            case Qt.Key_Down:
                                root.imageGrid ? grid.moveCurrentIndexDown() : list.incrementCurrentIndex();
                                break;
                            case Qt.Key_Up:
                                root.imageGrid ? grid.moveCurrentIndexUp() : list.decrementCurrentIndex();
                                break;
                            case Qt.Key_Left:
                            case Qt.Key_Right:
                                if (!root.imageGrid)
                                    return;
                                e.key === Qt.Key_Left ? grid.moveCurrentIndexLeft() : grid.moveCurrentIndexRight();
                                break;
                            default:
                                return;
                            }
                            e.accepted = true;
                        }

                        StyledText {
                            anchors.fill: parent
                            visible: search.text === ""
                            text: root.current.hint
                            color: Colors.outline
                            font.pixelSize: 18
                        }
                    }
                    StyledText {
                        text: "Tab ⇆"
                        color: Colors.outline
                        font.pixelSize: 13
                    }
                }
            }
        }
    }
}
