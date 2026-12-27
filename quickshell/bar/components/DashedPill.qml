import QtQuick
import QtQuick.Shapes

// Rounded pill that supports either solid fill or crisp dashed/dotted borders,
// matching GTK CSS `border: 1px dashed ...` and `border: 1px dotted ...`.
Item {
    id: root

    property color fillColor: "transparent"
    property color borderColor: "transparent"
    property real borderWidth: 1
    property real radius: 10
    // "solid", "dashed", "dotted", or "none"
    property string borderStyle: "none"

    readonly property bool hasStroke: borderStyle !== "none" && borderWidth > 0 && borderColor.a > 0

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.fillColor
        border.width: root.borderStyle === "solid" ? root.borderWidth : 0
        border.color: root.borderColor
        visible: root.fillColor.a > 0 || root.borderStyle === "solid"
    }

    Shape {
        anchors.fill: parent
        visible: root.hasStroke && root.borderStyle !== "solid"
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            id: pillPath
            fillColor: "transparent"
            strokeColor: root.borderColor
            strokeWidth: root.borderWidth
            strokeStyle: ShapePath.DashLine
            dashPattern: root.borderStyle === "dotted" ? [1.5, 2.5] : [4, 3]
            capStyle: root.borderStyle === "dotted" ? ShapePath.RoundCap : ShapePath.FlatCap

            readonly property real inset: root.borderWidth / 2
            readonly property real w: Math.max(0, root.width - root.borderWidth)
            readonly property real h: Math.max(0, root.height - root.borderWidth)
            readonly property real r: Math.min(root.radius, w / 2, h / 2)

            startX: pillPath.inset + pillPath.r
            startY: pillPath.inset

            PathLine { x: pillPath.inset + pillPath.w - pillPath.r; y: pillPath.inset }
            PathArc { x: pillPath.inset + pillPath.w; y: pillPath.inset + pillPath.r; radiusX: pillPath.r; radiusY: pillPath.r }
            PathLine { x: pillPath.inset + pillPath.w; y: pillPath.inset + pillPath.h - pillPath.r }
            PathArc { x: pillPath.inset + pillPath.w - pillPath.r; y: pillPath.inset + pillPath.h; radiusX: pillPath.r; radiusY: pillPath.r }
            PathLine { x: pillPath.inset + pillPath.r; y: pillPath.inset + pillPath.h }
            PathArc { x: pillPath.inset; y: pillPath.inset + pillPath.h - pillPath.r; radiusX: pillPath.r; radiusY: pillPath.r }
            PathLine { x: pillPath.inset; y: pillPath.inset + pillPath.r }
            PathArc { x: pillPath.inset + pillPath.r; y: pillPath.inset; radiusX: pillPath.r; radiusY: pillPath.r }
        }
    }
}
