import qs.modules.common
import qs.modules.common.widgets
import QtQuick

MouseArea {
    anchors.fill: parent
    acceptedButtons: Qt.NoButton // Only for hover
    hoverEnabled: true
    cursorShape: parent.hoveredLink !== "" ? Qt.PointingHandCursor : Qt.ArrowCursor
}
