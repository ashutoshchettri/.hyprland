pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Night light: runs hyprsunset at `temperature` while on. A temperature
// change restarts it shortly after the slider settles.
Singleton {
    id: root

    property bool on: Settings.nightLight
    property int temperature: Settings.nightTemp // K; lower is warmer
    onOnChanged: Settings.nightLight = on
    readonly property int minTemp: 2500
    readonly property int maxTemp: 6000

    function setFraction(f) {
        temperature = Math.round(maxTemp - f * (maxTemp - minTemp));
    }

    onTemperatureChanged: {
        Settings.nightTemp = temperature;
        if (on)
            restart.restart();
    }

    Process {
        id: sunset
        command: ["hyprsunset", "-t", String(root.temperature)]
        running: root.on
    }
    Timer {
        id: restart
        interval: 300
        onTriggered: {
            sunset.running = false;
            sunset.running = Qt.binding(() => root.on);
        }
    }
}
