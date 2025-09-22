import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Qt5Compat.GraphicalEffects
import QtQuick.Effects
import Quickshell.Widgets
import qs
import "."

PanelWindow {
    id: playerWindow
    visible: GlobalStates.playerWidgetOpen
    color: "transparent"

    property bool showLyrics: false

    readonly property real waveAmplitude: 1.5
    readonly property real waveFrequency: 9
    readonly property real waveSpeed: 400.0
    readonly property int animationFPS: 60

    WlrLayershell.namespace: "quickshell"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    
    anchors {
        top: true
        left: true
    }

    margins {
        top: 5
        left: 5
    }
    
    implicitWidth: 350
    implicitHeight: 125
    
    exclusiveZone: 0
    
    property string songTitle: ""
    property string songArtist: ""
    property string albumArt: ""
    property bool isPlaying: false
    property real songPosition: 0.0
    property real songLength: 0.0
    property var artUrl: playerWindow.albumArt
    
    property string artDownloadLocation: "/tmp/quickshell-coverart"
    property string artFileName: ""
    property string artFilePath: ""
    property bool downloaded: false
    
    property color artDominantColor: colorQuantizer.colors[0]
 
    property color artTextColor: {
        if (artDominantColor.hslLightness < 0.5) {
            return Colors.white  // White text for dark backgrounds
        } else {
            return Colors.black // Black text for light backgrounds
        }
    }

    property color artTextColorOpp: {
        if (artDominantColor.hslLightness < 0.5) {
            return Colors.balck  
        } else {
            return Colors.white 
        }
    }

    
 
    onVisibleChanged: {
        console.log("DEBUG: PlayerControl visibility changed to:", visible)
        if (visible) {
            console.log("DEBUG: PlayerControl window is now visible")
            mediaInfoProcess.running = true
        }
    }

    onArtUrlChanged: {
        console.log("Art URL changed to:", playerWindow.artUrl)
        
        if (!playerWindow.artUrl || playerWindow.artUrl.length == 0) {
            playerWindow.downloaded = false
            playerWindow.artFileName = ""
            playerWindow.artFilePath = ""
            return;
        }
        
    
        playerWindow.artFileName = Qt.md5(playerWindow.artUrl) + ".jpg"
        playerWindow.artFilePath = artDownloadLocation + "/" + playerWindow.artFileName
        
        console.log("Art filename will be:", playerWindow.artFileName)
        console.log("Full path will be:", playerWindow.artFilePath)
        
        playerWindow.downloaded = false
        coverArtDownloader.running = true
    }

    // cover art downloader
    Process {
        id: coverArtDownloader
        command: [ 
            "bash", "-c", 
            `mkdir -p "${artDownloadLocation}" && if [ ! -f "${playerWindow.artFilePath}" ]; then curl -sSL "${playerWindow.artUrl}" -o "${playerWindow.artFilePath}"; fi`
        ]
        
        onExited: (exitCode, exitStatus) => {
            console.log("Download process exited with code:", exitCode, "status:", exitStatus)
            if (exitCode === 0) {
                console.log("Cover art downloaded successfully to:", playerWindow.artFilePath)
                playerWindow.downloaded = true
            } else {
                console.warn("Failed to download cover art. Exit code:", exitCode)
                console.warn("URL was:", playerWindow.artUrl)
                console.warn("Target path was:", playerWindow.artFilePath)
                playerWindow.downloaded = false
            }
        }
        
        stderr: StdioCollector {
            onStreamFinished: {
                if (this.text.trim()) {
                    console.warn("Download stderr:", this.text.trim())
                }
            }
        }
    }

    // ColorQuantizer 
    ColorQuantizer {
        id: colorQuantizer
        source: (playerWindow.downloaded && playerWindow.artFilePath) ? Qt.resolvedUrl("file://" + playerWindow.artFilePath) : ""
        depth: 0
        rescaleSize: 1 // Rescale to 1x1 pixel for faster processing
        
        onSourceChanged: {
            if (source) {
                console.log("ColorQuantizer loading:", source)
            }
        }
        
        onColorsChanged: {
            console.log("ColorQuantizer extracted colors:", colors)
        }
    }
    
    // Background
    ClippingRectangle {
        id: background
        anchors.fill: parent
        color: "#801a1a1a"
        radius: 20

        // album art image
        Image {
            id: albumArtImage
            anchors.fill: parent
            anchors.margins: 1
            source: (playerWindow.downloaded && playerWindow.artFilePath) ? Qt.resolvedUrl("file://" + playerWindow.artFilePath) : ""
            fillMode: Image.PreserveAspectCrop
            cache: false
            asynchronous: true
            
            onStatusChanged: {
                console.log("Album art image status:", status, "source:", source)
            }
            
            // Fallback if no art
            Rectangle {
                anchors.fill: parent
                color: "#666666"
                radius: 5
                visible: albumArtImage.status !== Image.Ready
                
                Text {
                    anchors.centerIn: parent
                    text: "♪"
                    color: "white"
                    font.pixelSize: 24
                }
            }

            layer.enabled: true
            layer.effect: MultiEffect {
                source: albumArtImage
                saturation: 1
                blurEnabled: false
                blurMax: 10
                blur: 1
            }
        }

        Rectangle{
            anchors.fill: parent
            color: ColorUtils.transparentize(ColorUtils.mix(artDominantColor, artTextColor, 0.7), 0.5)
            radius: parent.radius
        }
        
        RowLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 10
            
            // Info & Controls
            ColumnLayout {
                Layout.fillHeight: true
                Layout.fillWidth: true
                spacing: 1
                
                RowLayout{
                    // Song Title
                    Text {
                        Layout.fillWidth: true
                        text: truncateText(playerWindow.songTitle || "No title", 28)
                        color: artTextColorOpp
                        font.pixelSize: 15
                        font.bold: true
                        maximumLineCount: 1
                        leftPadding: 9
                        elide: Text.ElideRight
                    }
                    
                    // Lyrics Button
                    Rectangle {
                        id: lyricsButton
                        Layout.alignment: Qt.AlignRight
                        
                        width: lyricsText.width + 8
                        height: lyricsText.height + 5
                        color: lyricsMouseArea.containsMouse ? "#333333" : artDominantColor
                        radius: 16
                        
                        Text {
                            id: lyricsText
                            renderType: Text.NativeRendering
                            anchors.centerIn: parent
                            text: "Lyrics"
                            color: lyricsMouseArea.containsMouse ? Colors.white : artTextColor
                            font.pixelSize: 9
                        }
                        
                        MouseArea {
                            id: lyricsMouseArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                console.log("Current dominant color:", artDominantColor)
                                playerWindow.showLyrics = !playerWindow.showLyrics
                            }
                        }
                    }
                }
                
                // Artist 
                Text {
                    Layout.fillWidth: true
                    text: truncateText(playerWindow.songArtist || "Unknown artist", 32)
                    color: ColorUtils.transparentize(artTextColorOpp, 0.2)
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
                        color: artTextColorOpp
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
                                color: artTextColorOpp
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
                                    var amplitude = (parent.height / 5) * spermAmplitudeMultiplier;
                                    var frequency = spermFrequency;
                                    var phase = Date.now() / waveSpeed;
                                    var centerY = height / 2;
                                    
                                    if (fillWidth > ctx.lineWidth) {
                                        ctx.strokeStyle = artTextColorOpp
                                        ctx.lineWidth = 3.5;
                                        ctx.lineCap = "round";
                                        ctx.lineJoin = "round";
                                        
                                       
                                        ctx.imageSmoothingEnabled = true;
                                        ctx.imageSmoothingQuality = "high";
                                        
                                        ctx.beginPath();
                                        
                                        if (playerWindow.isPlaying && amplitude > 0) {
                                            // PLAYING: Draw wavy line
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
                                        } else {
                                            // PAUSED: Draw straight line
                                            ctx.moveTo(ctx.lineWidth / 2, centerY);
                                            ctx.lineTo(fillWidth, centerY);
                                        }
                                        
                                        ctx.stroke();
                                    }
                                }
                                
                                Behavior on spermAmplitudeMultiplier {
                                    NumberAnimation { 
                                        duration: 500
                                        easing.type: Easing.OutCubic
                                    }
                                }
                                
                                Timer {
                                    interval: 1000 / wavyFill.spermFps
                                    running: playerWindow.visible && (playerWindow.isPlaying || wavyFill.spermAmplitudeMultiplier > 0)
                                    repeat: true
                                    onTriggered: wavyFill.requestPaint()
                                }
                                
                                Connections {
                                    target: playerWindow
                                    function onSongPositionChanged() { 
                                        wavyFill.requestPaint()
                                    }
                                    function onIsPlayingChanged() {
                                        wavyFill.requestPaint()
                                    }
                                }
                            }   

                            // Background track 
                            Rectangle {
                                anchors.right: parent.right
                                width: (1 - (playerWindow.songPosition / Math.max(playerWindow.songLength, 1))) * parent.width - 6
                                height: parent.height/2 
                                anchors.verticalCenter: parent.verticalCenter
                                radius: parent.height / 2
                                color: "#1a1a1a"
                            }
                            
                            // End indicator bar
                            Rectangle {
                                anchors.right: parent.right
                                width:2
                                anchors.verticalCenter: parent.verticalCenter
                                height: parent.height
                                radius: 100
                                color: artTextColorOpp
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
                                color: artTextColorOpp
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
                        color: playMouseArea.containsMouse ? "#333333" : artDominantColor
                        radius: 16
                        
                        Text {
                            anchors.centerIn: parent
                            text: playerWindow.isPlaying ? "" : ""
                            color: playMouseArea.containsMouse ? Colors.white : artTextColor
                            font.pixelSize: 22
                        }
                        
                        MouseArea {
                            id: playMouseArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                togglePlayPause.running = true
                                playerWindow.isPlaying = !playerWindow.isPlaying 
                            }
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
    
    // Media info fetching
    Process {
        id: mediaInfoProcess
        command: ["playerctl", "--player=spotify,%any", "metadata", "--format", "{{title}}|{{artist}}|{{mpris:artUrl}}|{{status}}|{{position}}|{{mpris:length}}"]
        running: false
        
        stdout: StdioCollector {
            onStreamFinished: {
                let data = this.text.trim()
                if (data && data !== "No players found") {
                    let parts = data.split('|')
                    if (parts.length >= 6) {
                        playerWindow.songTitle = parts[0] || "Unknown"
                        playerWindow.songArtist = parts[1] || "Unknown"
                        playerWindow.albumArt = parts[2] || ""
                        playerWindow.isPlaying = parts[3] === "Playing"
                        playerWindow.songPosition = parseFloat(parts[4]) / 1000000 || 0.0
                        playerWindow.songLength = parseFloat(parts[5]) / 1000000 || 0.0
                    }
                }
            }
        }
    }
    
    // Control processes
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
        property var lyricsbackground: artDominantColor
        property var lyricstext: artTextColor
        margins.top: playerWindow.implicitHeight + 10
        margins.left: playerWindow.margins.left
    }
    
    Timer {
        interval: 1000
        running: playerWindow.visible
        repeat: true
        onTriggered: mediaInfoProcess.running = true
    }


    IpcHandler {
        target: "playerWidget"

        function toggle(): void {
            GlobalStates.playerWidgetOpen = !GlobalStates.playerWidgetOpen
            playerWindow.showLyrics = false
        }
    }

}
