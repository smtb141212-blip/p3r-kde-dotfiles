import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    property date now: new Date()

    Timer {
        interval: 5000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }

    fullRepresentation: Item {
        id: hudBox
        implicitWidth: 380
        implicitHeight: 80
        Layout.minimumWidth: 160
        Layout.minimumHeight: 40

        property var months: ["JANUARY", "FEBRUARY", "MARCH", "APRIL", "MAY", "JUNE",
                              "JULY", "AUGUST", "SEPTEMBER", "OCTOBER", "NOVEMBER", "DECEMBER"]
        property var days: ["SUNDAY", "MONDAY", "TUESDAY", "WEDNESDAY", "THURSDAY", "FRIDAY", "SATURDAY"]
        property real mainFont: Math.max(14, hudBox.height * 0.32)

        Row {
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 8
            spacing: 14

            Column {
                spacing: -2
                Text {
                    anchors.right: parent.right
                    text: root.now.getDate() + " " + months[root.now.getMonth()]
                    font.family: "Rajdhani"
                    font.pixelSize: hudBox.mainFont
                    font.bold: true
                    color: "#FFFFFF"
                }
                Text {
                    anchors.right: parent.right
                    text: Qt.formatTime(root.now, "hh:mm")
                    font.family: "Rajdhani"
                    font.pixelSize: hudBox.mainFont * 0.78
                    font.bold: true
                    color: "#FFFFFF"
                }
            }

            Rectangle {
                width: 1.5
                height: hudBox.mainFont * 1.65
                color: "#FFFFFF"
                opacity: 0.9
            }

            Text {
                text: days[root.now.getDay()]
                font.family: "Rajdhani"
                font.pixelSize: hudBox.mainFont
                font.bold: true
                color: "#7CE8FF"
            }
        }
    }
}
