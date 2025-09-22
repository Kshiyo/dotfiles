import QtQuick
import QtQuick.Layouts
import "."

Rectangle{
    id: timeDisplay
    color: "transparent"
    width: dateTime.implicitWidth + 20   
    height: dateTime.implicitHeight + 1 
    radius: 30
    
    property string currentDate: ""
    property string currentTime: ""
    property string datetime: currentDate + " | " + currentTime
    
    // Date display 
    Text {
        id: dateTime
        text: timeDisplay.datetime
        color: "#ffffff"
        font.pixelSize: 12
        font.family: "JetBrainsMono"
        anchors.centerIn: parent
        opacity: 1.0 


        
        renderType: Text.NativeRendering
        x: Math.round(x)
        y: Math.round(y)
    }
    
   
    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            var now = new Date()
            timeDisplay.currentDate = Qt.formatDate(now, "dd MMMM")
            timeDisplay.currentTime = Qt.formatTime(now, "HH:mm")
        }
    }
} 