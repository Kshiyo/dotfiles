import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import "."

Rectangle {
    id: cpuTempWidget
    color: "transparent"
    

    width: systemInfoVisible ? 
           (systemInfoWidgets.implicitWidth + tempText.implicitWidth + 20) : 
           (tempText.implicitWidth + 10)
    
    height: tempText.implicitHeight + 4
    
 
    property bool systemInfoVisible: false
    
  
    Behavior on width {
        NumberAnimation { 
            duration: 500
            easing.type: Easing.InOutQuad 
        }
    }
    
    // CPU Temperature
    Text {
        id: tempText
        text: ""
        color: "white"
        font.pixelSize: 13
        font.family: "JetBrainsMono"
        anchors {
            right: parent.right
            verticalCenter: parent.verticalCenter
            rightMargin: 5
        }
        opacity: 1
        
        renderType: Text.NativeRendering
        x: Math.round(x)
        y: Math.round(y)
        
        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            
            onClicked: (mouse) => {
                if (mouse.button === Qt.LeftButton) {
                    systemMonitor.running = true
                } else if (mouse.button === Qt.RightButton) {
                    cpuTempWidget.systemInfoVisible = !cpuTempWidget.systemInfoVisible
                    console.log("System info widgets toggled:", cpuTempWidget.systemInfoVisible)
                }
            }
            
            Process {
                id: systemMonitor
                command: ["gnome-system-monitor", "resources"]
                running: false
            }
        }
    }
    
    // System info widgets (RAM + CPU) that slide in from LEFT
    Loader {
        id: systemInfoWidgets
        anchors {
            right: tempText.left 
            verticalCenter: parent.verticalCenter
            rightMargin: 10
        }
        source: "RamWidget.qml"
        
      
        visible: cpuTempWidget.systemInfoVisible
        
        // Slide animation from LEFT (starts off-screen to the left)
        transform: Translate {
            x: visible ? 0 : -systemInfoWidgets.width
            
            Behavior on x {
                NumberAnimation { 
                    duration: 600  
                    easing.type: Easing.InOutQuad 
                }
            }
        }
        
    
        opacity: visible ? 1.0 : 0.0
        Behavior on opacity {
            NumberAnimation { 
                duration: 600
                easing.type: Easing.InOutQuad 
            }
        }
    }

    Text {
        
    }
    
    // CPU temperature monitoring
    Process {
        id: tempInfo
        command: ["bash", "-c", `
        if [ -f /sys/class/thermal/thermal_zone1/temp ]; then
            TEMP=$(cat /sys/class/thermal/thermal_zone1/temp)
            echo $((TEMP / 1000))
        else
            echo "N/A"
        fi
        `]
        running: true
        
        stdout: StdioCollector {
            onStreamFinished: {
                let output = this.text.trim();
                if (output !== "" && output !== "N/A") {
                    let temp = parseInt(output);
                    if (!isNaN(temp)) {

                        // Color coding based on temperature
                        if (temp >= 80) {
                            tempText.color = "#ff6b6b"; 
                        } else if (temp >= 70) {
                            tempText.color = "#ffa500";  
                        } else {
                            tempText.color = "white";    
                        }
                        tempText.text = "" + temp + "°C";
        
                    } else {
                        tempText.text = "N/A";
                        tempText.color = "white";
                    }
                } else {
                    tempText.text = "N/A";
                    tempText.color = "white";
                }
            }
        }
        
        onExited: {
            if (exitCode !== 0) {
                tempText.text = "Error";
                tempText.color = "#ff6b6b";
            }
        }
    }
    
    
    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: tempInfo.running = true
    }
}
