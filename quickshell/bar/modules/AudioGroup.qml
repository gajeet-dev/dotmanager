import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import "../theme"
import "../components"

RowLayout {
    id: root

    required property var barWindow

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    readonly property string homeDir: Quickshell.env("HOME")

    property string sinkActivePort: ""
    property string sinkFormFactor: ""
    property string sinkIconName: ""
    property string sinkBus: ""

    onSinkChanged: sinkMetaProc.running = true
    Component.onCompleted: sinkMetaProc.running = true

    // React instantly to sink/port changes (e.g. plugging in 3.5mm earphones or Bluetooth)
    Process {
        id: pulseSubscribeProc
        command: ["pactl", "subscribe"]
        running: true
        stdout: SplitParser {
            onRead: line => {
                if (line.includes("sink") || line.includes("card") || line.includes("server")) {
                    sinkMetaProc.running = true;
                }
            }
        }
    }

    Process {
        id: sinkMetaProc
        command: [
            "sh", "-c",
            "def=$(pactl get-default-sink 2>/dev/null); " +
            "pactl list sinks 2>/dev/null | awk -v target=\"$def\" '" +
            "/^Sink #/ { if (in_block) exit; name=\"\"; port=\"\"; ff=\"\"; icon=\"\"; bus=\"\" } " +
            "/^[[:space:]]*Name:/ { name=$2; in_block=(name == target) } " +
            "in_block && /^[[:space:]]*Active Port:/ { sub(/^[[:space:]]*Active Port:[[:space:]]*/, \"\"); port=$0 } " +
            "in_block && /device\\.form-factor = / { val=$0; sub(/^[^\"]*\"/, \"\", val); sub(/\".*$/, \"\", val); ff=val } " +
            "in_block && /device\\.icon-name = / { val=$0; sub(/^[^\"]*\"/, \"\", val); sub(/\".*$/, \"\", val); icon=val } " +
            "in_block && /device\\.bus = / { val=$0; sub(/^[^\"]*\"/, \"\", val); sub(/\".*$/, \"\", val); bus=val } " +
            "END { print port \"|\" ff \"|\" icon \"|\" bus }'"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                const parts = text.trim().split("|");
                root.sinkActivePort = parts[0] || "";
                root.sinkFormFactor = parts[1] || "";
                root.sinkIconName = parts[2] || "";
                root.sinkBus = parts[3] || "";
            }
        }
    }

    readonly property var inStreams: {
        const nodes = Pipewire.nodes.values;
        const list = [];
        for (let i = 0; i < nodes.length; i++) {
            const n = nodes[i];
            if (n && n.isStream && (n.type & PwNodeType.AudioInStream) === PwNodeType.AudioInStream) {
                list.push(n);
            }
        }
        return list;
    }

    PwObjectTracker {
        objects: [root.sink, root.source].concat(root.inStreams)
    }

    readonly property bool sinkMuted: root.sink?.audio?.muted ?? false
    readonly property int sinkVol: Math.round((root.sink?.audio?.volume ?? 0) * 100)
    readonly property bool sourceMuted: root.source?.audio?.muted ?? false
    readonly property int sourceVol: Math.round((root.source?.audio?.volume ?? 0) * 100)

    readonly property string sinkPropsText: [
        root.sinkActivePort,
        root.sinkFormFactor,
        root.sinkIconName,
        root.sinkBus,
        root.sink?.properties?.["device.form-factor"] ?? "",
        root.sink?.properties?.["device.icon-name"] ?? "",
        root.sink?.properties?.["device.bus"] ?? "",
        root.sink?.description ?? "",
        root.sink?.name ?? ""
    ].join(" ").toLowerCase()

    readonly property bool isBluetooth: root.sinkBus === "bluetooth"
        || (root.sink?.properties?.["device.bus"] ?? "").toLowerCase() === "bluetooth"
        || root.sinkPropsText.includes("bluez")

    readonly property string sinkIcon: {
        const info = root.sinkPropsText;
        if (info.includes("hands-free") || info.includes("handsfree") || info.includes("headphone")) {
            return "";
        }
        if (info.includes("headset")) {
            return "";
        }
        const icons = ["", "", "󰕾", " "];
        const idx = Math.min(icons.length - 1, Math.floor(Math.max(0, Math.min(100, sinkVol)) * icons.length / 101));
        return icons[idx];
    }

    // Detect active audio-in recording streams (Waybar privacy module equivalent)
    readonly property var recordingApps: {
        const names = [];
        for (let i = 0; i < root.inStreams.length; i++) {
            const n = root.inStreams[i];
            if (n.properties?.["stream.monitor"] === "true") continue;
            const label = n.properties?.["application.name"] || n.description || n.name;
            if (label && !names.includes(label)) names.push(label);
        }
        return names;
    }

    spacing: 4
    Layout.alignment: Qt.AlignVCenter

    // Speaker (pulseaudio)
    Rectangle {
        id: sinkPill
        implicitWidth: sinkLabel.implicitWidth + 12
        implicitHeight: 28
        radius: Theme.pillRadius
        color: (!root.sinkMuted && sinkHover.containsMouse) ? Theme.surface2 : "transparent"

        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            visible: root.sinkMuted
            gradient: Gradient {
                GradientStop { position: 0.0; color: Theme.muteBgTop }
                GradientStop { position: 1.0; color: Theme.muteBgBottom }
            }
        }

        Text {
            id: sinkLabel
            anchors.centerIn: parent
            text: {
                if (root.sinkMuted) return "󰖁 Mute";
                return root.isBluetooth ? `${root.sinkIcon} 󰂰 ${root.sinkVol}%` : `${root.sinkIcon} ${root.sinkVol}%`;
            }
            color: root.sinkMuted ? Theme.red : (root.isBluetooth ? Theme.pink : Theme.sky)
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontPixelSize
            font.weight: Font.Bold
            font.features: Theme.fontFeatures
        }

        MouseArea {
            id: sinkHover
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: Qt.PointingHandCursor
            onClicked: mouse => {
                if (mouse.button === Qt.LeftButton) {
                    Quickshell.execDetached([root.homeDir + "/.scripts/Volume.sh", "--toggle"]);
                } else if (mouse.button === Qt.RightButton) {
                    Quickshell.execDetached(["pavucontrol", "-t", "3"]);
                }
            }
            onWheel: wheel => {
                const flag = wheel.angleDelta.y > 0 ? "--inc" : "--dec";
                Quickshell.execDetached([root.homeDir + "/.scripts/Volume.sh", flag]);
            }
        }

        BarTooltip {
            barWindow: root.barWindow
            targetItem: sinkPill
            text: `${root.sinkIcon} ${root.sink?.description || "Audio"} | ${root.sinkVol}%`
            showing: sinkHover.containsMouse
        }
    }

    // Microphone (pulseaudio#microphone)
    Rectangle {
        id: micPill
        implicitWidth: micLabel.implicitWidth + 12
        implicitHeight: 28
        radius: Theme.pillRadius
        color: (!root.sourceMuted && micHover.containsMouse) ? Theme.surface2 : "transparent"

        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            visible: root.sourceMuted
            gradient: Gradient {
                GradientStop { position: 0.0; color: Theme.muteBgTop }
                GradientStop { position: 1.0; color: Theme.muteBgBottom }
            }
        }

        Text {
            id: micLabel
            anchors.centerIn: parent
            text: root.sourceMuted ? " Mute" : ` ${root.sourceVol}%`
            color: root.sourceMuted ? Theme.red : Theme.sky
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontPixelSize
            font.weight: Font.Bold
            font.features: Theme.fontFeatures
        }

        MouseArea {
            id: micHover
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: Qt.PointingHandCursor
            onClicked: mouse => {
                if (mouse.button === Qt.LeftButton) {
                    Quickshell.execDetached([root.homeDir + "/.scripts/Volume.sh", "--toggle-mic"]);
                } else if (mouse.button === Qt.RightButton) {
                    Quickshell.execDetached(["pavucontrol", "-t", "4"]);
                }
            }
            onWheel: wheel => {
                const flag = wheel.angleDelta.y > 0 ? "--mic-inc" : "--mic-dec";
                Quickshell.execDetached([root.homeDir + "/.scripts/Volume.sh", flag]);
            }
        }

        BarTooltip {
            barWindow: root.barWindow
            targetItem: micPill
            text: `${root.source?.description || "Microphone"} | ${root.sourceVol}%`
            showing: micHover.containsMouse
        }
    }

    // Privacy (audio-in)
    Rectangle {
        id: privacyPill
        visible: root.recordingApps.length > 0
        implicitWidth: privacyIcon.implicitWidth + 12
        implicitHeight: 24
        radius: Theme.pillRadius
        color: Theme.peach

        Text {
            id: privacyIcon
            anchors.centerIn: parent
            text: ""
            color: Theme.base
            font.family: Theme.fontFamily
            font.pixelSize: 15
            font.weight: Font.Bold
            font.features: Theme.fontFeatures
        }

        MouseArea {
            id: privacyHover
            anchors.fill: parent
            hoverEnabled: true
        }

        BarTooltip {
            barWindow: root.barWindow
            targetItem: privacyPill
            text: "Mic in use: " + root.recordingApps.join(", ")
            showing: privacyHover.containsMouse
        }
    }
}
