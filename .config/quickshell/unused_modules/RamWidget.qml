import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import "."

Rectangle {
    id: systemInfoWidgets
    color: "transparent"
    width: systemInfoRow.implicitWidth + 10
    height: systemInfoRow.implicitHeight + 4
    
    RowLayout {
        id: systemInfoRow
        anchors.centerIn: parent
        spacing: 10
        
        // Memory Widget
        RowLayout {
            id: memoryWidget
            spacing: 5
            Layout.alignment: Qt.AlignVCenter

            Text {
                id: memoryIcon
                text: "\uf4bc"  
                color: "white"
                font.pixelSize: 13
                font.family: "JetBrainsMono"
                Layout.alignment: Qt.AlignVCenter
                renderType: Text.NativeRendering
                x: Math.round(x)
                y: Math.round(y)
            }

            Text {
                id: memoryText
                text: ""
                color: "white"
                font.pixelSize: 13
                font.family: "JetBrainsMono"
                Layout.alignment: Qt.AlignVCenter
                renderType: Text.NativeRendering
                x: Math.round(x)
                y: Math.round(y)
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                
                
                onClicked: btop.running = true
                
                Process {
                    id: btop
                    command: ["kitty", "btop"]
                    running: false
                }
            }
        }
        
        // CPU Usage Widget
        Text {
            id: cpuUsageText
            text: ""
            color: "white"
            font.pixelSize: 13
            font.family: "JetBrainsMono"
            Layout.alignment: Qt.AlignVCenter
            
            renderType: Text.NativeRendering
            x: Math.round(x)
            y: Math.round(y)
            
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                
             
                onClicked: cpuBtop.running = true
                
                Process {
                    id: cpuBtop
                    command: ["kitty", "btop"]
                    running: false
                }
            }
        }
    }
    
    // Memory monitoring 
    Process {
        id: memoryInfo
        command: ["bash", "-c", `
            # Get memory info in GB (matches waybar format)
            free -m | awk 'NR==2{printf "%.1f", $3/1024}'
        `]
        running: true
        
        stdout: StdioCollector {
            onStreamFinished: {
                let output = this.text.trim();
                if (output !== "") {
                    let memUsage = parseFloat(output);
                    if (!isNaN(memUsage)) {
                        memoryText.text = memUsage.toFixed(1) + "G";  // Matches waybar format
                    } else {
                        memoryText.text = "N/A";
                    }
                } else {
                    memoryText.text = "N/A";
                }
            }
        }
        
        onExited: {
            if (exitCode !== 0) {
                memoryText.text = "Error";
            }
        }
    }
    
    // CPU usage monitoring
    Process {
        id: cpuInfo
        command: ["bash", "-c", `
            # Get CPU usage percentage
            top -bn1 | grep "Cpu(s)" | sed "s/.*, *\\([0-9.]*\\)%* id.*/\\1/" | awk '{print 100 - $1}'
        `]
        running: true
        
        stdout: StdioCollector {
            onStreamFinished: {
                let output = this.text.trim();
                if (output !== "") {
                    let cpuUsage = parseFloat(output);
                    if (!isNaN(cpuUsage)) {
                        cpuUsageText.text = Math.round(cpuUsage) + "%";
                        
                        // Color coding based on CPU usage
                        if (cpuUsage >= 80) {
                            cpuUsageText.color = "#ff6b6b";  // Red for high usage
                        } else if (cpuUsage >= 60) {
                            cpuUsageText.color = "#ffa500";  // Orange for medium usage
                        } else {
                            cpuUsageText.color = "white";    // Normal color
                        }
                    } else {
                        cpuUsageText.text = "N/A";
                        cpuUsageText.color = "white";
                    }
                } else {
                    cpuUsageText.text = "N/A";
                    cpuUsageText.color = "white";
                }
            }
        }
        
        onExited: {
            if (exitCode !== 0) {
                cpuUsageText.text = "Error";
                cpuUsageText.color = "#ff6b6b";
            }
        }
    }
    
    
    Timer {
        interval: 10000 
        running: true
        repeat: true
        onTriggered: memoryInfo.running = true
    }
    
    Timer {
        interval: 2000  
        running: true
        repeat: true
        onTriggered: cpuInfo.running = true
    }
}
