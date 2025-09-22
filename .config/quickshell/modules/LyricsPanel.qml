import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Qt5Compat.GraphicalEffects
import QtQuick.Effects
import Quickshell.Widgets
import qs

PanelWindow {
    id: lyricsPanel
    color: "transparent"
    WlrLayershell.namespace: "quickshell"
    WlrLayershell.layer: WlrLayer.Top
    exclusiveZone: 0

    anchors {
        top: true
        left: true
    }
    
    implicitWidth: 350
    implicitHeight: Math.max(40, lyricsText.paintedHeight + 20)

    ClippingRectangle {
        id: background
        color: lyricsPanel.lyricsbackground
        border.width: 1
        border.color: "transparent"
        anchors.fill: parent
        radius: 20
        

        Text {
            id: lyricsText
            color: lyricsPanel.lyricstext
            text: "♪"
            font.pixelSize: 13
            
            anchors.fill: parent
            anchors.margins: 10
            
            wrapMode: Text.WordWrap
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
            
         
            scale: 1.0
            
          
            transform: Translate {
                id: slideTransform
                x: 0
                y: 0
            }
            
           
            Behavior on scale {
                NumberAnimation {
                    duration: 50
                    easing.type: Easing.OutBack
                    
                }
            }
            
           
            function updateTextAnimated(newText) {
                if (newText !== text && newText.trim().length > 0) {
                    pendingText = newText
                    textChangeAnimation.running = true
                }
            }
            
            property string pendingText: ""
            
            //text change animation sequence with slide up
            SequentialAnimation {
                id: textChangeAnimation
                running: false
                
                // Slide up and scale down
                ParallelAnimation {
                    PropertyAnimation {
                        target: slideTransform
                        property: "y"
                        to: -lyricsPanel.height
                        duration: 100
                        easing.type: Easing.InCubic
                    }
                    PropertyAnimation { 
                        target: lyricsText
                        property: "scale"
                        to: 0.95
                        duration: 10
                        easing.type: Easing.InQuad
                    }
                }
                
                // Change the text and reset position to bottom
                ScriptAction {
                    script: {
                        lyricsText.text = lyricsText.pendingText
                        slideTransform.y = lyricsPanel.height
                    }
                }
                
                // Slide up from bottom and scale back to normal
                ParallelAnimation {
                    PropertyAnimation {
                        target: slideTransform
                        property: "y"
                        to: 0
                        duration: 150
                        easing.type: Easing.OutCubic
                    }
                    PropertyAnimation { 
                        target: lyricsText
                        property: "scale"
                        to: 1.0
                        duration: 50
                        easing.type: Easing.OutBack
                    }
                }
            }
        }
    }

    Timer {
        id: lyricsTimer
        interval: 100
        running: lyricsPanel.visible
        repeat: true
        onTriggered: {
            songCheckProcess.running = true
        }
    }

    Process {
        id: songCheckProcess
        command: ["/home/kshiyo/scripts/spot-lyrics.sh", lyricsPanel.songTitle, lyricsPanel.songArtist, playerWindow.songPosition]
        running: false
        
        stdout: StdioCollector {
            onTextChanged: {
                var output = text.trim();
                if (output.length > 0) {
                    lyricsText.updateTextAnimated(output);
                }
            }
        }

    }
}
