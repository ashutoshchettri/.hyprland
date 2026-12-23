pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Singleton {
    // The phone's media (relayd's player) lives in the Relay panel, not with the laptop's players.
    readonly property string phoneBus: "org.mpris.MediaPlayer2.relay"
    readonly property list<MprisPlayer> all: Mpris.players.values.filter(p => p.dbusName !== phoneBus)
    property MprisPlayer picked: null // chosen on the Media tab
    readonly property MprisPlayer active: all.includes(picked) ? picked : all.find(p => p.isPlaying) ?? all[0] ?? null
    readonly property MprisPlayer phone: Mpris.players.values.find(p => p.dbusName === phoneBus) ?? null
}
