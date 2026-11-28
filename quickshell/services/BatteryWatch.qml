pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.UPower

// Low-battery notifications while unplugged: one at 15%, an urgent one at 5%.
// Each fires once per discharge and re-arms when charging starts.
Singleton {
    id: root

    readonly property var bat: UPower.displayDevice
    readonly property bool discharging: bat?.state === UPowerDeviceState.Discharging
    readonly property int level: Math.round((bat?.percentage ?? 1) * 100)
    property bool warnedLow: false
    property bool warnedCritical: false

    function check() {
        if (!(bat?.isLaptopBattery ?? false))
            return;
        if (!discharging) {
            warnedLow = false;
            warnedCritical = false;
            return;
        }
        if (level <= 5 && !warnedCritical) {
            warnedCritical = true;
            warnedLow = true;
            Quickshell.execDetached(["notify-send", "-a", "Battery", "-u", "critical", "-i", "battery-caution", "Battery critically low", `${level}% left: plug in now`]);
        } else if (level <= 15 && !warnedLow) {
            warnedLow = true;
            Quickshell.execDetached(["notify-send", "-a", "Battery", "-i", "battery-low", "Battery low", `${level}% left`]);
        }
    }

    onLevelChanged: check()
    onDischargingChanged: check()
}
