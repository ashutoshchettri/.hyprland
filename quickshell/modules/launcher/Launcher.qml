import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Widgets
import qs.services
import qs.components

// Rises out of the bottom frame strip, centered, search at the bottom. Each mode opens on its own keybind or over
// IPC (`qs ipc call launcher <mode>`); there is no mode switcher.
// - apps, windows, clipboard, emoji, keybinds: list
// - wallpapers, avatar (from the dashboard): carousel with the selection in
//   the middle
Item {
    id: root

    property bool open: false
    readonly property Item panel: panelRect
    readonly property int fillet: Style.radius
    readonly property bool shown: panelRect.y < root.height - 0.5 // the window maps only while any of it is on screen
    readonly property string mode: Visibility.launcherMode
    readonly property bool imageGrid: mode === "wallpapers" || mode === "avatar"
    readonly property string home: Quickshell.env("HOME")
    readonly property string query: search.text.trim().toLowerCase()

    readonly property var modes: [
        { id: "apps", icon: "󰀻", hint: "Search apps" },
        { id: "windows", icon: "󰖯", hint: "Search open windows" },
        { id: "clipboard", icon: "󰅍", hint: "Search clipboard history" },
        { id: "emoji", icon: "󰞅", hint: "Search emoji" },
        { id: "keybinds", icon: "󰌌", hint: "Search keybinds" },
        { id: "wallpapers", icon: "󰸉", hint: "Search wallpapers" },
        { id: "avatar", icon: "󰀄", hint: "Pick a profile picture from ~/Pictures" }
    ]
    readonly property var current: modes.find(m => m.id === mode) ?? modes[0]

    property list<string> wallFiles: []
    property list<string> clipLines: []
    property list<string> emojiLines: []
    property var binds: []
    property bool confirmWipe: false

    readonly property var apps: {
        const all = DesktopEntries.applications.values.filter(e => !e.noDisplay);
        if (!query) {
            // Recently launched apps fill the first row, the rest follow A-Z.
            const recent = Settings.recentApps.map(id => all.find(e => e.id === id)).filter(e => e);
            return [...recent, ...all.filter(e => !recent.includes(e)).sort((a, b) => a.name.localeCompare(b.name))];
        }
        return all.map(e => ({ e, s: score(e, query) }))
            .filter(x => x.s > 0)
            .sort((a, b) => b.s - a.s || a.e.name.localeCompare(b.e.name))
            .map(x => x.e);
    }
    readonly property var walls: wallFiles.filter(f => f.slice(f.lastIndexOf("/") + 1).toLowerCase().includes(query))

    // Rows for the list modes: { image | clipImage | glyph | emoji, title, subtitle, hint, run }.
    readonly property var items: {
        let xs = [];
        if (mode === "apps") {
            // Already scored and filtered by `apps`, so it skips the text filter below.
            const rows = apps.map(e => ({
                image: Quickshell.iconPath(e.icon, "application-x-executable"),
                title: e.name,
                subtitle: e.genericName || e.comment,
                run: () => launch(e)
            }));
            const answer = calculate(query);
            return answer ? [{ glyph: "󰃬", title: answer, subtitle: "Enter to copy", run: () => copyText(answer) }, ...rows] : rows;
        }
        if (mode === "windows" && Niri.active) {
            xs = Niri.windows.map(w => {
                const entry = DesktopEntries.heuristicLookup(w.app_id ?? "");
                return {
                    image: Quickshell.iconPath(entry?.icon ?? w.app_id ?? "", "application-x-executable"),
                    title: w.title || w.app_id,
                    subtitle: entry?.name ?? w.app_id,
                    hint: `workspace ${Niri.workspaces.find(s => s.id === w.workspace_id)?.idx ?? ""}`,
                    run: () => {
                        Visibility.closeAll();
                        Niri.focusWindow(w.id);
                    }
                };
            });
        } else if (mode === "windows" && Mango.active) {
            xs = Mango.windows.map(w => {
                const entry = DesktopEntries.heuristicLookup(w.appid ?? "");
                return {
                    image: Quickshell.iconPath(entry?.icon ?? w.appid ?? "", "application-x-executable"),
                    title: w.title || w.appid,
                    subtitle: entry?.name ?? w.appid,
                    hint: `workspace ${w.tags[0] ?? ""}`,
                    run: () => {
                        Visibility.closeAll();
                        Mango.dispatch(`focusid client,${w.id}`);
                    }
                };
            });
        } else if (mode === "windows") {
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
            xs = clipLines.map(line => {
                const text = line.slice(line.indexOf("\t") + 1);
                const run = () => copyClip(line);
                // cliphist lists an image as "[[ binary data 285 KiB png 1214x347 ]]".
                const img = text.match(/^\[\[ binary data (.+) (\w+) (\d+)x(\d+) \]\]$/);
                return img ? { clipImage: line, title: "Image", subtitle: `${img[3]} × ${img[4]} · ${img[2].toUpperCase()} · ${img[1]}`, run }
                    : { glyph: "󰅍", title: text.replace(/\s+/g, " ").slice(0, 200), run };
            });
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

    // The answer to a sum such as "45*1.13" or "2^10", or "" when q is not one.
    // Only digits, operators and brackets reach eval, and no "//" or "/*", which would start a comment.
    function calculate(q) {
        const sum = q.replace(/,/g, "");
        if (!/^[\d.\s()+*\/%^-]+$/.test(sum) || !/\d.*[+*\/%^-].*\d/.test(sum) || /\/\s*[\/*]/.test(sum))
            return "";
        try {
            // Leading zeros go, or 010 would be read as octal. 12 digits hide float noise (0.1 + 0.2).
            const n = eval(sum.replace(/(^|[^\d.])0+(?=\d)/g, "$1").replace(/\^/g, "**"));
            return Number.isFinite(n) ? String(Number(n.toPrecision(12))) : "";
        } catch (e) {
            return ""; // still being typed, or not a sum
        }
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
        if (b.combo)
            return b.combo;
        const mods = [[64, "SUPER"], [4, "CTRL"], [8, "ALT"], [1, "SHIFT"]].filter(([m]) => b.modmask & m).map(([, n]) => n);
        return [...mods, b.key].join(" + ");
    }
    function launch(e) {
        Visibility.closeAll();
        Settings.recentApps = [e.id, ...Settings.recentApps.filter(id => id !== e.id)].slice(0, 7);
        // DesktopEntry.execute() does not honour Terminal=true.
        if (e.runInTerminal)
            Quickshell.execDetached(["kitty", ...e.command]);
        else
            e.execute();
    }
    function copyText(s) {
        Visibility.closeAll();
        Quickshell.execDetached(["wl-copy", "--", s]);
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
            if (carousel.currentIndex >= 0 && carousel.currentIndex < walls.length)
                pickImage(walls[carousel.currentIndex]);
        } else if (list.currentIndex >= 0 && list.currentIndex < items.length) {
            items[list.currentIndex].run();
        }
    }
    // New results (typing, mode switch) select the first one. Deferred: the
    // views update their models after this, and a filtered view otherwise
    // keeps its selection on the last row.
    onItemsChanged: Qt.callLater(() => list.currentIndex = 0)
    onWallsChanged: Qt.callLater(() => carousel.currentIndex = 0)

    function reset() {
        search.text = "";
        list.currentIndex = 0;
        carousel.currentIndex = 0;
        confirmWipe = false;
        if (imageGrid)
            wallProc.running = true;
        else if (mode === "clipboard")
            clipProc.running = true;
        else if (mode === "keybinds")
            bindProc.running = true;
        else if (mode === "windows")
            {
            // mango streams its window list, so only the others need asking.
            if (Niri.active)
                Niri.refresh();
            else if (!Mango.active)
                Hyprland.refreshToplevels();
        }
        search.forceActiveFocus();
    }

    opacity: 1 - panelRect.hide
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
        // niri cannot list its binds, so read the titled ones from niri/conf: `Mod+Q hotkey-overlay-title="Close" {`.
        command: Mango.active ? ["grep", "-h", "-A1", "^#: ", `${root.home}/.config/mango/conf/binds.conf`] : Niri.active ? ["grep", "-rh", "hotkey-overlay-title", `${root.home}/.config/niri/conf`] : ["hyprctl", "binds", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (Mango.active) {
                    // Pairs of "#: description" and "bind=MODS,KEY,...".
                    const lines = text.split("\n");
                    root.binds = lines.map((l, i) => {
                        const m = l.startsWith("#: ") && (lines[i + 1] ?? "").match(/^bind\w*=([^,]+),([^,]+),/);
                        return m ? { description: l.slice(3), combo: (m[1] === "NONE" ? m[2] : `${m[1]}+${m[2]}`).replace(/\+/g, " + ") } : null;
                    }).filter(b => b);
                    return;
                }
                if (Niri.active) {
                    root.binds = text.split("\n").map(l => l.match(/^\s*(\S+).*hotkey-overlay-title="([^"]+)"/)).filter(m => m)
                        .map(m => ({ description: m[2], combo: m[1].replace(/^Mod/, "SUPER").replace(/\+/g, " + ") }));
                    return;
                }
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

    // Rises out of the bottom strip of the screen frame (search at the bottom, results above it)
    // and sinks back into it.
    ClippingRectangle {
        id: panelRect

        anchors.horizontalCenter: parent.horizontalCenter
        // 0 = risen, 1 = sunk into the bottom strip. Only this animates for the slide: `height` follows the
        // results (animated on its own), and y is derived from it, so the bottom edge and the search box never move.
        property real hide: root.open ? 0 : 1
        Behavior on hide {
            Anim {
                duration: Style.animDrawer
                easing.bezierCurve: Style.drawerSpring
            }
        }
        y: root.height - height + hide * (height + root.fillet)
        width: root.imageGrid ? 1100 : 640
        height: content.implicitHeight + Style.padding * 2
        color: Colors.alpha(Colors.surface, Style.panelAlpha) // same as the frame it rises from
        radius: Style.radius
        bottomLeftRadius: 0
        bottomRightRadius: 0
        Behavior on width { Anim {} }
        Behavior on height { Anim {} }

        ColumnLayout {
            id: content
            anchors.bottom: parent.bottom // glued to the bottom: the search box stays put while the panel height animates
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: Style.padding
            spacing: 16

            // ---------- wallpapers / avatar: carousel ----------
            ColumnLayout {
                Layout.fillWidth: true
                visible: root.imageGrid && carousel.count > 0
                spacing: 14

                ListView {
                    id: carousel
                    readonly property int big: 420
                    Layout.fillWidth: true
                    Layout.preferredHeight: Math.round(big * 0.6) + 16
                    orientation: ListView.Horizontal
                    spacing: 18
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    // Keep the selected wallpaper in the middle.
                    highlightRangeMode: ListView.StrictlyEnforceRange
                    preferredHighlightBegin: (width - big) / 2
                    preferredHighlightEnd: (width + big) / 2
                    highlightMoveDuration: Style.anim
                    model: ScriptModel {
                        values: root.imageGrid ? root.walls : []
                    }
                    delegate: Item {
                        id: wall
                        required property string modelData
                        required property int index
                        readonly property int distance: Math.abs(index - carousel.currentIndex)
                        readonly property bool selected: distance === 0
                        width: selected ? carousel.big : distance === 1 ? 210 : 150
                        height: carousel.height
                        Behavior on width { Anim {} }
                        Accessible.role: Accessible.ListItem
                        Accessible.name: modelData.slice(modelData.lastIndexOf("/") + 1)

                        ClippingRectangle {
                            anchors.centerIn: parent
                            width: parent.width
                            height: Math.round(parent.width * 0.6)
                            radius: wall.selected ? Style.radius : Style.radiusSmall
                            color: Colors.surfaceContainerHigh
                            opacity: wall.selected ? 1 : wall.distance === 1 ? 0.75 : 0.45
                            Behavior on opacity { Anim {} }
                            Image {
                                anchors.fill: parent
                                source: `file://${wall.modelData}`
                                sourceSize.width: 480
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                            }
                        }
                        Rectangle {
                            anchors.centerIn: parent
                            visible: wall.selected
                            width: parent.width + 8
                            height: Math.round(parent.width * 0.6) + 8
                            radius: Style.radius + 4
                            color: "transparent"
                            border.width: 3
                            border.color: Colors.primary
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            // First click selects, a click on the selected one applies it.
                            onClicked: wall.selected ? root.pickImage(wall.modelData) : carousel.currentIndex = wall.index
                        }
                    }
                }

                ColumnLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 2
                    StyledText {
                        Layout.alignment: Qt.AlignHCenter
                        readonly property string path: root.walls[carousel.currentIndex] ?? ""
                        text: path.slice(path.lastIndexOf("/") + 1)
                        textFormat: Text.PlainText
                    }
                    StyledText {
                        Layout.alignment: Qt.AlignHCenter
                        text: `${carousel.currentIndex + 1} of ${carousel.count}`
                        color: Colors.outline
                        font.pixelSize: Style.px(13)
                    }
                }

                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 10
                    IconButton {
                        icon: "󰅁"
                        label: "Previous"
                        enabled: carousel.currentIndex > 0
                        onClicked: carousel.decrementCurrentIndex()
                    }
                    Rectangle {
                        implicitHeight: 44
                        implicitWidth: applyLabel.implicitWidth + 40
                        radius: Style.radius
                        color: applyMouse.containsMouse ? Colors.textOnPrimaryContainer : Colors.primary
                        Behavior on color { CAnim {} }
                        Accessible.role: Accessible.Button
                        Accessible.name: applyLabel.text
                        StyledText {
                            id: applyLabel
                            anchors.centerIn: parent
                            text: root.mode === "avatar" ? "↵  Set picture" : "↵  Apply"
                            color: Colors.textOnPrimary
                            font.pixelSize: Style.px(14)
                        }
                        MouseArea {
                            id: applyMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.activate()
                        }
                    }
                    IconButton {
                        icon: "󰅂"
                        label: "Next"
                        enabled: carousel.currentIndex < carousel.count - 1
                        onClicked: carousel.incrementCurrentIndex()
                    }
                }
            }

            // ---------- windows, clipboard, emoji, keybinds: list ----------
            ListView {
                id: list
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(count, 8) * 65
                visible: !root.imageGrid && count > 0
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                highlightMoveDuration: Style.animFast
                // Not a ScriptModel: its row moves, when the recent apps load, leave a stale row drawn over the first one.
                model: root.items
                highlight: Rectangle {
                    radius: Style.radiusSmall
                    color: Colors.alpha(Colors.text, 0.12) // a light tint: stays visible on the translucent panel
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

                        Loader {
                            active: row.modelData.clipImage !== undefined
                            visible: active
                            sourceComponent: ClipThumb {
                                line: row.modelData.clipImage
                            }
                        }
                        Item {
                            visible: row.modelData.clipImage === undefined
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
                                font.pixelSize: Style.px(22)
                            }
                            Text {
                                anchors.centerIn: parent
                                visible: row.modelData.emoji !== undefined
                                text: row.modelData.emoji ?? ""
                                font.pixelSize: Style.px(28)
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
                                font.pixelSize: Style.px(14)
                                elide: Text.ElideRight
                                textFormat: Text.PlainText
                            }
                        }
                        StyledText {
                            visible: text !== ""
                            text: row.modelData.hint ?? ""
                            color: Colors.textVariant
                            font.pixelSize: Style.px(14)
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

            StyledText {
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 8
                Layout.bottomMargin: 8
                visible: root.imageGrid ? carousel.count === 0 : list.count === 0
                text: root.imageGrid && root.wallFiles.length === 0 ? (root.mode === "avatar" ? "No images in ~/Pictures" : "No images in ~/Pictures/Wallpapers")
                    : root.mode === "clipboard" && root.clipLines.length === 0 ? "Clipboard history is empty"
                    : "No results"
                color: Colors.textVariant
            }

            // ---------- search ----------
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 58
                radius: Style.radius
                color: Colors.alpha(Colors.surfaceContainer, Style.cardAlpha)

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 20
                    anchors.rightMargin: 10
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
                        font.family: Style.fontText
                        font.pixelSize: Style.px(18)
                        clip: true
                        Accessible.role: Accessible.EditableText
                        Accessible.name: root.current.hint

                        Keys.onPressed: e => {
                            switch (e.key) {
                            case Qt.Key_Escape:
                                Visibility.closeAll();
                                break;
                            case Qt.Key_Return:
                            case Qt.Key_Enter:
                                root.activate();
                                break;
                            case Qt.Key_Down:
                                if (!root.imageGrid)
                                    list.incrementCurrentIndex();
                                break;
                            case Qt.Key_Up:
                                if (!root.imageGrid)
                                    list.decrementCurrentIndex();
                                break;
                            case Qt.Key_Left:
                            case Qt.Key_Right:
                                // Left/Right move the text cursor in the list modes.
                                if (root.imageGrid)
                                    e.key === Qt.Key_Left ? carousel.decrementCurrentIndex() : carousel.incrementCurrentIndex();
                                else
                                    return;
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
                            font.pixelSize: Style.px(18)
                        }
                    }

                    // Clear clipboard history: second click within 3 s confirms.
                    Rectangle {
                        visible: root.mode === "clipboard" && root.clipLines.length > 0
                        implicitHeight: 40
                        implicitWidth: wipeLabel.implicitWidth + 28
                        radius: height / 2
                        color: root.confirmWipe ? Colors.error : wipeMouse.containsMouse ? Colors.surfaceContainerHigh : "transparent"
                        Behavior on color { CAnim {} }
                        Accessible.role: Accessible.Button
                        Accessible.name: "Clear clipboard history"
                        StyledText {
                            id: wipeLabel
                            anchors.centerIn: parent
                            text: root.confirmWipe ? "Click again to clear" : "Clear history"
                            font.pixelSize: Style.px(13)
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
            }
        }
    }

    // Fills the gap under the panel while the spring overshoots.
    Rectangle {
        x: panelRect.x
        y: Math.floor(panelRect.y + panelRect.height)
        width: panelRect.width
        height: Math.max(0, root.height - y)
        color: panelRect.color
    }

    // Concave fillets where the panel meets the bottom strip; the overshoot does not lift them off it.
    InvertedCorner {
        size: root.fillet
        x: panelRect.x - root.fillet
        y: Math.max(panelRect.y + panelRect.height, root.height) - root.fillet
        rotation: 180
    }
    InvertedCorner {
        size: root.fillet
        x: panelRect.x + panelRect.width
        y: Math.max(panelRect.y + panelRect.height, root.height) - root.fillet
        rotation: 270
    }
}
