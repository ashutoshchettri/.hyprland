import QtQuick
import qs.services

NumberAnimation {
    duration: Style.anim
    easing.type: Easing.BezierSpline
    easing.bezierCurve: Style.emphasized
}
