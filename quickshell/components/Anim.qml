import QtQuick
import qs.services

NumberAnimation {
    duration: Style.anim
    easing.type: Easing.BezierSpline
    easing.bezierCurve: Style.standard // emphasized decelerate front-loads the motion and reads as a jump
}
