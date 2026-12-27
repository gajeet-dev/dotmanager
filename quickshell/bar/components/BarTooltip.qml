import QtQuick
import Quickshell
import Quickshell.Wayland
import "../theme"

PopupWindow {
    id: root

    property var barWindow: null
    property Item targetItem: null
    property string text: ""
    property bool showing: false
    property bool monospace: false

    anchor.window: barWindow
    anchor.item: targetItem
    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom
    anchor.margins.top: 6
    anchor.adjustment: PopupAdjustment.SlideX | PopupAdjustment.FlipY

    visible: showing && text.length > 0 && targetItem !== null && barWindow !== null
    color: "transparent"
    implicitWidth: label.implicitWidth + 18
    implicitHeight: label.implicitHeight + 12

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: Theme.mantle
        border.width: 1
        border.color: Theme.surface1

        Text {
            id: label
            anchors.centerIn: parent
            text: root.text
            color: Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: root.monospace ? 13 : 14
            font.weight: Font.Medium
            font.features: Theme.fontFeatures
            textFormat: Text.PlainText
        }
    }
}
