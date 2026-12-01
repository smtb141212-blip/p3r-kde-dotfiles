import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as Plasma5Support

PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    property string launchingApp: ""

    Plasma5Support.DataSource {
        id: executable; engine: "executable"; connectedSources: []
        onNewData: function(s, d) { disconnectSource(s) }
        function exec(c) { connectSource(c) }
    }

    function playSound(n) {
        var p = "~/.local/share/plasma/plasmoids/org.kde.p3rmenu/contents/sounds/" + n + ".wav";
        executable.exec("(pw-play " + p + " || paplay " + p + ") >/dev/null 2>&1 &");
    }

    Timer { id: loadingTimer; interval: 2400; repeat: false; onTriggered: root.launchingApp = "" }

    // Parallel angles so words never collide, with the P3R staggered zig-zag spine
    property var menuItems: [
        { label: "FILES",     cmd: "kioclient exec /usr/share/applications/org.kde.dolphin.desktop || dolphin &", xOff: 0.14, angle: -14, isCyan: true  },
        { label: "MINECRAFT", cmd: "kioclient exec /usr/share/applications/curseforge.desktop || curseforge || flatpak run com.curseforge.CurseForge &", xOff: 0.18, angle: -14, isCyan: false },
        { label: "GAMES",     cmd: "kioclient exec /usr/share/applications/steam.desktop || steam &", xOff: 0.11, angle: -14, isCyan: true  },
        { label: "MUSIC",     cmd: "kioclient exec /usr/share/applications/liner.desktop || kioclient exec ~/.local/share/applications/liner.desktop || liner &", xOff: 0.08, angle: -13, isCyan: true  },
        { label: "CHAT",      cmd: "kioclient exec /usr/share/applications/discord.desktop || discord || flatpak run com.discordapp.Discord &", xOff: 0.14, angle: -13, isCyan: false },
        { label: "SYSTEM",    cmd: "systemsettings &", xOff: 0.06, angle: -11, isCyan: true  },
        { label: "TERMINAL",  cmd: "kioclient exec /usr/share/applications/kitty.desktop || kitty &", xOff: 0.12, angle: 4,   isCyan: true  }
    ]

    fullRepresentation: Item {
        id: container; implicitWidth: 680; implicitHeight: 620; Layout.minimumWidth: 240; Layout.minimumHeight: 240
        property real baseFontSize: Math.max(20, Math.min((container.height * 0.78) / (root.menuItems.length * 0.96), container.width * 0.13))
        property real rowHeight: baseFontSize * 0.96

        Column {
            anchors.left: parent.left; anchors.leftMargin: container.width * 0.08; anchors.verticalCenter: parent.verticalCenter; spacing: -container.rowHeight * 0.04
            Repeater {
                model: root.menuItems
                delegate: Item {
                    id: btn; width: container.width * 0.90; height: container.rowHeight; z: btn.hovered ? 25 : 1; property bool hovered: mouseArea.containsMouse
                    onHoveredChanged: { if (hovered) root.playSound("hover"); }
                    x: container.width * modelData.xOff

                    transform: Rotation {
                        angle: btn.hovered ? (modelData.angle - 2) : modelData.angle
                        origin.x: labelText.width * 0.4; origin.y: height / 2
                        Behavior on angle { NumberAnimation { duration: 85; easing.type: Easing.OutBack } }
                    }

                    Canvas {
                        id: wedge; width: (labelText.width * 1.18) + (container.baseFontSize * 2.4); height: container.rowHeight * 1.85
                        anchors.verticalCenter: parent.verticalCenter; x: -container.baseFontSize * 0.45; visible: btn.hovered
                        onWidthChanged: requestPaint(); onHeightChanged: requestPaint()
                        onPaint: {
                            var ctx = getContext("2d"); ctx.clearRect(0, 0, width, height);
                            ctx.fillStyle = "#FF4DA6"; ctx.beginPath(); ctx.moveTo(width * 0.02, height * 0.84); ctx.lineTo(width, height * 0.02); ctx.lineTo(width * 0.87, height); ctx.closePath(); ctx.fill();
                            ctx.fillStyle = "#FFFFFF"; ctx.beginPath(); ctx.moveTo(0, height * 0.80); ctx.lineTo(width * 0.96, 0); ctx.lineTo(width * 0.84, height * 0.93); ctx.closePath(); ctx.fill();
                        }
                    }

                    Item {
                        anchors.verticalCenter: parent.verticalCenter; x: btn.hovered ? (container.baseFontSize * 0.06) : 0; width: labelText.width; height: labelText.height
                        Behavior on x { NumberAnimation { duration: 75; easing.type: Easing.OutQuad } }
                        transform: Matrix4x4 { matrix: Qt.matrix4x4(btn.hovered ? 1.15 : 1.0, -0.32, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }

                        Text {
                            id: labelText; text: modelData.label; font.family: "Anton"
                            font.pixelSize: btn.hovered ? container.baseFontSize * 1.24 : container.baseFontSize
                            font.letterSpacing: -0.5
                            color: btn.hovered ? "#E60012" : (modelData.isCyan ? "#5CEBFF" : "#5B8DF2")
                            opacity: btn.hovered ? 1.0 : (modelData.isCyan ? 0.96 : 0.85)
                            style: btn.hovered ? Text.Outline : Text.Normal
                            styleColor: "#FFFFFF"
                        }
                    }

                    MouseArea {
                        id: mouseArea; width: (labelText.width * 1.18) + 24; height: parent.height; anchors.verticalCenter: parent.verticalCenter
                        hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: { root.playSound("click"); root.launchingApp = modelData.label; loadingTimer.restart(); executable.exec(modelData.cmd); }
                    }
                }
            }
        }

        Item {
            id: loadingHud; anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.margins: 18
            width: 240; height: 54; visible: root.launchingApp !== ""
            transform: Rotation { angle: -8 }

            Rectangle { anchors.fill: parent; color: "#03152E"; opacity: 0.92 }
            Rectangle { width: 8; height: parent.height; color: "#44F2FF" }
            Rectangle { width: parent.width; height: 2; anchors.bottom: parent.bottom; color: "#0077FF" }

            Row {
                anchors.verticalCenter: parent.verticalCenter; anchors.left: parent.left; anchors.leftMargin: 18; spacing: 12
                Canvas {
                    id: arcDial; width: 30; height: 30; anchors.verticalCenter: parent.verticalCenter
                    RotationAnimator on rotation { from: 0; to: 360; duration: 1100; loops: Animation.Infinite; running: loadingHud.visible }
                    onPaint: {
                        var ctx = getContext("2d"); ctx.clearRect(0, 0, 30, 30);
                        ctx.lineWidth = 3.5;
                        ctx.strokeStyle = "#44F2FF"; ctx.beginPath(); ctx.arc(15, 15, 11, 0, Math.PI * 1.35); ctx.stroke();
                        ctx.strokeStyle = "#FFFFFF"; ctx.beginPath(); ctx.arc(15, 15, 6, Math.PI * 0.5, Math.PI * 1.7); ctx.stroke();
                    }
                }
                Column {
                    anchors.verticalCenter: parent.verticalCenter; spacing: -2
                    Text {
                        text: "NOW LOADING"; font.family: "Anton"; font.pixelSize: 19; font.letterSpacing: 1.5; color: "#FFFFFF"
                        transform: Matrix4x4 { matrix: Qt.matrix4x4(1, -0.25, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
                    }
                    Text { text: root.launchingApp; font.family: "Rajdhani"; font.pixelSize: 13; font.bold: true; font.letterSpacing: 2.0; color: "#44F2FF" }
                }
            }
        }
    }
}
