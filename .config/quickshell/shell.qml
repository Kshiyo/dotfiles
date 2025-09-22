import "./modules/common/"
import "./modules/notificationPopup/"
import "./modules/sidebarRight/"
import "./modules/"
import "./services/"
import QtQuick
import QtQuick.Window
import Quickshell
import Quickshell


ShellRoot {
    property bool enableNotificationPopup: true
    property bool enableSidebarRight: true
    property bool enablePlayerWidget: true
    property bool enableWeatherWidget: true 

    Component.onCompleted: {
        ConflictKiller.load()   
    }


    LazyLoader { active: enableNotificationPopup; component: NotificationPopup {} }
    LazyLoader { active: enableSidebarRight; component: SidebarRight {} }
    LazyLoader { active: enablePlayerWidget; component: PlayerWidget {} }
    //LazyLoader { active: enablePlayerWidget; component: PlayerWidget2 {} }
    LazyLoader { active: enableWeatherWidget; component: WeatherPanel {} }


 }

