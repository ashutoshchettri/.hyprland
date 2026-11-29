import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets
import qs.services
import qs.components

// Workspace overview: one tile per workspace, windows at their real
// position (scaled) with a snapshot preview, app icon as fallback.
// Click a window to focus it, an empty spot to switch workspace.
DropPanel {
    id: root

    readonly property int tileW: 300
    readonly property int tileH: Math.round(tileW * 9 / 16)
    readonly property int count: Math.max(5, ...Hyprland.workspaces.values.filter(w => w.id > 0).map(w => w.id))
    readonly property int activeId: Hyprland.focusedMonitor?.activeWorkspace?.id ?? 1

    function goTo(id) {
        Visibility.closeAll();
        Hyprland.dispatch(`hl.dsp.focus({ workspace = ${id} })`);
    }

    origin: Item.Center
    onOpenChanged: if (open)
        Hyprland.refreshToplevels()

    StyledText {
        Layout.leftMargin: 6
        text: "Workspaces"
        font.pixelSize: 18
        font.weight: Font.Bold
    }

    GridLayout {
        columns: Math.min(root.count, 5)
        rowSpacing: 12
        columnSpacing: 12

        Repeater {
            model: root.count
            delegate: Rectangle {
                id: tile
                required property int index
                readonly property int wsId: index + 1
                readonly property HyprlandWorkspace ws: Hyprland.workspaces.values.find(w => w.id === wsId) ?? null
                readonly property var mon: ws?.monitor ?? Hyprland.focusedMonitor
                readonly property var windows: Hyprland.toplevels.values.filter(t => t.workspace?.id === wsId)

                implicitWidth: root.tileW
                implicitHeight: root.tileH
                radius: Style.radiusSmall
                color: Colors.alpha(Colors.surfaceContainer, 0.8)
                border.width: wsId === root.activeId ? 2 : 1
                border.color: wsId === root.activeId ? Colors.primary : tileMouse.containsMouse ? Colors.outline : Colors.surfaceContainerHighest
                Accessible.role: Accessible.Button
                Accessible.name: `Workspace ${wsId}, ${windows.length} windows`

                MouseArea {
                    id: tileMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.goTo(tile.wsId)
                }

                // Windows, scaled from monitor coordinates into the tile.
                Repeater {
                    model: tile.windows
                    delegate: ClippingRectangle {
                        id: win
                        required property var modelData
                        readonly property var ipc: modelData.lastIpcObject ?? {}
                        readonly property real sx: root.tileW / Math.max(1, tile.mon?.width ?? 1920)
                        readonly property real sy: root.tileH / Math.max(1, tile.mon?.height ?? 1080)
                        readonly property string cls: ipc.class ?? modelData.wayland?.appId ?? ""

                        x: ((ipc.at?.[0] ?? 0) - (tile.mon?.x ?? 0)) * sx
                        y: ((ipc.at?.[1] ?? 0) - (tile.mon?.y ?? 0)) * sy
                        width: Math.max(16, (ipc.size?.[0] ?? 0) * sx)
                        height: Math.max(16, (ipc.size?.[1] ?? 0) * sy)
                        radius: 6
                        color: Colors.surfaceContainerHigh
                        border.width: 1
                        border.color: winMouse.containsMouse ? Colors.primary : Colors.alpha(Colors.outline, 0.4)

                        ScreencopyView {
                            id: shot
                            anchors.fill: parent
                            captureSource: win.modelData.wayland ?? null
                            live: false
                            constraintSize: Qt.size(win.width * 2, win.height * 2)
                            Connections {
                                target: root
                                function onOpenChanged() {
                                    if (root.open)
                                        shot.captureFrame();
                                }
                            }
                        }
                        // App icon when there is no preview (e.g. hidden workspace).
                        IconImage {
                            anchors.centerIn: parent
                            visible: !shot.hasContent
                            implicitSize: Math.min(32, parent.height - 6)
                            source: Quickshell.iconPath(DesktopEntries.heuristicLookup(win.cls)?.icon ?? win.cls, "application-x-executable")
                        }
                        MouseArea {
                            id: winMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                Visibility.closeAll();
                                win.modelData.wayland?.activate();
                            }
                        }
                    }
                }

                // Workspace number badge
                Rectangle {
                    x: 6
                    y: 6
                    implicitWidth: 26
                    implicitHeight: 22
                    radius: 11
                    color: tile.wsId === root.activeId ? Colors.primary : Colors.alpha(Colors.surface, 0.85)
                    StyledText {
                        anchors.centerIn: parent
                        text: tile.wsId
                        font.pixelSize: 13
                        font.weight: Font.Bold
                        color: tile.wsId === root.activeId ? Colors.textOnPrimary : Colors.text
                    }
                }
            }
        }
    }
}
