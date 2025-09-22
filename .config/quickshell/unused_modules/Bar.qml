import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import "."


PanelWindow{
    id: panel 
    screen: Quickshell.screens.find(screen => screen.name === "DP-1")

    // layer name 
    WlrLayershell.namespace: "quickshell"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    anchors {
        top: true
        right: true
        left: true 
    }
    implicitHeight: 25

    color: "transparent"
    
    margins {
        top: 0
        left: 0
        right: 0
    }
    
    Rectangle {
        anchors.fill: parent
        color: "#80000000"
        radius: 000

        Loader {
        id: workspacesWidget
        anchors {
            left: parent.left
            verticalCenter: parent.verticalCenter
            leftMargin: 10
        }
        source: "WorkspacesWidget.qml"
       }

        Loader {
        id: mediaWidget
        anchors {
            left: workspacesWidget.right
            verticalCenter: parent.verticalCenter
            leftMargin: 10 
        }
        source: "MediaWidget.qml"
       }

       Loader {
        id: cpuTempWidget
        anchors {
            left: mediaWidget.right
            verticalCenter: parent.verticalCenter
            leftMargin: 10 
        }
        source: "CpuTemp.qml"
       }

        Loader {
            id:clockWidget
            anchors {
                centerIn: parent
            }
            source: "ClockWidget.qml"
        }

        Loader {
        id: activeWindowWidget
        anchors {
            right: weatherWidget.left
            verticalCenter: parent.verticalCenter
            rightMargin: 10 
        }
        source: "ActiveWindow.qml"
       } 

           

        Loader {
        id: weatherWidget
        anchors {
            right: powerButton.left
            verticalCenter: parent.verticalCenter
            rightMargin: 10 
        }
        source: "WeatherWidget.qml"
       }             


       Loader {
        id: powerButton
        anchors {
            right: parent.right
            verticalCenter: parent.verticalCenter
           rightMargin: 12
        }
        source: "PowerButton.qml"
       }

        
    }

}