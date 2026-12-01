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

    property var menuItems: [
        { label: "FILES",     cmd: "kioclient exec /usr/share/applications/org.kde.dolphin.desktop || dolphin &", xOff: 0.14, isCyan: true  },
        { label: "MINECRAFT", cmd: "kioclient exec /usr/share/applications/curseforge.desktop || curseforge || flatpak run com.curseforge.CurseForge &", xOff: 0.19, isCyan: false },
        { label: "GAMES",     cmd: "kioclient exec /usr/share/applications/steam.desktop || steam &", xOff: 0.09, isCyan: true  },
        { label: "MUSIC",     cmd: "kioclient exec /usr/share/applications/liner.desktop || kioclient exec ~/.local/share/applications/liner.desktop || liner &", xOff: 0.14, isCyan: false },
        { label: "CHAT",      cmd: "kioclient exec /usr/share/applications/discord.desktop || discord || flatpak run com.discordapp.Discord &", xOff: 0.06, isCyan: false },
        { label: "SYSTEM",    cmd: "systemsettings &", xOff: 0.08, isCyan: true  },
        { label: "TERMINAL",  cmd: "kioclient exec /usr/share/applications/kitty.desktop || kitty &", xOff: 0.13, isCyan: true  }
    ]

    fullRepresentation: Item {
        id: container; implicitWidth: 700; implicitHeight: 620; Layout.minimumWidth: 240; Layout.minimumHeight: 240
        property real baseFontSize: Math.max(20, Math.min((container.height * 0.78) / (root.menuItems.length * 0.88), container.width * 0.125))
        property real rowHeight: baseFontSize * 0.88

        Column {
            anchors.left: parent.left; anchors.leftMargin: container.width * 0.06; anchors.verticalCenter: parent.verticalCenter; spacing: -container.rowHeight * 0.12
            Repeater {
                model: root.menuItems
                delegate: Item {
                    id: btn; width: container.width * 0.92; height: container.rowHeight; z: btn.hovered ? 20 : 1; property bool hovered: mouseArea.containsMouse
                    onHoveredChanged: { if (hovered) root.playSound("hover"); }
                    x: container.width * modelData.xOff

                    transform: Rotation {
                        angle: btn.hovered ? -18 : -15; origin.x: labelText.width * 0.4; origin.y: height / 2
                        Behavior on angle { NumberAnimation { duration: 80; easing.type: Easing.OutBack } }
                    }

                    // Combined Canvas: draws the Pink/White shard AND masks the Red text inside the white polygon over Black base text
                    Canvas {
                        id: hoverComposite
                        width: (labelText.width * 1.25) + (container.baseFontSize * 2.6)
                        height: container.rowHeight * 1.85
                        anchors.verticalCenter: parent.verticalCenter
                        x: -container.baseFontSize * 0.75
                        visible: btn.hovered
                        onWidthChanged: requestPaint(); onHeightChanged: requestPaint()
                        onPaint: {
                            var ctx = getContext("2d");
                            ctx.clearRect(0, 0, width, height);

                            // 1. Magenta-Pink offset shadow shard
                            ctx.fillStyle = "#FF5CA8";
                            ctx.beginPath();
                            ctx.moveTo(width * 0.02, height * 0.78);
                            ctx.lineTo(width, height * 0.04);
                            ctx.lineTo(width * 0.86, height);
                            ctx.closePath();
                            ctx.fill();

                            // 2. Crisp White main shard polygon
                            ctx.fillStyle = "#FFFFFF";
                            ctx.beginPath();
                            ctx.moveTo(0, height * 0.74);
                            ctx.lineTo(width * 0.96, 0);
                            ctx.lineTo(width * 0.83, height * 0.94);
                            ctx.closePath();
                            ctx.fill();

                            // 3. Draw solid BLACK text first (visible where letters stick out left of the white needle)
                            var fontPx = Math.round(container.baseFontSize * 1.22);
                            ctx.save();
                            ctx.font = "900 italic " + fontPx + "px 'Anton'";
                            ctx.textBaseline = "middle";
                            ctx.translate(container.baseFontSize * 0.65, height * 0.52);
                            ctx.transform(1.20, 0, -0.32, 0.86, 0, 0);
                            ctx.fillStyle = "#080B12";
                            ctx.fillText(modelData.label, 0, 0);
                            ctx.restore();

                            // 4. Clip strictly to the White shard polygon and draw CRIMSON RED text inside it
                            ctx.save();
                            ctx.beginPath();
                            ctx.moveTo(0, height * 0.74);
                            ctx.lineTo(width * 0.96, 0);
                            ctx.lineTo(width * 0.83, height * 0.94);
                            ctx.closePath();
                            ctx.clip();

                            ctx.font = "900 italic " + fontPx + "px 'Anton'";
                            ctx.textBaseline = "middle";
                            ctx.translate(container.baseFontSize * 0.65, height * 0.52);
                            ctx.transform(1.20, 0, -0.32, 0.86, 0, 0);
                            ctx.fillStyle = "#E60012";
                            ctx.fillText(modelData.label, 0, 0);
                            ctx.restore();
                        }
                    }

                    // Unhovered wide P3R text
                    Item {
                        anchors.verticalCenter: parent.verticalCenter
                        width: labelText.width * 1.2; height: labelText.height
                        visible: !btn.hovered
                        transform: Matrix4x4 { matrix: Qt.matrix4x4(1.18, -0.30, 0, 0, 0, 0.88, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }

                        Text {
                            id: labelText; text: modelData.label; font.family: "Anton"
                            font.pixelSize: container.baseFontSize
                            font.letterSpacing: 0.5
                            color: modelData.isCyan ? "#44F2FF" : "#3E78E8"
                        }
                    }

                    MouseArea {
                        id: mouseArea; width: (labelText.width * 1.25) + 28; height: parent.height; anchors.verticalCenter: parent.verticalCenter
                        hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: { root.playSound("click"); root.launchingApp = modelData.label; loadingTimer.restart(); executable.exec(modelData.cmd); }
                    }
                }
            }
        }

        // P3R Segmented Arc & Slanted Ribbon Loading Indicator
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
