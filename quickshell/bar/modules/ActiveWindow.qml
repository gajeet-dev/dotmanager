import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import "../theme"

Item {
    id: root

    required property var barWindow
    readonly property int maxLength: 45

    readonly property var activeTop: Hyprland.activeToplevel
    readonly property bool onThisMonitor: activeTop !== null && activeTop.monitor !== null && root.barWindow.screen !== null && activeTop.monitor.name === root.barWindow.screen.name

    readonly property string rawTitle: {
        if (!activeTop) return "";
        if (!onThisMonitor) return "(inactive)";
        return activeTop.title ?? "";
    }

    readonly property string displayTitle: rawTitle.length > maxLength
        ? rawTitle.slice(0, maxLength - 1) + "…"
        : rawTitle

    implicitWidth: titleText.implicitWidth + 12
    implicitHeight: 28
    Layout.alignment: Qt.AlignVCenter
    visible: displayTitle.length > 0

    Text {
        id: titleText
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.leftMargin: 6
        text: root.displayTitle
        color: Theme.mauve
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontPixelSize
        font.weight: Font.Bold
        font.features: Theme.fontFeatures
        elide: Text.ElideRight
        width: Math.min(implicitWidth, root.width - 12)
    }
}
