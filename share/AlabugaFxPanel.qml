pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Caelestia.Config
import qs.services

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win
        required property ShellScreen modelData
        screen: modelData

        WlrLayershell.namespace: "caelestia-alabuga-fx"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"

        readonly property int barEdge: (ShellState.componentsFor(modelData)?.bar?.exclusiveZone ?? 40)
        readonly property int panelWidth: 304
        readonly property int panelHeight: 468
        readonly property int btnSize: 28

        anchors.left: true
        anchors.bottom: true
        margins.left: 0
        margins.bottom: 350

        implicitWidth: barEdge + panelWidth + 8
        implicitHeight: panelHeight + 8
        visible: true

        mask: Region {
            regions: [
                Region { item: bottomBtnMask },
                Region { item: AlabugaFx.panelOpen ? openCardMask : emptyMask }
            ]
        }

        Item {
            id: bottomBtnMask
            x: Math.max(0, Math.round((win.barEdge - win.btnSize) * 0.5))
            y: win.implicitHeight - win.btnSize
            width: win.btnSize
            height: win.btnSize
        }

        Item {
            id: openCardMask
            x: win.barEdge
            y: 0
            width: win.panelWidth
            height: win.panelHeight
        }

        Item {
            id: emptyMask
            x: 0
            y: 0
            width: 0
            height: 0
        }

        FileView {
            id: flagFile
            path: "/tmp/alabuga_fx_open"
            watchChanges: true
            onFileChanged: reload()
            onLoaded: {
                const wantOpen = text().trim() === "1";
                if (AlabugaFx.panelOpen !== wantOpen)
                    AlabugaFx.panelOpen = wantOpen;
            }
        }

        function setOpen(val: bool): void {
            AlabugaFx.panelOpen = val;
            flagFile.setText(val ? "1\n" : "0\n");
        }

        Item {
            x: win.barEdge
            y: 0
            width: win.panelWidth
            height: win.panelHeight
            clip: true

            Rectangle {
                id: shellDock
                x: AlabugaFx.panelOpen ? 0 : -win.panelWidth
                y: 0
                width: win.panelWidth
                height: win.panelHeight
                color: Colours.palette.m3surface
                topLeftRadius: 0
                bottomLeftRadius: 0
                topRightRadius: 22
                bottomRightRadius: 22

                Behavior on x {
                    NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
                }

                Rectangle {
                    id: headerBar
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    height: 40
                    color: "transparent"

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 14
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Алабуга // Визуализатор"
                        color: Colours.palette.m3onSurface
                        font.family: Appearance.font.family.sans
                        font.pixelSize: Appearance.font.size.smaller
                        font.weight: Font.DemiBold
                    }

                    Rectangle {
                        anchors.right: parent.right
                        anchors.rightMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        width: 24
                        height: 24
                        radius: Appearance.rounding.full
                        color: Colours.palette.m3surfaceContainerHigh

                        Text {
                            anchors.centerIn: parent
                            text: "×"
                            color: Colours.palette.m3onSurface
                            font.pixelSize: 13
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: win.setOpen(false)
                        }
                    }
                }

                Rectangle {
                    id: divider
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    anchors.top: headerBar.bottom
                    height: 1
                    color: Colours.palette.m3outlineVariant
                    opacity: 0.45
                }

                Flickable {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: divider.bottom
                    anchors.bottom: parent.bottom
                    anchors.margins: 12
                    contentHeight: col.implicitHeight
                    clip: true

                    Column {
                        id: col
                        width: parent.width
                        spacing: 8

                        Repeater {
                            model: [
                                { k: "logoCx", label: "Центр X", min: 0.35, max: 0.65, step: 0.002 },
                                { k: "logoCy", label: "Центр Y", min: 0.35, max: 0.75, step: 0.002 },
                                { k: "gain", label: "Усиление волн", min: 0.6, max: 2.5, step: 0.05 },
                                { k: "dropThreshold", label: "Порог дропа", min: 0.15, max: 0.85, step: 0.02 },
                                { k: "tintOpacity", label: "Вуаль фона", min: 0.0, max: 0.5, step: 0.02 }
                            ]

                            Rectangle {
                                required property var modelData
                                width: col.width
                                height: 34
                                radius: Appearance.rounding.normal
                                color: Colours.palette.m3surfaceContainer

                                Text {
                                    anchors.left: parent.left
                                    anchors.leftMargin: 12
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: modelData.label
                                    color: Colours.palette.m3onSurface
                                    font.family: Appearance.font.family.sans
                                    font.pixelSize: Appearance.font.size.smaller
                                }

                                Row {
                                    anchors.right: parent.right
                                    anchors.rightMargin: 6
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 4

                                    Rectangle {
                                        width: 24
                                        height: 24
                                        radius: Appearance.rounding.full
                                        color: Colours.palette.m3surfaceContainerHighest

                                        Text {
                                            anchors.centerIn: parent
                                            text: "−"
                                            color: Colours.palette.m3onSurface
                                            font.pixelSize: 13
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                AlabugaFx[modelData.k] = Math.max(modelData.min, Number((AlabugaFx[modelData.k] - modelData.step).toFixed(4)));
                                                AlabugaFx.save();
                                            }
                                        }
                                    }

                                    Text {
                                        width: 48
                                        horizontalAlignment: Text.AlignHCenter
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: Number(AlabugaFx[modelData.k]).toFixed(3)
                                        color: Colours.palette.m3primary
font.family: Appearance.font.family.mono
font.pixelSize: 11
font.weight: Font.DemiBold
}
Rectangle {
width: 24
height: 24
radius: Appearance.rounding.full
color: Colours.palette.m3primaryContainer
Text {
anchors.centerIn: parent
text: "+"
color: Colours.palette.m3onPrimaryContainer
font.pixelSize: 13
}
MouseArea {
anchors.fill: parent
cursorShape: Qt.PointingHandCursor
onClicked: {
AlabugaFx[modelData.k] = Math.min(modelData.max, Number((AlabugaFx[modelData.k] + modelData.step).toFixed(4)));
AlabugaFx.save();
}
}
}
}
}
}
Text {
topPadding: 6
leftPadding: 4
text: "СЛОИ"
color: Colours.palette.m3primary
font.family: Appearance.font.family.sans
font.pixelSize: 10
font.weight: Font.Bold
font.letterSpacing: 1.4
}
Repeater {
model: [
{ k: "logo", label: "Логотип Алабуга" },
{ k: "board", label: "10-канальная плата" },
{ k: "pulses", label: "Импульсы тока" },
{ k: "phrases", label: "Фразы на басах" },
{ k: "rightBoss", label: "Правый босс" },
{ k: "leftBoss", label: "Левый босс" },
{ k: "radarSweep", label: "Радар вокруг лого" },
{ k: "scanline", label: "Скан-линия" },
{ k: "radialSpec", label: "Круговой спектр" },
{ k: "brackets", label: "Угловые скобки" },
                                { k: "logoSplit", label: "Расслоение лого на дропе" },
                                { k: "glitchSlices", label: "Полосы глитча на дропе" },
                                { k: "vignette", label: "Виньетка по краям" },
                                { k: "waveReflection", label: "Отражение волн снизу" }
]
Rectangle {
required property var modelData
readonly property bool active: AlabugaFx.layers[modelData.k] ?? true
width: col.width
height: 34
radius: Appearance.rounding.normal
color: Colours.palette.m3surfaceContainer
Text {
anchors.left: parent.left
anchors.leftMargin: 12
anchors.verticalCenter: parent.verticalCenter
text: modelData.label
color: active ? Colours.palette.m3onSurface : Colours.palette.m3onSurfaceVariant
font.family: Appearance.font.family.sans
font.pixelSize: Appearance.font.size.smaller
}
Rectangle {
anchors.right: parent.right
anchors.rightMargin: 10
anchors.verticalCenter: parent.verticalCenter
width: 38
height: 22
radius: 11
color: active ? Colours.palette.m3primary : Colours.palette.m3surfaceContainerHighest
Behavior on color { ColorAnimation { duration: 150 } }
Rectangle {
width: active ? 16 : 12
height: width
radius: width * 0.5
anchors.verticalCenter: parent.verticalCenter
x: active ? (parent.width - width - 3) : 5
color: active ? Colours.palette.m3onPrimary : Colours.palette.m3outline
Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
}
}
MouseArea {
anchors.fill: parent
cursorShape: Qt.PointingHandCursor
onClicked: {
const next = Object.assign({}, AlabugaFx.layers);
next[modelData.k] = !active;
AlabugaFx.layers = next;
AlabugaFx.save();
}
}
}
}
}
}
}
}
Rectangle {
id: barBottomBtn
x: Math.max(0, Math.round((win.barEdge - win.btnSize) * 0.5))
y: win.implicitHeight - win.btnSize
width: win.btnSize
height: win.btnSize
radius: Appearance.rounding.full
color: AlabugaFx.panelOpen ? Colours.palette.m3secondaryContainer : (btnHover.containsMouse ? Colours.palette.m3surfaceContainerHigh : "transparent")
Rectangle {
anchors.centerIn: parent
width: 10
height: 10
rotation: 45
radius: 2
color: AlabugaFx.panelOpen ? Colours.palette.m3primary : "transparent"
border.width: 1.5
border.color: AlabugaFx.panelOpen ? Colours.palette.m3primary : Colours.palette.m3primary
}
MouseArea {
id: btnHover
anchors.fill: parent
hoverEnabled: true
cursorShape: Qt.PointingHandCursor
onClicked: win.setOpen(!AlabugaFx.panelOpen)
}
}
}
}
