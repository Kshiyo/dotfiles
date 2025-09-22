import QtQuick
import QtQuick.Window
import Quickshell
import "./modules"


ShellRoot {
    id: root


    // Top bar
        Loader {
            active: true
            sourceComponent: Bar {}
            
        }
}    