pragma Singleton
import QtQuick

QtObject {
    property color accent: "#6787ae"
    property color text: "#0A0D11"
    property color white: "#ffffee"
    property color black: "#1a1a1a"
    property color mixLow: ColorUtils.mix(accent, white, 0.2);
    property color mixMid: ColorUtils.mix(accent, white, 0.5);
    property color mixHigh: ColorUtils.mix(accent,white, 0.8);
    property color mixLowDark: ColorUtils.mix(accent, black, 0.2);
    property color mixMidDark: ColorUtils.mix(accent, black, 0.5);
    property color mixHighDark: ColorUtils.mix(accent, black, 0.8);

}
