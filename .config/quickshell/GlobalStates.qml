import qs.modules.common
import qs
import QtQuick
import Quickshell
import Quickshell.Io
pragma Singleton
pragma ComponentBehavior: Bound

Singleton {
    id: root
    property bool sidebarRightOpen: false
    property bool playerWidgetOpen: false
    property bool weatherWidgetOpen: false
}