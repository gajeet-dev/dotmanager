import QtQuick
import QtQuick.Layouts
import Quickshell
import "../theme"
import "../components"

Item {
    id: root

    required property var barWindow
    property bool altFormat: false

    implicitWidth: clockPill.width
    implicitHeight: 28
    Layout.alignment: Qt.AlignVCenter

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }

    function buildCalendar(d) {
        const months = ["January", "February", "March", "April", "May", "June",
                        "July", "August", "September", "October", "November", "December"];
        const year = d.getFullYear();
        const month = d.getMonth();
        const today = d.getDate();

        const title = `${months[month]} ${year}`;
        const pad = Math.max(0, Math.floor((20 - title.length) / 2));
        let out = " ".repeat(pad) + title + "\nMo Tu We Th Fr Sa Su\n";

        const firstDay = new Date(year, month, 1).getDay(); // 0=Sun..6=Sat
        const offset = (firstDay + 6) % 7; // Monday = 0
        const daysInMonth = new Date(year, month + 1, 0).getDate();

        let line = "   ".repeat(offset);
        for (let day = 1; day <= daysInMonth; day++) {
            const cell = day === today
                ? (day < 10 ? "*" + day : "" + day)
                : (day < 10 ? " " + day : "" + day);
            line += cell;
            const col = (offset + day - 1) % 7;
            if (col === 6 || day === daysInMonth) {
                out += line + (day === daysInMonth ? "" : "\n");
                line = "";
            } else {
                line += " ";
            }
        }
        return out;
    }

    Rectangle {
        id: clockPill
        anchors.verticalCenter: parent.verticalCenter
        width: clockText.implicitWidth + 12
        height: 28
        radius: Theme.pillRadius
        color: hoverArea.containsMouse ? Theme.surface2 : "transparent"

        Text {
            id: clockText
            anchors.centerIn: parent
            text: root.altFormat
                ? Qt.formatDateTime(clock.date, "' 'dd/MM/yyyy'  'hh:mm:ss ap")
                : Qt.formatDateTime(clock.date, "' 'ddd dd MMM'  'HH:mm:ss")
            color: Theme.peach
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
            onClicked: root.altFormat = !root.altFormat
        }
    }

    BarTooltip {
        barWindow: root.barWindow
        targetItem: clockPill
        text: root.buildCalendar(clock.date)
        showing: hoverArea.containsMouse
        monospace: true
    }
}
