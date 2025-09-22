import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Qt5Compat.GraphicalEffects
import QtQuick.Effects
import Quickshell.Widgets
import "."

PanelWindow {
    id: playerWindow
    visible: false
    color: "transparent"
    
   
    readonly property real waveAmplitude: 1
    readonly property real waveFrequency: 9
    readonly property real waveSpeed: 350.0
    readonly property int animationFPS: 60  
    
  
    property var mediaDataSource: null
    
    
    WlrLayershell.namespace: "quickshell"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    
    anchors {
        top: parent.top
        left: parent.left
    }

    margins {
        top: 6
        left: 10
    }
    
    implicitWidth: 350
    implicitHeight: 125
    exclusiveZone: 0
    
    //Computed properties that read from MediaWidget
    property string songTitle: mediaDataSource ? mediaDataSource.sharedSongTitle : ""
    property string songArtist: mediaDataSource ? mediaDataSource.sharedSongArtist : ""
    property string albumArt: mediaDataSource ? mediaDataSource.sharedAlbumArt : ""
    property bool isPlaying: mediaDataSource ? mediaDataSource.sharedIsPlaying : false
    property real songPosition: mediaDataSource ? mediaDataSource.sharedSongPosition : 0
    property real songLength: mediaDataSource ? mediaDataSource.sharedSongLength : 0
    
 
    onVisibleChanged: {
        console.log("DEBUG: PlayerControl visibility changed to:", visible)
    }
    
    // Background
    Rectangle {
        id: background
        anchors.fill: parent
        color: "#801a1a1a"
        radius: 14

        layer.enabled: true
        layer.effect: OpacityMask {
            maskSource: Rectangle {
                width: background.width
                height: background.height
                radius: background.radius
            }
        }

        Image {
            id: blurredArt
            anchors.fill: parent
            source: playerWindow.albumArt
            sourceSize.width: background.width
            sourceSize.height: background.height
            fillMode: Image.PreserveAspectCrop
            cache: false
            antialiasing: true
            asynchronous: true

            layer.enabled: true
            layer.effect: MultiEffect {
                source: blurredArt
                saturation: 0.2
                blurEnabled: true
                blurMax: 100
                blur: 1
            }
        }
        
        

        RowLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 10
            
            // Album Art
            ClippingRectangle {
                Layout.preferredWidth: 100
                Layout.preferredHeight: 100
                radius: 15
                color: "transparent"
               
                Image {
                    id: albumArtImage
                    anchors.fill: parent
                    anchors.margins: 1
                    source: playerWindow.albumArt
                    fillMode: Image.PreserveAspectCrop
                    
                    
                    // Smooth transitions for loading states
                    Behavior on opacity {
                        NumberAnimation { duration: 200 }
                    }
                    
                    onStatusChanged: {
                        if (status === Image.Loading) opacity = 0.7
                        else if (status === Image.Ready) opacity = 1.0
                    }
                    

                    Rectangle {
                        anchors.fill: parent
                        color: Colors.accent
                        radius: 5
                        visible: albumArtImage.status === Image.Error || 
                                albumArtImage.status === Image.Null ||
                                albumArtImage.status !== Image.Ready
                     
                        opacity: albumArtImage.status === Image.Loading ? 0.5 : 1.0
                        
                        Behavior on opacity {
                            NumberAnimation { duration: 200 }
                        }
                        
                        Text {
                            anchors.centerIn: parent
                            text: albumArtImage.status === Image.Loading ? "⟳" : "♪"
                            color: Colors.text
                            font.pixelSize: 24
                            
                            // Rotate animation for loading
                            RotationAnimation on rotation {
                                running: albumArtImage.status === Image.Loading
                                from: 0
                                to: 360
                                duration: 1000
                                loops: Animation.Infinite
                            }
                        }
                    }
                }
            }
            
            ColumnLayout {
                Layout.fillHeight: true
                Layout.fillWidth: true
                spacing: 1
                
                // Song Title 
                Text {
                    Layout.fillWidth: true
                    text: truncateText(playerWindow.songTitle || "No title", 28)
                    color: "white"
                    font.pixelSize: 15
                    font.bold: true
                    maximumLineCount: 1
                    leftPadding: 9
                    elide: Text.ElideRight
                }
                
                // Artist  
                Text {
                    Layout.fillWidth: true
                    text: truncateText(playerWindow.songArtist || "Unknown artist", 32)
                    color: "#cccccc"
                    font.pixelSize: 12
                    elide: Text.ElideRight
                    leftPadding: 9
                    maximumLineCount: 1
                }
                
               
                Item { Layout.fillHeight: true }
                
                // controls 
                Item {
                    Layout.fillWidth: true
                    implicitHeight: 45
                    
                    // Time Display
                    Text {
                        id: trackTime
                        anchors.bottom: controlsRow.top
                        anchors.bottomMargin: 2
                        anchors.left: parent.left
                        font.pixelSize: 10
                        leftPadding: 9
                        color: "#cccccc"
                        text: `${formatTime(playerWindow.songPosition)} / ${formatTime(playerWindow.songLength)}`
                    }
                    
                    // Controls Row
                    RowLayout {
                        id: controlsRow
                        anchors {
                            bottom: parent.bottom
                            left: parent.left
                            right: parent.right
                        }
                        
                        // Previous Button
                        Rectangle {
                            width: 24
                            height: 24
                            color: prevMouseArea.containsMouse ? "#333333" : "transparent"
                            radius: 12
                            
                            Text {
                                anchors.centerIn: parent
                                text: "󰒮"
                                color: Colors.accent
                                font.pixelSize: 18
                            }
                            
                            MouseArea {
                                id: prevMouseArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: previousTrack.running = true
                            }
                        }
                        
                        // Material You style Progress bar (Courtesy of end4/dots - illogical impulse)
                        Item {
                            Layout.fillWidth: true
                            implicitHeight: 7
                            
                            Canvas {
                                id: wavyFill
                                anchors.fill: parent
                                height: parent.height * 4
                                
                                property real spermAmplitudeMultiplier: playerWindow.isPlaying ? waveAmplitude : 0
                                property real spermFrequency: waveFrequency
                                property real spermFps: animationFPS
                                
                                onPaint: {
                                    var ctx = getContext("2d");
                                    ctx.clearRect(0, 0, width, height);
                                    
                                    var progress = playerWindow.songPosition / Math.max(playerWindow.songLength, 1);
                                    var fillWidth = progress * width;
                                    var amplitude = (parent.height / 6) * spermAmplitudeMultiplier;
                                    var frequency = spermFrequency;
                                    var phase = Date.now() / waveSpeed;
                                    var centerY = height / 2;
                                    
                                    if (fillWidth > ctx.lineWidth) {
                                        // Draw the wavy progress line 
                                        ctx.strokeStyle = Colors.accent;
                                        ctx.lineWidth = 3;
                                        ctx.lineCap = "round";
                                        ctx.lineJoin = "round";
                                        
                                    
                                        ctx.imageSmoothingEnabled = true;
                                        ctx.imageSmoothingQuality = "high";
                                        
                                        ctx.beginPath();
                                        
                                    
                                        var startX = ctx.lineWidth / 2;
                                        var startY = centerY + amplitude * Math.sin(frequency * 2 * Math.PI * startX / width + phase);
                                        ctx.moveTo(startX, startY);
                                        
                                     
                                        var step = 1;
                                        for (var x = startX + step; x <= fillWidth; x += step) {
                                            var waveY = centerY + amplitude * Math.sin(frequency * 2 * Math.PI * x / width + phase);
                                            ctx.lineTo(x, waveY);
                                        }
                                        
                                      
                                        if (fillWidth > startX + step) {
                                            var endY = centerY + amplitude * Math.sin(frequency * 2 * Math.PI * fillWidth / width + phase);
                                            ctx.lineTo(fillWidth, endY);
                                        }
                                        
                                        ctx.stroke();
                                    }
                                }
                                
                            
                                Behavior on spermAmplitudeMultiplier {
                                    NumberAnimation { 
                                        duration: 300
                                        easing.type: Easing.OutCubic
                                    }
                                }
                                
                                
                                Timer {
                                    interval: 1000 / wavyFill.spermFps
                                    running: playerWindow.isPlaying && playerWindow.visible
                                    repeat: true
                                    onTriggered: wavyFill.requestPaint()
                                }
                                
                                
                                Connections {
                                    target: playerWindow
                                    function onSongPositionChanged() { 
                                        if (playerWindow.isPlaying) wavyFill.requestPaint()
                                    }
                                }
                            }   

                            // Background track 
                            Rectangle {
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                width: (1 - (playerWindow.songPosition / Math.max(playerWindow.songLength, 1))) * parent.width - 6
                                height: parent.height/2
                                radius: parent.height / 2
                                color: "#333333"
                            }
                            
                            // End indicator bar
                            Rectangle {
                                anchors.right: parent.right
                                width: 2 
                                height: parent.height
                                radius: 10
                                color: Colors.accent
                            }
                            
                    
                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    var newPosition = (mouse.x / width) * playerWindow.songLength
                                    seekToPosition.command = ["playerctl", "--player=spotify,%any", "position", newPosition.toString()]
                                    seekToPosition.running = true
                                }
                                cursorShape: Qt.PointingHandCursor
                            }
                        }
                        
                        // Next Button
                        Rectangle {
                            width: 24
                            height: 24
                            color: nextMouseArea.containsMouse ? "#333333" : "transparent"
                            radius: 12
                            
                            Text {
                                anchors.centerIn: parent
                                text: "󰒭"
                                color: Colors.accent
                                font.pixelSize: 18
                            }
                            
                            MouseArea {
                                id: nextMouseArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: nextTrack.running = true
                            }
                        }
                    }
                    
                    // Play/Pause Button
                    Rectangle {
                        id: playPauseButton
                        anchors.right: parent.right
                        anchors.rightMargin: 0
                        anchors.bottom: controlsRow.top
                        anchors.bottomMargin: 5
                        width: 25
                        height: 25
                        color: playMouseArea.containsMouse ? "#333333" : Colors.accent
                        radius: 16
                        
                        Text {
                            anchors.centerIn: parent
                            text: playerWindow.isPlaying ? "" : ""
                            color: playMouseArea.containsMouse ? "white" : Colors.text
                            font.pixelSize: 22
                        }
                        
                        MouseArea {
                            id: playMouseArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: togglePlayPause.running = true
                        }
                        
                    }
                }
            }
        }
    }
    
    // Text truncation
    function truncateText(text, maxLength) {
        if (!text) return ""
        if (text.length <= maxLength) return text
        return text.substring(0, maxLength) + "..."
    }
    
    // Format time 
    function formatTime(seconds) {
        if (!seconds || seconds < 0) return "0:00"
        let mins = Math.floor(seconds / 60)
        let secs = Math.floor(seconds % 60)
        return mins + ":" + (secs < 10 ? "0" : "") + secs
    }
    
    //Control processes 
    Process {
        id: togglePlayPause
        command: ["playerctl", "--player=spotify,%any", "play-pause"]
        running: false
    }
    
    Process {
        id: previousTrack
        command: ["playerctl", "--player=spotify,%any", "previous"]
        running: false
    }
    
    Process {
        id: nextTrack
        command: ["playerctl", "--player=spotify,%any", "next"]
        running: false
    }
    
    Process {
        id: seekToPosition
        running: false
    }

    LyricsPanel {
        id: lyricsPanel
        visible: playerWindow.showLyrics
        property string songTitle: playerWindow.songTitle
        property string songArtist: playerWindow.songArtist
        property real songPosition: playerWindow.songPosition
   
    }
}
