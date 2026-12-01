import QtQuick
import Quickshell.Io
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "dotfiles.sports"
  property bool opened: false
  property var schedule: ({label: "", groups: []})
  property string error: ""
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  function open() { opened = true; refresh() }
  function close() { opened = false }
  function refresh() { if (!probe.running) probe.running = true }
  Component.onCompleted: refresh()
  Timer { interval: 60000; running: true; repeat: true; onTriggered: root.refresh() }

  Process {
    id: probe
    command: ["python3", Qt.resolvedUrl("schedule.py").toString().replace(/^file:\/\//, "")]
    stdout: StdioCollector { id: output; waitForEnd: true }
    onExited: function(code) {
      try {
        if (code !== 0) throw new Error("Schedule helper failed")
        root.schedule = JSON.parse(output.text)
        root.error = ""
      } catch (e) { root.error = "Could not refresh schedules. Retrying automatically." }
    }
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    iconComponent: Component {
      Image {
        width: 24
        height: 24
        source: Qt.resolvedUrl("football.svg")
        sourceSize.width: 48
        sourceSize.height: 48
      }
    }
    labelText: root.vertical || root.error ? "" : root.schedule.label
    tooltipText: "Bears · Cubs · Blackhawks · Formula 1\nClick for upcoming events" + (root.schedule.liveError ? "\nLive scores temporarily unavailable" : "")
    onPressed: function(b) {
      if (b === Qt.LeftButton) root.opened = !root.opened
      root.refresh()
    }
  }

  PopupCard {
    id: popup
    anchorItem: button
    owner: root
    bar: root.bar
    open: root.opened
    contentWidth: popup.fittedContentWidth(Style.space(430))
    contentHeight: popup.fittedContentHeight(content.implicitHeight)

    Flickable {
      anchors.fill: parent
      contentHeight: content.implicitHeight
      clip: true
      boundsBehavior: Flickable.StopAtBounds
      Column {
        id: content
        width: parent.width
        spacing: Style.space(10)
        Text {
          text: "Chicago Sports & Formula 1"
          color: root.bar ? root.bar.foreground : "white"
          font.family: Style.font.family
          font.pixelSize: Style.font.subtitle
          font.bold: true
        }
        Repeater {
          model: root.schedule.groups
          delegate: Column {
            required property var modelData
            width: content.width
            spacing: Style.space(4)
            Text {
              text: modelData.name
              color: root.bar ? root.bar.foreground : "white"
              font.family: Style.font.family
              font.pixelSize: Style.font.body
              font.bold: true
            }
            Repeater {
              model: modelData.events
              delegate: Text {
                required property var modelData
                width: content.width
                text: modelData.title + "\n" + modelData.when
                textFormat: Text.PlainText
                wrapMode: Text.WordWrap
                color: root.bar ? root.bar.foreground : "white"
                font.family: Style.font.family
                font.pixelSize: Style.font.body
              }
            }
            Text {
              width: content.width
              visible: text !== ""
              text: modelData.note
              wrapMode: Text.WordWrap
              color: root.bar ? root.bar.foreground : "white"
              opacity: 0.65
              font.pixelSize: Style.font.body
            }
          }
        }
        Text {
          width: content.width
          text: root.error || "Local times · scores refresh every minute\nSchedules refresh every 15 minutes\nSources: ESPN / Jolpica F1"
          wrapMode: Text.WordWrap
          color: root.bar ? root.bar.foreground : "white"
          opacity: 0.65
          font.pixelSize: Style.font.body
        }
      }
    }
  }
}
