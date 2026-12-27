import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import "../theme"
import "../components"

RowLayout {
    id: root

    required property var barWindow
    readonly property int persistentCount: 5

    spacing: 6
    Layout.alignment: Qt.AlignVCenter

    function findWorkspace(wsId) {
        const list = Hyprland.workspaces.values;
        for (let i = 0; i < list.length; i++) {
            if (list[i].id === wsId) return list[i];
        }
        return null;
    }

    function activateWorkspace(wsId) {
        const ws = findWorkspace(wsId);
        if (ws) {
            ws.activate();
            return;
        }
        if (Hyprland.usingLua) {
            Hyprland.dispatch(`hl.dsp.focus({ workspace = ${wsId} })`);
        } else {
            Hyprland.dispatch(`workspace ${wsId}`);
        }
    }

    function buildModel() {
        const items = [];
        const seen = {};

        // 1..5 persistent workspaces
        for (let i = 1; i <= persistentCount; i++) {
            const ws = findWorkspace(i);
            seen[i] = true;
            items.push({
                id: i,
                label: String(i),
                ws: ws,
                isPersistent: true,
                isSpecial: false
            });
        }

        // Additional active/occupied non-persistent workspaces (and visible special workspaces)
        const extras = [];
        const list = Hyprland.workspaces.values;
        for (let i = 0; i < list.length; i++) {
            const ws = list[i];
            if (seen[ws.id]) continue;
            const isSpecial = ws.id < 0 || ws.name.startsWith("special:");
            if (isSpecial) {
                // special-visible-only: show only if currently active/visible on a monitor
                if (!ws.active) continue;
            }
            extras.push({
                id: ws.id,
                label: isSpecial ? ws.name.replace(/^special:/, "") : ws.name,
                ws: ws,
                isPersistent: false,
                isSpecial: isSpecial
            });
        }

        extras.sort((a, b) => a.id - b.id);
        return items.concat(extras);
    }

    readonly property var workspaceItems: {
        // Bind to workspaces & toplevels models so any change triggers recomputation
        const _w = Hyprland.workspaces.values;
        const _t = Hyprland.toplevels.values;
        const _f = Hyprland.focusedWorkspace;
        return buildModel();
    }

    Repeater {
        model: root.workspaceItems

        delegate: Item {
            id: btn

            required property var modelData
            readonly property var ws: modelData.ws
            readonly property bool isActive: ws !== null && ws.focused
            readonly property bool isVisible: ws !== null && ws.active
            readonly property bool isUrgent: ws !== null && ws.urgent
            readonly property bool isFullscreen: ws !== null && ws.hasFullscreen
            readonly property bool isEmpty: ws === null || ws.toplevels.values.length === 0
            readonly property bool hovered: hoverArea.containsMouse

            implicitWidth: Math.max(24, wsLabel.implicitWidth + 10)
            implicitHeight: 27
            Layout.alignment: Qt.AlignVCenter

            readonly property color pillFill: {
                if (isUrgent) return Theme.red;
                if (isActive && isFullscreen) return Theme.yellow;
                if (isActive || isVisible) return Theme.teal;
                if (hovered) return Theme.surface0;
                return "transparent";
            }

            readonly property color pillText: {
                if (isUrgent || isActive || isVisible) return Theme.base;
                if (hovered) return Theme.overlay0;
                if (!isEmpty) return Theme.lavender;
                return Theme.overlay0;
            }

            readonly property color pillBorder: {
                if (isUrgent || isActive || isVisible) return "transparent";
                if (!isEmpty) return Theme.lavender;
                return Theme.overlay0;
            }

            readonly property string pillBorderStyle: {
                if (isUrgent || isActive || isVisible) return "none";
                if (!isEmpty) return "dashed";
                return "dotted";
            }

            DashedPill {
                anchors.fill: parent
                radius: Theme.pillRadius
                fillColor: btn.pillFill
                borderColor: btn.pillBorder
                borderStyle: btn.pillBorderStyle
                borderWidth: 1
            }

            Text {
                id: wsLabel
                anchors.centerIn: parent
                text: btn.modelData.label
                color: btn.pillText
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
                onClicked: root.activateWorkspace(btn.modelData.id)
                onWheel: wheel => {
                    const dir = wheel.angleDelta.y > 0 ? "e-1" : "e+1";
                    if (Hyprland.usingLua) {
                        Hyprland.dispatch(`hl.dsp.focus({ workspace = "${dir}" })`);
                    } else {
                        Hyprland.dispatch(`workspace ${dir}`);
                    }
                }
            }
        }
    }
}
