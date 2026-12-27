pragma Singleton
import QtQuick

QtObject {
    // Gruvbox Dark palette (matches dotfiles/waybar/.config/waybar/colors/current.css)
    readonly property color mainbarBg1: "#282828"
    readonly property color mainbarBg2: "#222425"
    readonly property color mainbarBg3: "#1d2021"

    readonly property color base: "#282828"
    readonly property color mantle: "#1d2021"
    readonly property color crust: "#1d2021"

    readonly property color text: "#ebdbb2"
    readonly property color subtext0: "#bdae93"
    readonly property color subtext1: "#d5c4a1"

    readonly property color surface0: "#3c3836"
    readonly property color surface1: "#504945"
    readonly property color surface2: "#665c54"

    readonly property color overlay0: "#7c6f64"
    readonly property color overlay1: "#928374"
    readonly property color overlay2: "#a89984"

    readonly property color blue: "#83a598"
    readonly property color lavender: "#d3869b"
    readonly property color sapphire: "#458588"
    readonly property color sky: "#8ec07c"
    readonly property color teal: "#8ec07c"
    readonly property color green: "#b8bb26"
    readonly property color yellow: "#fabd2f"
    readonly property color peach: "#fe8019"
    readonly property color maroon: "#cc241d"
    readonly property color red: "#fb4934"
    readonly property color mauve: "#d79921"
    readonly property color pink: "#d3869b"
    readonly property color flamingo: "#fe8019"
    readonly property color rosewater: "#d65d0e"

    // Muted red gradient colors matching style.css
    readonly property color muteBgTop: Qt.rgba(180 / 255, 40 / 255, 60 / 255, 0.5)
    readonly property color muteBgBottom: Qt.rgba(150 / 255, 20 / 255, 40 / 255, 0.9)

    // Typography & geometry matching waybar config.jsonc + style.css
    readonly property string fontFamily: "CaskaydiaCove Nerd Font"
    readonly property int fontPixelSize: 17
    readonly property var fontFeatures: ({
        "zero": 1,
        "ss01": 1,
        "ss02": 1,
        "ss03": 1,
        "ss04": 1,
        "ss05": 1,
        "cv31": 1
    })
    readonly property int barHeight: 36
    readonly property int barRadius: 12
    readonly property int pillRadius: 10
    readonly property int barMarginTop: 5
    readonly property int barMarginSide: 5
}
