//@ pragma Env QT_LOGGING_RULES=qt.qpa.services=false

import Quickshell
import Quickshell.Io

ShellRoot {
    id: root

    property bool barsVisible: true

    Variants {
        model: Quickshell.screens

        BarWindow {
            barVisible: root.barsVisible
        }
    }

    IpcHandler {
        target: "bar"

        function toggle(): void {
            root.barsVisible = !root.barsVisible;
        }

        function showBar(): void {
            root.barsVisible = true;
        }

        function hideBar(): void {
            root.barsVisible = false;
        }
    }
}
