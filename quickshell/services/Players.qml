pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Singleton {
    readonly property list<MprisPlayer> all: Mpris.players.values
    readonly property MprisPlayer active: all.find(p => p.isPlaying) ?? all[0] ?? null
}
