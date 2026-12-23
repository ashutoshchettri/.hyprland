import QtQuick

// Icon badge: a long pill, like the bar's icon buttons. Never a circle or a polygon.
Rectangle {
    implicitWidth: Math.round(implicitHeight * 1.3)
    implicitHeight: 40
    radius: height / 2
}
