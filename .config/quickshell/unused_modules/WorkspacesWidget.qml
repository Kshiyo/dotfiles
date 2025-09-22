import QtQuick
import Quickshell
import Quickshell.Hyprland
import "."

Rectangle {
    id: workspacesContainer
    color: "transparent"
    implicitWidth: workspacesRow.implicitWidth
    implicitHeight: workspacesRow.implicitHeight
    
  
    property int currentWorkspace: 1
    property var activeWorkspaces: []
    
    // Connect to Hyprland events for workspace changes
    Connections {
        target: Hyprland
        
        function onRawEvent(event) {
            if (event.name.includes("workspace") || event.name.includes("window")) {
                Qt.callLater(updateWorkspaces)
            }
        }
    }
    
    // Connect to workspace values changes
    Connections {
        target: Hyprland.workspaces
        function onValuesChanged() {
            Qt.callLater(updateWorkspaces)
        }
    }
    
  
    function updateWorkspaces() {
        try {
            const workspaces = Hyprland.workspaces.values
            let newActiveWorkspaces = []
            let newCurrentWorkspace = currentWorkspace
            
            for (let i = 0; i < workspaces.length; i++) {
                const ws = workspaces[i]
                
                
                newActiveWorkspaces.push({
                    id: ws.id,
                    focused: ws.focused
                })
                
              
                if (ws.focused === true) {
                    newCurrentWorkspace = ws.id
                }
            }
            
           
            newActiveWorkspaces.sort((a, b) => a.id - b.id)
            
            
            activeWorkspaces = newActiveWorkspaces
            currentWorkspace = newCurrentWorkspace
            
        } catch (error) {
            console.log("Error updating workspaces:", error)
        }
    }
    
   
    Component.onCompleted: {
        updateWorkspaces()
    }
    
    Row {
        id: workspacesRow
        spacing: 2  
        anchors.centerIn: parent
        padding: 2
        
        // Dynamic workspaces based on active ones
        Repeater {
            model: activeWorkspaces.length
            
            Rectangle {
                
                width: isActive ? 57 : text.implicitWidth + 10  
                height: 18
                radius: 9999  
                color: isActive ? Colors.accent : "transparent"  
                
                property bool isActive: activeWorkspaces[index] ? activeWorkspaces[index].id === currentWorkspace : false
                property int workspaceId: activeWorkspaces[index] ? activeWorkspaces[index].id : 0
                
               
                Behavior on color {
                    ColorAnimation { duration: 200 }
                }
                Behavior on width {
                    NumberAnimation { duration: 200; easing.type: Easing.OutQuad }
                }
                
                // Make workspaces clickable
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    
              
                    onEntered: {
                        if (!parent.isActive) {
                            parent.opacity = 1.0  
                        }
                    }
                    onExited: {
                        if (!parent.isActive) {
                            parent.opacity = 0.7 
                        }
                    }
                    
                    onClicked: Hyprland.dispatch("workspace " + workspaceId)
                }

                Text {
                    id: text
                    text: workspaceId.toString()
                    anchors.centerIn: parent
                    color: isActive ? Colors.text : "white"  
                    font.pixelSize: 11
                    font.family: "JetBrainsMono Nerd Font"  
                    font.bold: isActive  
                    opacity: parent.isActive ? 1.0 : 0.7  

                    renderType: Text.NativeRendering
                    x: Math.round(x)
                    y: Math.round(y)
                    
                   
                    Behavior on opacity {
                        NumberAnimation { duration: 200 }
                    }
                }
            }
        }
        
        // Fallback: show current workspace if no workspaces detected
        Rectangle {
            width: 52
            height: 22
            radius: 9999
            color: Colors.accent
            visible: activeWorkspaces.length === 0
            
            Text {
                text: currentWorkspace.toString()
                anchors.centerIn: parent
                color: Colors.text
                font.pixelSize: 12
                font.family: "JetBrainsMono Nerd Font"
                font.bold: true

                renderType: Text.NativeRendering
                x: Math.round(x)
                y: Math.round(y)
            }
        }
    }
}
