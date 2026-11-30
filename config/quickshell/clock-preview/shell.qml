import QtQuick
import Quickshell

ShellRoot {
    id: root

    property date currentTime: new Date()
    property bool showDate: false

    Timer {
        id: minuteTimer

        function updateClock() {
            const now = new Date()
            root.currentTime = now
            // Epoch time keeps the delay positive when local time repeats.
            interval = 60000 - (now.getTime() % 60000)
            restart()
        }

        Component.onCompleted: updateClock()
        onTriggered: updateClock()
    }

    PanelWindow {
        anchors.bottom: true
        anchors.right: true
        margins.bottom: 12
        margins.right: 12
        exclusiveZone: 0
        focusable: false
        implicitWidth: clockLabel.implicitWidth + 24
        implicitHeight: clockLabel.implicitHeight + 12
        color: "transparent"

        Rectangle {
            anchors.fill: parent
            radius: 6
            color: "#202020"

            Text {
                id: clockLabel
                anchors.centerIn: parent
                color: "#f5f5f5"
                font.pixelSize: 14
                text: root.showDate
                    ? root.currentTime.toLocaleDateString(Qt.locale(), Locale.LongFormat)
                    : root.currentTime.toLocaleString(Qt.locale(), "dddd HH:mm")
            }

            TapHandler {
                acceptedButtons: Qt.RightButton
                onTapped: root.showDate = !root.showDate
            }
        }
    }
}
