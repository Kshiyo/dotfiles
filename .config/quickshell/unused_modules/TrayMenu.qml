pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell

PopupWindow {
    id: trayMenu
    
    
    implicitWidth: 140  
    implicitHeight: Math.max(30, listView.contentHeight + 8) 
    visible: false
    color: "transparent"

    
    property QsMenuHandle menu
    property var anchorItem: null
    property real anchorX
    property real anchorY
    
    anchor.item: anchorItem ? anchorItem : null
    anchor.rect.x: anchorX
    anchor.rect.y: anchorY - 6
    
    function showAt(item, x, y) {
        if (!item) {
            console.warn("CustomTrayMenu: anchorItem is undefined, not showing menu.")
            return
        }
        anchorItem = item
        anchorX = x
        anchorY = y
        visible = true
        forceActiveFocus()
        Qt.callLater(() => trayMenu.anchor.updateAnchor())
    }
    
    function hideMenu() {
        visible = false
    }
    
    Item {
        anchors.fill: parent
        Keys.onEscapePressed: trayMenu.hideMenu()
    }
    
    QsMenuOpener {
        id: opener
        menu: trayMenu.menu
    }
    
    Rectangle {
        id: bg
        anchors.fill: parent
        color: "#1a1a1a"
        border.color: "#333333"
        border.width: 1
        radius: 12  
        z: 0
    }
    
    ListView {
        id: listView
        anchors.fill: parent
        anchors.margins: 4  
        spacing: 1 
        interactive: false
        enabled: trayMenu.visible
        clip: true
        
        model: ScriptModel {
            values: opener.children ? [...opener.children.values] : []
        }
        
        delegate: Rectangle {
            id: entry
            required property var modelData
            width: listView.width
            height: (modelData?.isSeparator) ? 6 : 26  
            color: "transparent"
            radius: 4  
            
            Rectangle {
                anchors.centerIn: parent
                width: parent.width - 16  
                height: 1
                color: "#333333"
                visible: modelData?.isSeparator ?? false
            }
            
            Rectangle {
                id: itemBg
                anchors.fill: parent
                color: mouseArea.containsMouse ? "#333333" : "transparent"
                radius: 4  
                visible: !(modelData?.isSeparator ?? false)
                
                property color hoverTextColor: mouseArea.containsMouse ? "#ffffff" : "#ffffff"
                
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 8   
                    anchors.rightMargin: 8  
                    spacing: 6  
                    
                    Text {
                        Layout.fillWidth: true
                        color: (modelData?.enabled ?? true) ? itemBg.hoverTextColor : "#666666"
                        text: modelData?.text ?? ""
                        font.pixelSize: 11  
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                    }
                    
                    Image {
                        Layout.preferredWidth: 14  
                        Layout.preferredHeight: 14  
                        source: modelData?.icon ?? ""
                        visible: (modelData?.icon ?? "") !== ""
                        fillMode: Image.PreserveAspectFit
                    }
                }
                
                MouseArea {
                    id: mouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    enabled: (modelData?.enabled ?? true) && !(modelData?.isSeparator ?? false) && trayMenu.visible
                    
                    onClicked: {
                        if (modelData && !modelData.isSeparator) {
                            modelData.triggered()
                            trayMenu.hideMenu()
                        }
                    }
                }
            }
        }
    }
}
