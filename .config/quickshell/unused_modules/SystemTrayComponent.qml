import QtQuick
import QtQuick.Layouts 
import Quickshell.Services.SystemTray

Row {
    spacing: 6
    
    // TrayMenu reference 
    property var trayMenu: null
    
    property var systemTray: SystemTray
    property bool trayAvailable: systemTray && systemTray.items
    
    Component.onCompleted: {
        console.log("SystemTrayComponent loaded, available:", trayAvailable)
        console.log("TrayMenu reference:", trayMenu)
    }
    
    Repeater {
        model: parent.trayAvailable ? parent.systemTray.items : []
        
        delegate: Item {
            width: 24
            height: 24
            
            visible: modelData && modelData.id && modelData.icon && modelData.id !== "spotify"
            
            property bool isHovered: trayMouseArea.containsMouse
            
            Rectangle {
                anchors.centerIn: parent
                width: 15
                height: 15
                radius: 4
                color: "transparent"
                clip: true
                
                Image {
                    id: trayIcon
                    anchors.centerIn: parent
                    width: 13
                    height: 13
                    smooth: true
                    asynchronous: true
                    fillMode: Image.PreserveAspectFit
                    source: {
                        if (!modelData || !modelData.icon) return ""
                        const icon = modelData.icon
                        if (icon.startsWith("file://")) return icon
                        if (icon.startsWith("/")) return "file://" + icon
                        return icon
                    }
                    
                    opacity: status === Image.Ready ? 1 : 0
                    Behavior on opacity {
                        NumberAnimation {
                            duration: 300
                            easing.type: Easing.OutCubic
                        }
                    }
                    
                    onStatusChanged: {
                        if (status === Image.Error) {
                            console.log("SystemTray: Failed to load icon for", modelData?.id || "unknown")
                        }
                    }
                }
            }
            

            MouseArea {
                id: trayMouseArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                
                onClicked: (mouse) => {
                    if (!modelData || !modelData.id) {
                        console.log("SystemTray: Invalid tray item clicked")
                        return
                    }
                    
                    console.log("Clicked tray item:", modelData.id, "button:", mouse.button)
                    
                    try {
                        if (mouse.button === Qt.LeftButton) {
                            // lose any open menu first
                            if (parent.parent.trayMenu && parent.parent.trayMenu.visible) {
                                parent.parent.trayMenu.hideMenu()
                            }
                            
                            if (!modelData.onlyMenu && typeof modelData.activate === 'function') {
                                console.log("Activating:", modelData.id)
                                modelData.activate()
                            }
                        } else if (mouse.button === Qt.MiddleButton) {
                            // Close any open menu first
                            if (parent.parent.trayMenu && parent.parent.trayMenu.visible) {
                                parent.parent.trayMenu.hideMenu()
                            }
                            
                            if (typeof modelData.secondaryActivate === 'function') {
                                modelData.secondaryActivate()
                            }
                        } else if (mouse.button === Qt.RightButton) {
                            // Hide tooltip first
                            trayTooltip.tooltipVisible = false
                            
                            // If menu is already visible, close it
                            if (parent.parent.trayMenu && parent.parent.trayMenu.visible) {
                                parent.parent.trayMenu.hideMenu()
                                return
                            }
                            
                            // Show menu with proper positioning
                            if (modelData.hasMenu && modelData.menu && parent.parent.trayMenu) {
                                console.log("Showing context menu for:", modelData.id)
                                
                                // Calculate menu position
                                const menuX = (width / 2) - (parent.parent.trayMenu.width / 2)
                                const menuY = height + 8  
                                
                                // Set the menu data and show it
                                parent.parent.trayMenu.menu = modelData.menu
                                parent.parent.trayMenu.showAt(parent, menuX, menuY)
                            } else {
                                console.log("No context menu available for:", modelData.id, 
                                          "hasMenu:", modelData.hasMenu, 
                                          "menu:", !!modelData.menu, 
                                          "trayMenu:", !!parent.parent.trayMenu)
                            }
                        }
                    } catch (error) {
                        console.log("SystemTray: Error handling click for", modelData.id, ":", error)
                    }
                }
                
                onEntered: {
                    trayTooltip.tooltipVisible = true
                    console.log("Hovered tray item:", modelData.id, "hasMenu:", modelData.hasMenu)
                }
                
                onExited: {
                    trayTooltip.tooltipVisible = false
                }
            }
            
            // Tooltip
            Rectangle {
                id: trayTooltip
                visible: tooltipVisible
                color: "#1a1a1a"
                border.color: "#333333"
                border.width: 1
                radius: 4
                width: tooltipText.width + 12
                height: tooltipText.height + 8
                
                property bool tooltipVisible: false
                
              
                anchors.bottom: parent.top
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottomMargin: 8
                
                Text {
                    id: tooltipText
                    anchors.centerIn: parent
                    text: modelData ? (modelData.tooltipTitle || modelData.name || modelData.id || "Tray Item") : ""
                    color: "#ffffff"
                    font.pixelSize: 11
                }
                
                
                opacity: tooltipVisible ? 1.0 : 0.0
                Behavior on opacity {
                    NumberAnimation {
                        duration: 200
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }
    }
}
