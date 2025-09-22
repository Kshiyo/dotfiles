import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import "."

Rectangle {
    id: weatherWidget
    color: "transparent"
    
   
    width: systemWidgets.visible ? 
           (weatherRow.implicitWidth + systemWidgets.implicitWidth + 20) : 
           (weatherRow.implicitWidth + 3)
    
    height: weatherRow.implicitHeight
    radius: 28
    
    // Toggle state for system widgets visibility
    property bool systemWidgetsVisible: false
    

    Behavior on width {
        NumberAnimation { 
            duration: 600
            easing.type: Easing.InOutQuad 
        }
    }

    RowLayout {
        id: weatherRow
        anchors {
            left: parent.left
            verticalCenter: parent.verticalCenter
            leftMargin: 0
        }
        spacing: 1

        Text {
            id: weatherIcon
            text: ""
            color: "white"
            font.pixelSize: 25
            Layout.alignment: Qt.AlignVCenter
            font.family: "JetBrainsMono"
            opacity: 1
        }

        Text {
            id: weatherTemp
            text: ""
            color: "white"
            font.pixelSize: 12
            font.family: "JetBrainsMono"
            opacity: 1
        }
        
        // Weather-specific MouseArea with left and right click
        MouseArea {
            id: weatherMouseArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton  
            z: 1

            onClicked: {
                if (mouse.button === Qt.LeftButton) {
                 
                    weather.running = true
                } else if (mouse.button === Qt.RightButton) {
                   
                    weatherWidget.systemWidgetsVisible = !weatherWidget.systemWidgetsVisible
                    console.log("System widgets toggled:", weatherWidget.systemWidgetsVisible)
                }
            }
            
            Process {
                id: weather
                command: ["gapplication", "launch", "org.gnome.Weather"]
                running: false
            }
        }
    }
    
    // System widgets that slide in when toggled visible
    Loader {
        id: systemWidgets
        anchors {
            left: weatherRow.right
            verticalCenter: parent.verticalCenter
            leftMargin: 10
        }
        source: "SystemWidgets.qml"
        
        
        visible: weatherWidget.systemWidgetsVisible
        
        
        transform: Translate {
            x: visible ? 0 : systemWidgets.width
            
            Behavior on x {
                NumberAnimation { 
                    duration: 500
                    easing.type: Easing.InOutQuad 
                }
            }
        }
        
     
        opacity: visible ? 1.0 : 0.0
        Behavior on opacity {
            NumberAnimation { 
                duration: 500
                easing.type: Easing.InOutQuad 
            }
        }
    }

    Process {
        id: weatherInfo
        command: ["/home/kshiyo/scripts/wttr-test.sh"]
        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                let output = this.text.trim();
                console.log("Weather output:", output);
                
                if (output !== "") {
                    let spaceIndex = output.indexOf(" ");
                    if (spaceIndex !== -1) {
                        weatherIcon.text = output.substring(0, spaceIndex);
                        weatherTemp.text = output.substring(spaceIndex + 1);
                    } else {
                        weatherIcon.text = "";
                        weatherTemp.text = output;
                    }
                } else {
                    weatherIcon.text = "❓";
                    weatherTemp.text = "";
                }
            }
        }
        
        onExited: {
            if (exitCode !== 0) {
                console.log("Weather script failed with code:", exitCode);
                weatherIcon.text = "⚠️";
                weatherTemp.text = "Error";
            }
        }
    }
      
    Timer {
        interval: 1800000
        running: true
        repeat: true
        onTriggered: weatherInfo.running = true
    }
}
