import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import "../theme"

PanelWindow {
    id: root

    property var barWindow: null
    property Item anchorItem: null
    property var rootMenuHandle: null
    property var menuLevels: []

    screen: barWindow ? barWindow.screen : null
    visible: menuLevels.length > 0

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    WlrLayershell.namespace: "quickshell-tray-menu"
    color: "transparent"

    function openFor(targetItem, handle) {
        if (visible && anchorItem === targetItem && rootMenuHandle === handle) {
            closeAll();
            return;
        }
        if (!targetItem || !handle) return;

        anchorItem = targetItem;
        rootMenuHandle = handle;
        const pt = targetItem.mapToItem(null, 0, targetItem.height);
        menuLevels = [{
            handle: handle,
            anchorX: Theme.barMarginSide + pt.x,
            anchorY: Theme.barMarginTop + Theme.barHeight + 6,
            parentCardX: 0,
            parentCardWidth: 0,
            activeEntry: null
        }];
    }

    function openSubmenu(levelIndex, rowItem, parentCardX, parentCardWidth, entry) {
        if (levelIndex < 0 || levelIndex >= menuLevels.length) return;
        const currentNext = levelIndex + 1 < menuLevels.length ? menuLevels[levelIndex + 1].handle : null;
        if (currentNext === entry) return;

        const pt = rowItem.mapToItem(keyCatcher, 0, 0);
        const nextLevels = menuLevels.slice(0, levelIndex + 1);
        nextLevels[levelIndex] = Object.assign({}, nextLevels[levelIndex], { activeEntry: entry });
        nextLevels.push({
            handle: entry,
            anchorX: parentCardX + parentCardWidth + 2,
            anchorY: pt.y - 5,
            parentCardX: parentCardX,
            parentCardWidth: parentCardWidth,
            activeEntry: null
        });
        menuLevels = nextLevels;
    }

    function trimAfter(levelIndex) {
        if (menuLevels.length <= levelIndex + 1) return;
        const nextLevels = menuLevels.slice(0, levelIndex + 1);
        nextLevels[levelIndex] = Object.assign({}, nextLevels[levelIndex], { activeEntry: null });
        menuLevels = nextLevels;
    }

    function closeAll() {
        menuLevels = [];
        anchorItem = null;
        rootMenuHandle = null;
    }

    Item {
        id: keyCatcher
        anchors.fill: parent
        focus: root.visible
        Keys.onEscapePressed: root.closeAll()

        // Full-screen backdrop catches clicks outside any open menu card
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onPressed: root.closeAll()
        }

        Repeater {
            model: root.menuLevels

            delegate: Rectangle {
                id: card

                required property var modelData
                required property int index

                readonly property var levelData: modelData ?? ({})
                readonly property int cardIndex: index
                readonly property bool isSubmenu: cardIndex > 0
                readonly property real parentX: levelData.parentCardX ?? 0
                readonly property real parentW: levelData.parentCardWidth ?? 0
                readonly property real rightEdgeX: parentX + parentW + 2
                readonly property real leftEdgeX: Math.max(8, parentX - width - 2)

                x: {
                    const ax = levelData.anchorX ?? 0;
                    if (!isSubmenu) {
                        return Math.max(8, Math.min(root.width - width - 8, ax));
                    }
                    if (rightEdgeX + width <= root.width - 8) {
                        return rightEdgeX;
                    }
                    return leftEdgeX;
                }
                y: Math.max(8, Math.min(root.height - height - 8, levelData.anchorY ?? 0))

                width: Math.min(310, Math.max(170, contentCol.implicitWidth + 12))
                height: Math.max(32, contentCol.implicitHeight + 10)
                radius: 8
                color: Theme.mantle
                border.width: 1
                border.color: Theme.surface1

                QsMenuOpener {
                    id: opener
                    menu: card.levelData.handle ?? null
                }

                // Absorb clicks inside the menu card so backdrop does not dismiss
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.AllButtons
                }

                ColumnLayout {
                    id: contentCol
                    anchors.fill: parent
                    anchors.margins: 5
                    spacing: 1

                    Repeater {
                        model: opener.children

                        delegate: Item {
                            id: entryWrap

                            required property var modelData
                            readonly property var entry: modelData ?? null
                            readonly property bool isValid: entry !== null && entry !== undefined
                            readonly property bool isSep: entry?.isSeparator ?? false
                            readonly property bool isEnabled: entry?.enabled ?? false
                            readonly property bool hasKids: entry?.hasChildren ?? false
                            readonly property int btnType: entry?.buttonType ?? QsMenuButtonType.None
                            readonly property int chkState: entry?.checkState ?? Qt.Unchecked
                            readonly property string itemText: entry?.text ?? ""
                            readonly property string itemIcon: entry?.icon ?? ""

                            visible: isValid
                            Layout.fillWidth: true
                            implicitWidth: !isValid ? 0 : (isSep ? 120 : (rowLayout.implicitWidth + 16))
                            implicitHeight: !isValid ? 0 : (isSep ? 7 : 24)

                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.leftMargin: 4
                                anchors.rightMargin: 4
                                height: 1
                                color: Theme.surface0
                                visible: entryWrap.isValid && entryWrap.isSep
                            }

                            Rectangle {
                                id: rowBg
                                anchors.fill: parent
                                radius: 5
                                visible: entryWrap.isValid && !entryWrap.isSep
                                color: (entryWrap.isEnabled && (rowHover.containsMouse || (card.levelData.activeEntry ?? null) === entryWrap.entry))
                                    ? Theme.surface0
                                    : "transparent"

                                RowLayout {
                                    id: rowLayout
                                    anchors.verticalCenter: parent.verticalCenter
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.leftMargin: 8
                                    anchors.rightMargin: 8
                                    spacing: 7

                                    Item {
                                        implicitWidth: hasIndicator ? 14 : 0
                                        implicitHeight: 14
                                        visible: hasIndicator
                                        readonly property bool hasIndicator:
                                            entryWrap.btnType === QsMenuButtonType.CheckBox
                                            || entryWrap.btnType === QsMenuButtonType.RadioButton
                                            || entryWrap.itemIcon.length > 0

                                        Rectangle {
                                            anchors.centerIn: parent
                                            width: 13
                                            height: 13
                                            radius: 3
                                            visible: entryWrap.btnType === QsMenuButtonType.CheckBox
                                            color: entryWrap.chkState === Qt.Checked ? Theme.yellow : "transparent"
                                            border.width: 1
                                            border.color: entryWrap.chkState === Qt.Checked ? Theme.yellow : Theme.overlay1

                                            Text {
                                                anchors.centerIn: parent
                                                visible: entryWrap.chkState === Qt.Checked
                                                text: "✓"
                                                color: Theme.base
                                                font.family: Theme.fontFamily
                                                font.pixelSize: 10
                                                font.weight: Font.Bold
                                            }
                                        }

                                        Rectangle {
                                            anchors.centerIn: parent
                                            width: 12
                                            height: 12
                                            radius: 6
                                            visible: entryWrap.btnType === QsMenuButtonType.RadioButton
                                            color: "transparent"
                                            border.width: 1
                                            border.color: entryWrap.chkState === Qt.Checked ? Theme.teal : Theme.overlay1

                                            Rectangle {
                                                anchors.centerIn: parent
                                                width: 6
                                                height: 6
                                                radius: 3
                                                visible: entryWrap.chkState === Qt.Checked
                                                color: Theme.teal
                                            }
                                        }

                                        IconImage {
                                            anchors.centerIn: parent
                                            visible: entryWrap.btnType === QsMenuButtonType.None && entryWrap.itemIcon.length > 0
                                            source: entryWrap.itemIcon
                                            implicitSize: 14
                                        }
                                    }

                                    Text {
                                        Layout.fillWidth: true
                                        Layout.maximumWidth: 250
                                        text: entryWrap.itemText
                                        color: entryWrap.isEnabled ? Theme.text : Theme.overlay0
                                        font.family: Theme.fontFamily
                                        font.pixelSize: entryWrap.isEnabled ? 13 : 12
                                        font.weight: entryWrap.isEnabled ? Font.Medium : Font.Bold
                                        font.features: Theme.fontFeatures
                                        elide: Text.ElideRight
                                        textFormat: Text.PlainText
                                    }

                                    Text {
                                        visible: entryWrap.hasKids
                                        text: "▸"
                                        color: entryWrap.isEnabled ? Theme.subtext0 : Theme.overlay0
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 12
                                        font.weight: Font.Bold
                                    }
                                }

                                MouseArea {
                                    id: rowHover
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: entryWrap.isEnabled ? Qt.PointingHandCursor : Qt.ArrowCursor

                                    onEntered: {
                                        if (!entryWrap.isValid) return;
                                        if (!entryWrap.isEnabled) {
                                            root.trimAfter(card.cardIndex);
                                            return;
                                        }
                                        if (entryWrap.hasKids) {
                                            root.openSubmenu(card.cardIndex, entryWrap, card.x, card.width, entryWrap.entry);
                                        } else {
                                            root.trimAfter(card.cardIndex);
                                        }
                                    }

                                    onClicked: {
                                        if (!entryWrap.isValid || !entryWrap.isEnabled) return;
                                        if (entryWrap.hasKids) {
                                            root.openSubmenu(card.cardIndex, entryWrap, card.x, card.width, entryWrap.entry);
                                        } else {
                                            entryWrap.entry.triggered();
                                            root.closeAll();
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
