import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import "."

RowLayout {
    id: mediaDisplay
    anchors.centerIn: parent
    spacing: 5
    width: songName.implicitWidth + songStatus.implicitWidth 
    height: songName.implicitHeight + songStatus.implicitHeight

    //Shared data properties - PlayerControl will read from these
    property string sharedSongTitle: ""
    property string sharedSongArtist: ""
    property string sharedAlbumArt: ""
    property bool sharedIsPlaying: false
    property real sharedSongPosition: 0
    property real sharedSongLength: 0
    property string sharedStatus: ""

    property var playerControlWindow: null
    
    Text {
        id: songStatus
        text: ""
        color: Colors.accent
        font.pixelSize: statusMouseArea.containsMouse ? 22 : 20
        Layout.alignment: Qt.AlignVCenter
        font.family: "JetBrainsMono"
        opacity: 1

        Behavior on font.pixelSize {
            NumberAnimation { duration: 100 }
        }

        renderType: Text.NativeRendering
        x: Math.round(x)
        y: Math.round(y)

        MouseArea {
            id: statusMouseArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor

            Behavior on opacity {
                NumberAnimation { duration: 150 }
            }
            
            onClicked: playPauseToggle.running = true
            
            Process {
                id: playPauseToggle
                command: ["playerctl","--player=spotify,%any", "play-pause"]
                running: false
            }
        }   
    }
    
    Text {
        id: songName
        text: ""
        color: Colors.accent
        font.pixelSize: 12
        font.family: "JetBrainsMono"
        opacity: 1
        Layout.alignment: Qt.AlignVCenter

        renderType: Text.NativeRendering
        x: Math.round(x)
        y: Math.round(y)

        MouseArea {
            id: nameMouseArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor

            onClicked: {
                console.log("DEBUG: Song name clicked")
                
                if (!playerControlWindow) {
                    console.log("DEBUG: Creating new PlayerControl window")
                    let component = Qt.createComponent("PlayerControl.qml")
                    
                    if (component.status === Component.Ready) {
                        playerControlWindow = component.createObject(null, {
                         
                            "mediaDataSource": mediaDisplay
                        })
                        
                        if (playerControlWindow) {
                            console.log("DEBUG: Player control window created")
                        } else {
                            console.log("ERROR: Failed to create player control window object")
                        }
                    } else if (component.status === Component.Error) {
                        console.log("ERROR: Component creation failed:", component.errorString())
                    }
                }
                
            
                if (playerControlWindow) {
                    playerControlWindow.visible = !playerControlWindow.visible
                }
            }
            
          
            onWheel: (wheel) => {
                if (wheel.angleDelta.y > 0) {
                    volumeUpProcess.running = true
                } else if (wheel.angleDelta.y < 0) {
                    volumeDownProcess.running = true
                }
                wheel.accepted = true
            }
            
            Process {
                id: volumeUpProcess
                command: ["playerctl","--player=spotify,%any", "volume", "0.1+"]
                running: false
            }
            
            Process {
                id: volumeDownProcess
                command: ["playerctl","--player=spotify,%any", "volume", "0.1-"]
                running: false
            }
        }   
    }
    
    //Process to fetch ALL media info 
    Process {
        id: playerInfo
        command: ["playerctl","--player=spotify,%any", "metadata", "--format", "{{status}}|{{title}}|{{artist}}|{{mpris:artUrl}}|{{position}}|{{mpris:length}}"]
        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                let output = this.text.trim();
                if (output !== "") {
                    let parts = output.split("|");
                    let status = parts[0] || "";
                    let title = parts[1] || "";
                    let artist = parts[2] || "";
                    let artUrl = parts[3] || "";
                    let position = parts[4] || "0";
                    let length = parts[5] || "0";
                    
                    // Update shared properties for PlayerControl
                    mediaDisplay.sharedSongTitle = title;
                    mediaDisplay.sharedSongArtist = artist;
                    mediaDisplay.sharedAlbumArt = artUrl;
                    mediaDisplay.sharedIsPlaying = (status === "Playing");
                    mediaDisplay.sharedSongPosition = parseInt(position) / 1000000 || 0;
                    mediaDisplay.sharedSongLength = parseInt(length) / 1000000 || 0;
                    mediaDisplay.sharedStatus = status;
                    
                    
                    if (status === "Playing") {
                        songStatus.text = "";
                    } else if (status === "Paused") {
                        songStatus.text = "";
                    } else {
                        songStatus.text = ""; 
                    }
                    
                   
                    if (title && title.length > 21) {
                        songName.text = title.substring(0, 21) + "...";
                    } else {
                        songName.text = title || "No title";
                    }
                } else {
                   
                    mediaDisplay.sharedSongTitle = "";
                    mediaDisplay.sharedSongArtist = "";
                    mediaDisplay.sharedAlbumArt = "";
                    mediaDisplay.sharedIsPlaying = false;
                    mediaDisplay.sharedSongPosition = 0;
                    mediaDisplay.sharedSongLength = 0;
                    mediaDisplay.sharedStatus = "";
                    
                    songStatus.text = "";
                    songName.text = "";
                }
            }
        }
    }
    
    Timer {
        interval: 1000 
        running: true
        repeat: true
        onTriggered: playerInfo.running = true
    }
}
