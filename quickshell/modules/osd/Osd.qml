import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components

// Volume / brightness indicator that slides out of the right edge.
Item {
    id: root

    property bool active: true
    property bool shown: false
    readonly property Item panel: panelRect
    property bool armed: false
    property string kind: "volume"
    readonly property real value: kind === "volume" ? Audio.volume : Brightness.value

    function show(k) {
        if (!armed || !active)
            return;
        kind = k;
        shown = true;
        hideTimer.restart();
    }

    implicitWidth: panelRect.width
    implicitHeight: panelRect.height + Style.radius * 2

    // Ignore the volume "change" from the sink binding at startup.
    Timer {
        running: true
        interval: 1500
        onTriggered: root.armed = true
    }
    Timer {
        id: hideTimer
        interval: 1600
        onTriggered: root.shown = false
    }
    Connections {
        target: Audio
        function onVolumeChanged() {
            root.show("volume");
        }
        function onMutedChanged() {
            root.show("volume");
        }
    }
    Connections {
        target: Brightness
        function onAdjusted() {
            root.show("brightness");
        }
    }

    InvertedCorner {
        anchors.bottom: panelRect.top
        anchors.right: parent.right
        rotation: 180
        size: Math.min(Style.radius, panelRect.width)
        color: panelRect.color
    }
    InvertedCorner {
        anchors.top: panelRect.bottom
        anchors.right: parent.right
        rotation: 90
        size: Math.min(Style.radius, panelRect.width)
        color: panelRect.color
    }

    Rectangle {
        id: panelRect
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: root.shown ? 56 : 0
        height: 220
        visible: width > 0
        clip: true
        color: Colors.alpha(Colors.surface, Style.panelAlpha)
        topLeftRadius: Style.radius
        bottomLeftRadius: Style.radius
        Behavior on width { Anim {} }

        ColumnLayout {
            anchors.left: parent.left
            width: 56
            height: parent.height
            spacing: 10

            StyledText {
                Layout.topMargin: 14
                Layout.alignment: Qt.AlignHCenter
                text: Math.round(root.value * 100)
                font.pixelSize: 12
                font.weight: Font.DemiBold
            }
            Rectangle {
                Layout.fillHeight: true
                Layout.alignment: Qt.AlignHCenter
                implicitWidth: 28
                radius: 14
                color: Colors.surfaceContainerHighest
                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: Math.max(width, parent.height * Math.min(1, root.value))
                    radius: 14
                    color: root.kind === "volume" && Audio.muted ? Colors.outline : Colors.primary
                    Behavior on height { Anim { duration: Style.animFast } }
                }
            }
            Icon {
                Layout.bottomMargin: 14
                Layout.alignment: Qt.AlignHCenter
                text: root.kind === "volume" ? Audio.icon : "󰃠"
                color: Colors.primary
            }
        }
    }
}
