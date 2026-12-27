import QtQuick
import QtQuick.Layouts
import Quickshell.Wayland
import "../theme"
import "../components"

Item {
    id: root

    required property var barWindow
    property bool inhibited: false

    implicitWidth: pill.width
    implicitHeight: 28
    Layout.alignment: Qt.AlignVCenter

    IdleInhibitor {
        window: root.barWindow
        enabled: root.inhibited
    }

    Rectangle {
        id: pill
        anchors.verticalCenter: parent.verticalCenter
        width: iconText.implicitWidth + 12
        height: 28
        radius: Theme.pillRadius
        color: hoverArea.containsMouse ? Theme.surface2 : "transparent"

        Text {
            id: iconText
            anchors.centerIn: parent
            text: root.inhibited ? " " : " "
            color: Theme.sky
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontPixelSize
            font.weight: Font.Bold
            font.features: Theme.fontFeatures
        }

        MouseArea {
            id: hoverArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.inhibited = !root.inhibited
        }
    }

    BarTooltip {
        barWindow: root.barWindow
        targetItem: pill
        text: root.inhibited ? "Idle inhibitor: active" : "Idle inhibitor: inactive"
        showing: hoverArea.containsMouse
    }
}
