import QtQuick
import QtQuick.Layouts
import qs.components

// Opened from the island: profile, clock and the media player, side by side.
DropPanel {
    RowLayout {
        spacing: 12
        ProfileCard { Layout.fillHeight: true }
        ClockCard { Layout.fillHeight: true }
        MediaCard {
            Layout.fillHeight: true
            Layout.preferredWidth: 360
        }
    }
}
