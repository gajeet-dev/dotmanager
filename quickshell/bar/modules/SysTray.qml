import QtQuick
import QtQuick.Layouts
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import "../theme"
import "../components"

RowLayout {
    id: root

    required property var barWindow

    spacing: 8
    Layout.alignment: Qt.AlignVCenter
    visible: SystemTray.items.values.length > 0

    Repeater {
        model: SystemTray.items

        delegate: Item {
            id: trayDelegate

            required property var modelData
            implicitWidth: 20
            implicitHeight: 24
            Layout.alignment: Qt.AlignVCenter

            IconImage {
                anchors.centerIn: parent
                source: trayDelegate.modelData.icon
                implicitSize: 16
            }

            MouseArea {
                id: mouseArea
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor

                onClicked: mouse => {
                    if (mouse.button === Qt.LeftButton) {
                        if (trayDelegate.modelData.onlyMenu && trayDelegate.modelData.hasMenu) {
                            trayMenu.openFor(trayDelegate, trayDelegate.modelData.menu);
                        } else {
                            trayMenu.closeAll();
                            trayDelegate.modelData.activate();
                        }
                    } else if (mouse.button === Qt.MiddleButton) {
                        trayMenu.closeAll();
                        trayDelegate.modelData.secondaryActivate();
                    } else if (mouse.button === Qt.RightButton && trayDelegate.modelData.hasMenu) {
                        trayMenu.openFor(trayDelegate, trayDelegate.modelData.menu);
                    }
                }
            }

            BarTooltip {
                barWindow: root.barWindow
                targetItem: trayDelegate
                text: trayDelegate.modelData.tooltipTitle || trayDelegate.modelData.title || trayDelegate.modelData.id
                showing: mouseArea.containsMouse && !trayMenu.visible
            }
        }
    }

    TrayMenu {
        id: trayMenu
        barWindow: root.barWindow
    }
}
