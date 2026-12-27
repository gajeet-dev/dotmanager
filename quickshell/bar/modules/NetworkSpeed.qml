import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import "../theme"
import "../components"

Item {
    id: root

    required property var barWindow

    property string ifName: ""
    property bool connected: false
    property real rxRate: 0
    property real txRate: 0
    property real prevRx: -1
    property real prevTx: -1
    property double prevTime: 0
    property string tooltipDetail: "Disconnected"

    implicitWidth: pill.width
    implicitHeight: 28
    Layout.alignment: Qt.AlignVCenter

    function formatSpeed(bytesPerSec) {
        if (bytesPerSec < 1024) return bytesPerSec.toFixed(1) + "B/s";
        if (bytesPerSec < 1024 * 1024) return (bytesPerSec / 1024).toFixed(1) + "K/s";
        if (bytesPerSec < 1024 * 1024 * 1024) return (bytesPerSec / (1024 * 1024)).toFixed(1) + "M/s";
        return (bytesPerSec / (1024 * 1024 * 1024)).toFixed(1) + "G/s";
    }

    FileView {
        id: netDevView
        path: "/proc/net/dev"
        blockLoading: false
        onLoaded: {
            const lines = text().split("\n");
            let bestIf = "";
            let bestRx = 0;
            let bestTx = 0;
            for (let i = 2; i < lines.length; i++) {
                const line = lines[i].trim();
                if (!line || line.indexOf(":") === -1) continue;
                const parts = line.split(":");
                const iface = parts[0].trim();
                if (iface === "lo") continue;
                const nums = parts[1].trim().split(/\s+/);
                if (nums.length < 10) continue;
                const rx = Number(nums[0]);
                const tx = Number(nums[8]);
                if (!bestIf || (iface === root.ifName) || (rx + tx > bestRx + bestTx && !root.ifName)) {
                    bestIf = iface;
                    bestRx = rx;
                    bestTx = tx;
                    if (iface === root.ifName) break;
                }
            }
            const now = Date.now() / 1000.0;
            if (root.prevTime > 0 && root.prevRx >= 0 && bestIf) {
                const dt = Math.max(0.2, now - root.prevTime);
                root.rxRate = Math.max(0, (bestRx - root.prevRx) / dt);
                root.txRate = Math.max(0, (bestTx - root.prevTx) / dt);
            }
            root.prevRx = bestRx;
            root.prevTx = bestTx;
            root.prevTime = now;
        }
    }

    // Check active default route / IP / Wi-Fi SSID every 3 seconds
    Process {
        id: netInfoProc
        command: [
            "sh", "-c",
            "iface=$(ip route show default 2>/dev/null | awk 'NR==1{print $5}'); " +
            "if [ -z \"$iface\" ]; then echo 'DOWN'; exit 0; fi; " +
            "ip4=$(ip -4 -o addr show dev \"$iface\" 2>/dev/null | awk 'NR==1{print $4}'); " +
            "ssid=$(iwgetid -r \"$iface\" 2>/dev/null || true); " +
            "echo \"UP|$iface|$ip4|$ssid\""
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                const out = text.trim();
                if (out.startsWith("UP|")) {
                    const parts = out.split("|");
                    root.connected = true;
                    root.ifName = parts[1] || "";
                    const ip = parts[2] || "";
                    const ssid = parts[3] || "";
                    root.tooltipDetail = ssid ? `${ssid} (${root.ifName}) · ${ip}` : `${root.ifName} · ${ip}`;
                } else {
                    root.connected = false;
                    root.ifName = "";
                    root.tooltipDetail = "󰌙 Disconnected";
                }
            }
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: netDevView.reload()
    }

    Timer {
        interval: 3000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: netInfoProc.running = true
    }

    Rectangle {
        id: pill
        anchors.verticalCenter: parent.verticalCenter
        width: netText.implicitWidth + 12
        height: 28
        radius: Theme.pillRadius
        color: root.connected ? "transparent" : Theme.surface0

        Text {
            id: netText
            anchors.centerIn: parent
            text: root.connected
                ? `  ${root.formatSpeed(root.rxRate)}   ${root.formatSpeed(root.txRate)}`
                : "󰌙"
            color: root.connected ? Theme.pink : Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontPixelSize
            font.weight: Font.Bold
            font.features: Theme.fontFeatures
        }

        MouseArea {
            id: hoverArea
            anchors.fill: parent
            hoverEnabled: true
        }
    }

    BarTooltip {
        barWindow: root.barWindow
        targetItem: pill
        text: root.tooltipDetail
        showing: hoverArea.containsMouse
    }
}
