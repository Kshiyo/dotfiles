import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import "."

Rectangle {
    id: systemWidgets
    color: "transparent"
    width: systemRow.implicitWidth + 10
    height: systemRow.implicitHeight + 4
    
    Component.onCompleted: {
        console.log("SystemWidget loaded successfully")
    }
    
    RowLayout {
        id: systemRow
        anchors.centerIn: parent
        spacing: 10
        
        // Volume Widget
        RowLayout {
            id: volumeWidget
            spacing: 5
            Layout.alignment: Qt.AlignVCenter

            Text {
                id: volumeIcon
                text: ""
                color: "white"
                font.pixelSize: 20
                font.family: "JetBrainsMono"
                Layout.alignment: Qt.AlignVCenter
                renderType: Text.NativeRendering
                x: Math.round(x)
                y: Math.round(y)
            }

            Text {
                id: volumeText
                text: ""
                color: "white"
                font.pixelSize: 12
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
                
                onClicked: pavucontrol.running = true
                
                onWheel: (wheel) => {
                    if (wheel.angleDelta.y > 0) {
                        volumeUpProcess.running = true
                    } else if (wheel.angleDelta.y < 0) {
                        volumeDownProcess.running = true
                    }
                    wheel.accepted = true
                }
                
                Process {
                    id: pavucontrol
                    command: ["pavucontrol"]
                    running: false
                }
                
                Process {
                    id: volumeUpProcess
                    command: ["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", "5%+", "-l", "1.0"]
                    running: false
                }
                
                Process {
                    id: volumeDownProcess
                    command: ["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", "5%-"]
                    running: false
                }
            }
        }
        
        // Network Widget
        Text {
            id: networkDisplay
            text: ""
            color: "white"
            font.pixelSize: 20
            font.family: "JetBrainsMono"
            Layout.alignment: Qt.AlignVCenter
            
            renderType: Text.NativeRendering
            x: Math.round(x)
            y: Math.round(y)
            
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                
                onClicked: networkManager.running = true
                
                Process {
                    id: networkManager
                    command: ["kitty", "nmtui"]
                    running: false
                }
            }
        }
        
        // System Tray with TrayMenu integration
        Loader {
            id: systemTrayLoader
            Layout.alignment: Qt.AlignVCenter
            active: false
            
            
            onLoaded: {
                if (item) {
                    item.trayMenu = trayMenu
                    console.log("SystemTray loaded with TrayMenu integration")
                }
            }
            
            Component.onCompleted: {
                delayTimer.start()
            }
            
            Timer {
                id: delayTimer
                interval: 1000
                repeat: false
                onTriggered: {
                    try {
                        console.log("Loading SystemTray with TrayMenu...")
                        systemTrayLoader.source = "SystemTrayComponent.qml"
                        systemTrayLoader.active = true
                    } catch (error) {
                        console.log("SystemTray loading failed:", error)
                    }
                }
            }
            
            onStatusChanged: {
                if (status === Loader.Error) {
                    console.log("SystemTray loader failed, continuing without system tray")
                    active = false
                } else if (status === Loader.Ready) {
                    console.log("SystemTray loaded successfully")
                }
            }
        }
    }
    
    
    TrayMenu {
        id: trayMenu
    }
    
    
    Process {
        id: volumeInfo
        command: ["bash", "-c", "wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{if($3==\"[MUTED]\") print \"MUTED 0\"; else print \"UNMUTED \" int($2*100)}'"]
        running: true
        
        stdout: StdioCollector {
            onStreamFinished: {
                let output = this.text.trim();
                if (output !== "") {
                    let parts = output.split(" ");
                    let state = parts[0];
                    let volume = parseInt(parts[1]);
                    
                    if (state === "MUTED") {
                        volumeIcon.text = "\udb81\udd7e";
                        volumeText.text = "0%";
                    } else {
                        volumeIcon.text = "\udb81\udd7e";
                        volumeText.text = volume + "%";
                    }
                }
            }
        }
        
        onExited: {
            if (exitCode !== 0) {
                volumeIcon.text = "\udb81\udd7e";
                volumeText.text = "Error";
            }
        }
    }
    
    Process {
        id: networkInfo
        command: ["bash", "-c", `
            if nmcli -t -f TYPE,STATE connection show --active | grep -q "ethernet:activated"; then
                echo "ETHERNET"
            elif nmcli -t -f TYPE,STATE connection show --active | grep -q "wifi:activated"; then
                SIGNAL=$(nmcli -t -f SIGNAL dev wifi | head -1)
                if [ "$SIGNAL" -gt 80 ]; then
                    echo "WIFI_EXCELLENT"
                elif [ "$SIGNAL" -gt 60 ]; then
                    echo "WIFI_GOOD"
                elif [ "$SIGNAL" -gt 40 ]; then
                    echo "WIFI_OK"
                elif [ "$SIGNAL" -gt 20 ]; then
                    echo "WIFI_WEAK"
                else
                    echo "WIFI_POOR"
                fi
            else
                echo "DISCONNECTED"
            fi
        `]
        running: true
        
        stdout: StdioCollector {
            onStreamFinished: {
                let output = this.text.trim();
                switch(output) {
                    case "ETHERNET":
                        networkDisplay.text = "\udb83\udc9d";
                        break;
                    case "WIFI_EXCELLENT":
                        networkDisplay.text = "\udb82\udd28";
                        break;
                    case "WIFI_GOOD":
                        networkDisplay.text = "\udb82\udd25";
                        break;
                    case "WIFI_OK":
                        networkDisplay.text = "\udb82\udd22";
                        break;
                    case "WIFI_WEAK":
                        networkDisplay.text = "\udb82\udd1f";
                        break;
                    case "WIFI_POOR":
                        networkDisplay.text = "\udb82\udd2f";
                        break;
                    default:
                        networkDisplay.text = "\udb83\udc9c";
                }
            }
        }
    }
    
    Timer {
        interval: 1000  
        running: true
        repeat: true
        onTriggered: volumeInfo.running = true
    }
    
    Timer {
        interval: 5000  
        running: true
        repeat: true
        onTriggered: networkInfo.running = true
    }
}
