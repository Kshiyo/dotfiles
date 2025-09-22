import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import "."

    Rectangle {
        id: powerButton
        color: Colors.accent
        width: powerIcon.implicitWidth + 50  
        height: powerIcon.implicitHeight - 5
        radius: 30
        

        Text {
            id:powerIcon
            text: "󰐥"
            color: Colors.text
            font.pixelSize: 17
            font.family: "JetBrainsMono"
            anchors.centerIn: parent
            opacity: 1.0


        }

        MouseArea {
                id: powerMouseArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                
                onClicked: wlogout.running = true
                
                Process {
                    id: wlogout
                    command: ["wlogout", "-l", "/home/kshiyo/.config/wlogout/layout_1", "-C", "/home/kshiyo/.config/wlogout/style_1.css", "-b", "6", "-T", "400", "-B", "400", "-L", "400", "-R", "400",]
                    running: false
                }
        }


}