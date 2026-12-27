import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../theme"
import "../components"

RowLayout {
    id: root

    required property var barWindow
    readonly property string homeDir: Quickshell.env("HOME")

    property bool memAltPct: false
    property real memUsedGiB: 0
    property real memTotalGiB: 0
    property int memPct: 0

    property int diskPct: 0
    property string diskUsedStr: "0G"
    property string diskTotalStr: "0G"

    FileView {
        id: meminfoView
        path: "/proc/meminfo"
        blockLoading: false
        onLoaded: {
            let totalKb = 0;
            let availKb = 0;
            const lines = text().split("\n");
            for (let i = 0; i < lines.length; i++) {
                if (lines[i].startsWith("MemTotal:")) {
                    totalKb = parseInt(lines[i].replace(/\D+/g, ""), 10) || 0;
                } else if (lines[i].startsWith("MemAvailable:")) {
                    availKb = parseInt(lines[i].replace(/\D+/g, ""), 10) || 0;
                }
            }
            if (totalKb > 0) {
                const usedKb = Math.max(0, totalKb - availKb);
                root.memTotalGiB = totalKb / (1024 * 1024);
                root.memUsedGiB = usedKb / (1024 * 1024);
                root.memPct = Math.round((usedKb / totalKb) * 100);
            }
        }
    }

    Process {
        id: diskProc
        command: ["df", "-B1", "/"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.trim().split("\n");
                if (lines.length < 2) return;
                const cols = lines[1].trim().split(/\s+/);
                if (cols.length < 5) return;
                const total = Number(cols[1]) || 1;
                const used = Number(cols[2]) || 0;
                root.diskPct = Math.round((used / total) * 100);
                root.diskUsedStr = (used / (1024 * 1024 * 1024)).toFixed(1) + "G";
                root.diskTotalStr = (total / (1024 * 1024 * 1024)).toFixed(1) + "G";
            }
        }
    }

    Timer {
        interval: 10000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            meminfoView.reload();
            diskProc.running = true;
        }
    }

    spacing: 4
    Layout.alignment: Qt.AlignVCenter

    // Memory
    Rectangle {
        id: memPill
        implicitWidth: memLabel.implicitWidth + 12
        implicitHeight: 28
        radius: Theme.pillRadius
        color: memHover.containsMouse ? Theme.surface2 : "transparent"

        Text {
            id: memLabel
            anchors.centerIn: parent
            text: root.memAltPct ? `󰾆 ${root.memPct}%` : `󰾆 ${root.memUsedGiB.toFixed(1)}G`
            color: Theme.teal
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontPixelSize
            font.weight: Font.Bold
            font.features: Theme.fontFeatures
        }

        MouseArea {
            id: memHover
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: Qt.PointingHandCursor
            onClicked: mouse => {
                if (mouse.button === Qt.LeftButton) {
                    root.memAltPct = !root.memAltPct;
                } else if (mouse.button === Qt.RightButton) {
                    Quickshell.execDetached(["kitty", "--title", "btop", "sh", "-c", "btop"]);
                }
            }
        }

        BarTooltip {
            barWindow: root.barWindow
            targetItem: memPill
            text: `${root.memUsedGiB.toFixed(1)}GB/${root.memTotalGiB.toFixed(1)}G`
            showing: memHover.containsMouse
        }
    }

    // Disk
    Rectangle {
        id: diskPill
        implicitWidth: diskLabel.implicitWidth + 12
        implicitHeight: 28
        radius: Theme.pillRadius
        color: diskHover.containsMouse ? Theme.surface2 : "transparent"

        Text {
            id: diskLabel
            anchors.centerIn: parent
            text: `󰋊 ${root.diskPct}%`
            color: Theme.teal
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontPixelSize
            font.weight: Font.Bold
            font.features: Theme.fontFeatures
        }

        MouseArea {
            id: diskHover
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: Quickshell.execDetached(["baobab", root.homeDir])
        }

        BarTooltip {
            barWindow: root.barWindow
            targetItem: diskPill
            text: `${root.diskUsedStr} used out of ${root.diskTotalStr} on / (${root.diskPct}%)`
            showing: diskHover.containsMouse
        }
    }
}
