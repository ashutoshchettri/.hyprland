import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.services
import qs.components

// Centered popup. Tab switches between apps and wallpapers.
Item {
    id: root

    property bool open: false
    readonly property Item panel: panelRect
    readonly property bool wallpapers: Visibility.launcherMode === "wallpapers"
    readonly property string home: Quickshell.env("HOME")
    readonly property string query: search.text.trim().toLowerCase()
    property list<string> wallFiles: []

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
    function launch(e) {
        Visibility.closeAll();
        // DesktopEntry.execute() does not honour Terminal=true.
        if (e.runInTerminal)
            Quickshell.execDetached(["footclient", ...e.command]);
        else
            e.execute();
    }
    function setWallpaper(path) {
        Visibility.closeAll();
        Quickshell.execDetached([`${home}/.config/hypr/scripts/wallpaper.sh`, "set", path]);
    }
    function activate() {
        if (wallpapers) {
            if (grid.currentIndex >= 0 && grid.currentIndex < walls.length)
                setWallpaper(walls[grid.currentIndex]);
        } else if (list.currentIndex >= 0 && list.currentIndex < apps.length) {
            launch(apps[list.currentIndex]);
        }
    }
    function reset() {
        search.text = "";
        list.currentIndex = 0;
        grid.currentIndex = 0;
        if (wallpapers)
            wallProc.running = true;
        search.forceActiveFocus();
    }

    implicitWidth: panelRect.width
    implicitHeight: panelRect.height

    onOpenChanged: if (open)
        reset()
    onWallpapersChanged: if (open)
        reset()

    Process {
        id: wallProc
        command: ["find", `${root.home}/Pictures/Wallpapers`, "-maxdepth", "1", "-type", "f",
            "(", "-iname", "*.jpg", "-o", "-iname", "*.jpeg", "-o", "-iname", "*.png", "-o", "-iname", "*.webp", "-o", "-iname", "*.gif", ")"]
        stdout: StdioCollector {
            onStreamFinished: root.wallFiles = text.split("\n").filter(s => s).sort()
        }
    }

    Rectangle {
        id: panelRect

        anchors.centerIn: parent
        width: 660
        height: content.implicitHeight + Style.padding * 2
        visible: opacity > 0
        opacity: root.open ? Style.panelOpacity : 0
        scale: root.open ? 1 : 0.92
        layer.enabled: true
        layer.smooth: true
        clip: true
        color: Colors.surface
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
                Layout.preferredHeight: Math.min(count, 8) * 52
                visible: !root.wallpapers && count > 0
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                highlightMoveDuration: Style.animFast
                model: ScriptModel {
                    values: root.apps
                }
                highlight: Rectangle {
                    radius: Style.radiusSmall
                    color: Colors.surfaceContainerHigh
                }
                delegate: Item {
                    id: app
                    required property DesktopEntry modelData
                    required property int index
                    width: list.width
                    height: 52
                    Accessible.role: Accessible.ListItem
                    Accessible.name: modelData.name

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 12
                        IconImage {
                            implicitSize: 32
                            source: Quickshell.iconPath(app.modelData.icon, "application-x-executable")
                            asynchronous: true
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0
                            StyledText {
                                Layout.fillWidth: true
                                text: app.modelData.name
                                elide: Text.ElideRight
                            }
                            StyledText {
                                Layout.fillWidth: true
                                visible: text !== ""
                                text: app.modelData.comment || app.modelData.genericName
                                color: Colors.textVariant
                                font.pixelSize: 11
                                elide: Text.ElideRight
                            }
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: list.currentIndex = app.index
                        onClicked: root.launch(app.modelData)
                    }
                }
            }

            GridView {
                id: grid
                readonly property int columns: 4
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(3, Math.ceil(count / columns)) * cellHeight
                visible: root.wallpapers && count > 0
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                cellWidth: width / columns
                cellHeight: Math.round(cellWidth * 0.66)
                model: ScriptModel {
                    values: root.walls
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
                            sourceSize.width: 320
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
                        onClicked: root.setWallpaper(wall.modelData)
                    }
                }
            }

            StyledText {
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 8
                visible: root.wallpapers ? grid.count === 0 : list.count === 0
                text: root.wallpapers && root.wallFiles.length === 0 ? "No images in ~/Pictures/Wallpapers" : "No results"
                color: Colors.textVariant
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 46
                radius: height / 2
                color: Colors.surfaceContainer

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 8
                    spacing: 12

                    Icon {
                        text: root.wallpapers ? "󰸉" : ""
                        color: Colors.primary
                    }
                    TextInput {
                        id: search
                        Layout.fillWidth: true
                        color: Colors.text
                        selectionColor: Colors.primary
                        selectedTextColor: Colors.textOnPrimary
                        font.family: Style.font
                        font.pixelSize: 14
                        clip: true
                        Accessible.role: Accessible.EditableText
                        Accessible.name: root.wallpapers ? "Search wallpapers" : "Search apps"

                        onTextChanged: {
                            list.currentIndex = 0;
                            grid.currentIndex = 0;
                        }
                        Keys.onPressed: e => {
                            switch (e.key) {
                            case Qt.Key_Escape:
                                Visibility.closeAll();
                                break;
                            case Qt.Key_Tab:
                            case Qt.Key_Backtab:
                                Visibility.launcherMode = root.wallpapers ? "apps" : "wallpapers";
                                break;
                            case Qt.Key_Return:
                            case Qt.Key_Enter:
                                root.activate();
                                break;
                            case Qt.Key_Down:
                                root.wallpapers ? grid.moveCurrentIndexDown() : list.incrementCurrentIndex();
                                break;
                            case Qt.Key_Up:
                                root.wallpapers ? grid.moveCurrentIndexUp() : list.decrementCurrentIndex();
                                break;
                            case Qt.Key_Left:
                            case Qt.Key_Right:
                                if (!root.wallpapers)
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
                            text: root.wallpapers ? "Search wallpapers" : "Search apps"
                            color: Colors.outline
                            font.pixelSize: 14
                        }
                    }
                    Rectangle {
                        implicitHeight: 30
                        implicitWidth: modeLabel.implicitWidth + 20
                        radius: 15
                        color: Colors.secondaryContainer
                        StyledText {
                            id: modeLabel
                            anchors.centerIn: parent
                            text: root.wallpapers ? "Tab · Apps" : "Tab · Wallpapers"
                            font.pixelSize: 11
                            color: Colors.textOnSecondaryContainer
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Visibility.launcherMode = root.wallpapers ? "apps" : "wallpapers"
                        }
                    }
                }
            }
        }
    }
}
