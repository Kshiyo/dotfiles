import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import "."

    Rectangle {
        id: powerButton
        color: "transparent"
        width: activeWindow.implicitWidth 
        height: activeWindow.implicitHeight 
        radius: 30
    

        Text {
            id:activeWindow
            text: ""
            font.pixelSize: activeWindow.text === "󰄛" ? 20 : 12
            color: Colors.accent
            font.family: "JetBrainsMono"  
            anchors.centerIn: parent
            opacity: 1.0

            // sharper text
            renderType: Text.NativeRendering
            x: Math.round(x)
            y: Math.round(y)

        }

        Process {
            id: windowInfo
            command: ["bash", "-c", "hyprctl activewindow -j | jq -r 'if .initialTitle == null or .initialTitle == \"\" then \"󰄛\" else .initialTitle end'"]
            running: true

            stdout: StdioCollector {
                onStreamFinished: {
                    let output = this.text.trim();
                    if (output !== "") {
                        if (output.length > 14) {
                            activeWindow.text = output.substring(0, 14) + "...";
                        } else {
                           activeWindow.text = output;
                        }
                    } else {
                        activeWindow.text = ""
                    }
                }
            }
        }
      
        Timer {
            interval: 300 
            running: true
            repeat: true
            onTriggered: windowInfo.running = true
        }

        MouseArea {
                id: powerMouseArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor

                onClicked: rofi.running = true
                
                Process {
                    id: rofi
                    command: ["rofi", "-show", "drun", "-show-icons"]
                    running: false
                }
        }


}