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
    Timer { id: loadingTimer; interval: 2600; repeat: false; onTriggered: root.launchingApp = "" }
    property var menuItems: [
        { label: "FILES",     cmd: "kioclient exec /usr/share/applications/org.kde.dolphin.desktop || dolphin &", xOff: 0.12, isCyan: true  },
        { label: "MINECRAFT", cmd: "kioclient exec /usr/share/applications/curseforge.desktop || curseforge || flatpak run com.curseforge.CurseForge &", xOff: 0.16, isCyan: false },
        { label: "GAMES",     cmd: "kioclient exec /usr/share/applications/steam.desktop || steam &", xOff: 0.08, isCyan: false },
        { label: "MUSIC",     cmd: "kioclient exec /usr/share/applications/liner.desktop || kioclient exec ~/.local/share/applications/liner.desktop || liner &", xOff: 0.14, isCyan: true  },
        { label: "CHAT",      cmd: "kioclient exec /usr/share/applications/discord.desktop || discord || flatpak run com.discordapp.Discord &", xOff: 0.06, isCyan: false },
        { label: "SYSTEM",    cmd: "systemsettings &", xOff: 0.07, isCyan: false },
        { label: "TERMINAL",  cmd: "kioclient exec /usr/share/applications/kitty.desktop || kitty &", xOff: 0.11, isCyan: true  }
    ]
    fullRepresentation: Item {
        id: container; implicitWidth: 680; implicitHeight: 620; Layout.minimumWidth: 240; Layout.minimumHeight: 240
        property real baseFontSize: Math.max(18, Math.min((container.height * 0.76) / (root.menuItems.length * 0.96), container.width * 0.13))
        property real rowHeight: baseFontSize * 0.96
        Column {
            anchors.left: parent.left; anchors.leftMargin: container.width * 0.08; anchors.verticalCenter: parent.verticalCenter; spacing: -container.rowHeight * 0.06
            Repeater {
                model: root.menuItems
                delegate: Item {
                    id: btn; width: container.width * 0.90; height: container.rowHeight; z: btn.hovered ? 20 : 1; property bool hovered: mouseArea.containsMouse
                    onHoveredChanged: { if (hovered) root.playSound("hover"); }
                    x: container.width * modelData.xOff
                    transform: Rotation { angle: btn.hovered ? -12 : -6; origin.x: labelText.width * 0.4; origin.y: height / 2; Behavior on angle { NumberAnimation { duration: 90; easing.type: Easing.OutBack } } }
                    Canvas {
                        id: wedge; width: labelText.width + (container.baseFontSize * 3.2); height: container.rowHeight * 2.1; anchors.verticalCenter: parent.verticalCenter; x: -container.baseFontSize * 1.35; visible: btn.hovered
                        onWidthChanged: requestPaint(); onHeightChanged: requestPaint()
                        onPaint: {
                            var ctx = getContext("2d"); ctx.clearRect(0, 0, width, height);
                            ctx.fillStyle = "#FFE600"; ctx.beginPath(); ctx.moveTo(0, height * 0.62); ctx.lineTo(width, 0); ctx.lineTo(width * 0.86, height); ctx.closePath(); ctx.fill();
                            ctx.fillStyle = "#E60012"; ctx.beginPath(); ctx.moveTo(width * 0.03, height * 0.61); ctx.lineTo(width * 0.96, height * 0.05); ctx.lineTo(width * 0.84, height * 0.94); ctx.closePath(); ctx.fill();
                            ctx.fillStyle = "#FFFFFF"; ctx.beginPath(); ctx.moveTo(width * 0.06, height * 0.60); ctx.lineTo(width * 0.92, height * 0.11); ctx.lineTo(width * 0.81, height * 0.87); ctx.closePath(); ctx.fill();
                        }
                    }
                    Item {
                        anchors.verticalCenter: parent.verticalCenter; x: btn.hovered ? (container.baseFontSize * 0.18) : 0; width: labelText.width; height: labelText.height
                        Behavior on x { NumberAnimation { duration: 80; easing.type: Easing.OutQuad } }
                        transform: Matrix4x4 { matrix: Qt.matrix4x4(1, -0.28, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
                        Text { id: labelText; text: modelData.label; font.family: "Anton"; font.pixelSize: btn.hovered ? container.baseFontSize * 1.12 : container.baseFontSize; font.letterSpacing: 1.0; color: btn.hovered ? "#0077FF" : (modelData.isCyan ? "#44F2FF" : "#E8F7FF") }
                    }
                    MouseArea {
                        id: mouseArea; width: labelText.width + 28; height: parent.height; anchors.verticalCenter: parent.verticalCenter; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: { root.playSound("click"); root.launchingApp = modelData.label; loadingTimer.restart(); executable.exec(modelData.cmd); }
                    }
                }
            }
        }
        Row {
            id: loadingHud; anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.margins: 16; spacing: 12; visible: root.launchingApp !== ""
            Item {
                width: 28; height: 28; anchors.verticalCenter: parent.verticalCenter
                Rectangle { anchors.centerIn: parent; width: 20; height: 20; color: "transparent"; border.color: "#44F2FF"; border.width: 3; RotationAnimator on rotation { from: 0; to: 360; duration: 900; loops: Animation.Infinite; running: loadingHud.visible } }
                Rectangle { anchors.centerIn: parent; width: 10; height: 10; color: "#FFFFFF"; RotationAnimator on rotation { from: 360; to: 0; duration: 650; loops: Animation.Infinite; running: loadingHud.visible } }
            }
            Column {
                anchors.verticalCenter: parent.verticalCenter; spacing: -2
                Text { text: "NOW LOADING..."; font.family: "Anton"; font.pixelSize: 18; font.letterSpacing: 1.5; color: "#FFFFFF"; transform: Matrix4x4 { matrix: Qt.matrix4x4(1, -0.22, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) } }
                Text { text: "// OPENING " + root.launchingApp; font.family: "JetBrains Mono"; font.pixelSize: 11; font.bold: true; color: "#44F2FF" }
            }
        }
    }
}
