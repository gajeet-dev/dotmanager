import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import "../theme"
import "../components"

RowLayout {
    id: root

    required property var barWindow
    property bool showTimeAlt: false

    readonly property var bat: UPower.displayDevice
    readonly property bool hasBattery: bat !== null && bat.isLaptopBattery && bat.ready
    readonly property int batPct: hasBattery ? Math.round(bat.percentage * 100) : 0
    readonly property bool charging: hasBattery && bat.state === UPowerDeviceState.Charging
    readonly property bool plugged: hasBattery && (bat.state === UPowerDeviceState.FullyCharged || bat.state === UPowerDeviceState.PendingCharge)
    readonly property bool critical: hasBattery && !charging && batPct <= 15

    readonly property string batIcon: {
        const icons = ["󰂎", "󰁺", "󰁻", "󰁼", "󰁽", "󰁾", "󰁿", "󰂀", "󰂁", "󰂂", "󰁹"];
        const idx = Math.min(icons.length - 1, Math.floor(Math.max(0, Math.min(100, batPct)) * icons.length / 101));
        return icons[idx];
    }

    function formatSecs(secs) {
        if (!secs || secs <= 0) return "";
        const h = Math.floor(secs / 3600);
        const m = Math.floor((secs % 3600) / 60);
        return `${h}h ${m}min`;
    }

    readonly property string batText: {
        if (!hasBattery) return "";
        if (showTimeAlt) {
            const t = charging ? formatSecs(bat.timeToFull) : formatSecs(bat.timeToEmpty);
            if (t) return `${batIcon} ${t}`;
        }
        if (charging) return ` ${batPct}%`;
        if (plugged) return `󱘖 ${batPct}%`;
        if (batPct >= 100) return `${batIcon} Full`;
        return `${batIcon} ${batPct}%`;
    }

    readonly property string profileName: {
        switch (PowerProfiles.profile) {
            case PowerProfile.Performance: return "performance";
            case PowerProfile.PowerSaver: return "power-saver";
            default: return "balanced";
        }
    }

    readonly property string profileIcon: {
        switch (PowerProfiles.profile) {
            case PowerProfile.Performance: return "";
            case PowerProfile.PowerSaver: return " ";
            default: return " ";
        }
    }

    readonly property color profileColor: {
        switch (PowerProfiles.profile) {
            case PowerProfile.Performance: return Theme.sky;
            case PowerProfile.PowerSaver: return Theme.green;
            default: return Theme.subtext0;
        }
    }

    spacing: 4
    Layout.alignment: Qt.AlignVCenter

    // Battery (shown only on laptop with battery, matching Waybar)
    Rectangle {
        id: batPill
        visible: root.hasBattery
        implicitWidth: batLabel.implicitWidth + 12
        implicitHeight: 28
        radius: Theme.pillRadius
        color: {
            if (root.critical) return blinkFlag ? Theme.red : "transparent";
            return batHover.containsMouse ? Theme.surface2 : "transparent";
        }

        property bool blinkFlag: true
        Timer {
            interval: 500
            running: root.critical
            repeat: true
            onTriggered: batPill.blinkFlag = !batPill.blinkFlag
        }

        Text {
            id: batLabel
            anchors.centerIn: parent
            text: root.batText
            color: root.critical ? (batPill.blinkFlag ? Theme.text : Theme.surface0) : Theme.lavender
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontPixelSize
            font.weight: Font.Bold
            font.features: Theme.fontFeatures
        }

        MouseArea {
            id: batHover
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.showTimeAlt = !root.showTimeAlt
        }

        BarTooltip {
            barWindow: root.barWindow
            targetItem: batPill
            text: {
                const secs = root.charging ? root.bat.timeToFull : root.bat.timeToEmpty;
                const t = root.formatSecs(secs) || (root.plugged ? "Plugged" : `${root.batPct}%`);
                const rate = root.bat ? root.bat.changeRate.toFixed(1) : "0.0";
                return `${t} ${rate}w`;
            }
            showing: batHover.containsMouse
        }
    }

    // Power Profiles Daemon
    Rectangle {
        id: ppdPill
        implicitWidth: ppdLabel.implicitWidth + 12
        implicitHeight: 28
        radius: Theme.pillRadius
        color: ppdHover.containsMouse ? Theme.surface2 : "transparent"

        Text {
            id: ppdLabel
            anchors.centerIn: parent
            text: root.profileIcon
            color: root.profileColor
            font.family: Theme.fontFamily
            font.pixelSize: 20
            font.weight: Font.Bold
            font.features: Theme.fontFeatures
        }

        MouseArea {
            id: ppdHover
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (PowerProfiles.profile === PowerProfile.PowerSaver) {
                    PowerProfiles.profile = PowerProfile.Balanced;
                } else if (PowerProfiles.profile === PowerProfile.Balanced) {
                    PowerProfiles.profile = PowerProfiles.hasPerformanceProfile ? PowerProfile.Performance : PowerProfile.PowerSaver;
                } else {
                    PowerProfiles.profile = PowerProfile.PowerSaver;
                }
            }
        }

        BarTooltip {
            barWindow: root.barWindow
            targetItem: ppdPill
            text: `Power profile: ${root.profileName}`
            showing: ppdHover.containsMouse
        }
    }
}
