import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import "theme"
import "modules"

PanelWindow {
    id: barWin

    required property var modelData
    property bool barVisible: true

    screen: modelData
    visible: barVisible

    anchors {
        top: true
        left: true
        right: true
    }

    margins {
        top: Theme.barMarginTop
        left: Theme.barMarginSide
        right: Theme.barMarginSide
    }

    implicitHeight: Theme.barHeight
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "quickshell-bar"
    color: "transparent"

    // 135-degree gradient background matching waybar style.css .mainbar
    Item {
        anchors.fill: parent

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                id: barBgPath
                strokeWidth: 0
                strokeColor: "transparent"

                fillGradient: LinearGradient {
                    x1: 0
                    y1: 0
                    x2: barWin.width
                    y2: barWin.height
                    GradientStop { position: 0.20; color: Theme.mainbarBg1 }
                    GradientStop { position: 0.50; color: Theme.mainbarBg2 }
                    GradientStop { position: 1.00; color: Theme.mainbarBg3 }
                }

                readonly property real w: barWin.width
                readonly property real h: barWin.height
                readonly property real r: Math.min(Theme.barRadius, w / 2, h / 2)

                startX: barBgPath.r
                startY: 0
                PathLine { x: barBgPath.w - barBgPath.r; y: 0 }
                PathArc { x: barBgPath.w; y: barBgPath.r; radiusX: barBgPath.r; radiusY: barBgPath.r }
                PathLine { x: barBgPath.w; y: barBgPath.h - barBgPath.r }
                PathArc { x: barBgPath.w - barBgPath.r; y: barBgPath.h; radiusX: barBgPath.r; radiusY: barBgPath.r }
                PathLine { x: barBgPath.r; y: barBgPath.h }
                PathArc { x: 0; y: barBgPath.h - barBgPath.r; radiusX: barBgPath.r; radiusY: barBgPath.r }
                PathLine { x: 0; y: barBgPath.r }
                PathArc { x: barBgPath.r; y: 0; radiusX: barBgPath.r; radiusY: barBgPath.r }
            }
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 10
            spacing: 8

            // modules-left
            RowLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: 8

                Workspaces {
                    barWindow: barWin
                }

                Text {
                    text: "|"
                    color: Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontPixelSize
                    font.weight: Font.Bold
                    font.features: Theme.fontFeatures
                    Layout.alignment: Qt.AlignVCenter
                }

                ActiveWindow {
                    barWindow: barWin
                    Layout.fillWidth: true
                }
            }

            // modules-right
            RowLayout {
                Layout.alignment: Qt.AlignVCenter | Qt.AlignRight
                spacing: 8

                NetworkSpeed {
                    barWindow: barWin
                }

                SysTray {
                    barWindow: barWin
                }

                AudioGroup {
                    barWindow: barWin
                }

                PowerGroup {
                    barWindow: barWin
                }

                MotherboardGroup {
                    barWindow: barWin
                }

                ClockModule {
                    barWindow: barWin
                }

                IdleInhibitorModule {
                    barWindow: barWin
                }
            }
        }
    }
}
