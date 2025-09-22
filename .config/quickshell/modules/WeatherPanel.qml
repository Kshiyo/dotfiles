import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Qt5Compat.GraphicalEffects
import QtQuick.Effects
import Quickshell.Widgets
import qs
import "."

PanelWindow {
    id: weatherPanel
    color: "transparent"
    visible: GlobalStates.weatherWidgetOpen

    WlrLayershell.namespace: "quickshell"
    WlrLayershell.layer: WlrLayer.Top
    exclusiveZone: 0
    
    anchors {
        top: true
        right: true
    }

    margins {
        top: 5
        right: 5
    }
    Text {

    }

    implicitWidth: 300
    implicitHeight: 150

    Rectangle {
        id: background
        color: "#801a1a1a"
        border.width: 1
        border.color: "transparent"
        anchors.fill: parent
        radius: 20

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 7

            // Top row with icon and temperature
            RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: 60  
                spacing: 15

                // Weather icon 
                Text {
                    id: weatherIcon
                    color: "white" 
                    text: "󰄛"
                    font.pixelSize: 50  
                    Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter
                }

                Item {
                    Layout.fillWidth: true
                }

                // Temperature 
                Text {
                    id: weatherTemp
                    color: Colors.accent
                    text: "?°C"
                    font.pixelSize: 26  
                    font.weight: Font.Light
                    Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                }
            }

            // Weather condition title 
            Text {
                id: weatherDescription
                Layout.fillWidth: true
                Layout.preferredHeight: 25  
                color: "white" 
                text: ""
                font.pixelSize: 16  
                font.weight: Font.Medium
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }

            // Weather Joke 
            Text {
                id: weatherJoke
                Layout.fillWidth: true
                Layout.fillHeight: true  
                Layout.maximumHeight: 35  
                color: "#D1D5DB"
                text: ""
                font.pixelSize: 11 
                font.weight: Font.Light
                wrapMode: Text.WordWrap
                opacity: 0.8
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    // Weather data process
    Process {
        id: weatherProcess
        command: ["/home/kshiyo/scripts/weather_panel.sh"]
        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                let output = this.text.trim();
                console.log("Weather JSON output:", output);
                
                try {
                   
                    let data = JSON.parse(output);
                    
                    // Extract icon and temperature from the "text" field
                    let textParts = data.text.split(" ");
                    if (textParts.length >= 2) {
                        weatherIcon.text = textParts[0];
                        weatherTemp.text = textParts[1];
                    }
                    
                    // Extract description and joke from the "tooltip" field
                    let tooltipParts = data.tooltip.split(" - ");
                    if (tooltipParts.length >= 2) {
                        weatherDescription.text = tooltipParts[0];
                        weatherJoke.text = tooltipParts[1];
                    }
                    
                } catch (e) {
                    console.log("Failed to parse weather JSON:", e);
                    console.log("Raw output was:", output);
                    weatherIcon.text = "❓";
                    weatherTemp.text = "--°C";
                    weatherDescription.text = "Parse Error";
                    weatherJoke.text = "JSON got confused today";
                }
            }
        }
        
        onExited: {
            if (exitCode !== 0) {
                console.log("Weather script failed with exit code:", exitCode);
                weatherIcon.text = "⚠️";
                weatherTemp.text = "Error";
                weatherDescription.text = "Script Failed";
                weatherJoke.text = "Script's having a bad day";
            }
        }
    }

    IpcHandler {
        target: "weatherWidget"

        function toggle(): void {
            GlobalStates.weatherWidgetOpen = !GlobalStates.weatherWidgetOpen
        }
    }

}
