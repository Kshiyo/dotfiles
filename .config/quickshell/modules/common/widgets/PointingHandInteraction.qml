import qs.modules.common
import qs.modules.common.widgets
import QtQuick

MouseArea {
    anchors.fill: parent
    onPressed: (mouse) => mouse.accepted = false
    cursorShape: Qt.PointingHandCursor 
}