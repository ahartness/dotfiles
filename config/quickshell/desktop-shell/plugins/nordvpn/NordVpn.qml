import QtQuick
import Quickshell.Io
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "dotfiles.nordvpn"
  property string status: "Checking…"
  property string city: ""
  property string details: "Checking NordVPN status"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  property bool opened: false
  property var options: ({})
  property string message: ""
  readonly property bool busy: action.running || settingsProbe.running || probe.running
  readonly property var settingRows: [
    { label: "Kill Switch", key: "Kill Switch", command: "killswitch", detail: "Block internet access when VPN is disconnected." },
    { label: "Auto-connect", key: "Auto-connect", command: "autoconnect", detail: "Connect automatically at startup." },
    { label: "Threat protection", key: "Real-time protection", command: "protection", detail: "Block malicious sites and intrusive ads." },
    { label: "LAN discovery", key: "LAN Discovery", command: "lan-discovery", detail: "Access devices on your local network." },
    { label: "Notifications", key: "Notify", command: "notify", detail: "Show NordVPN desktop notifications." }
  ]

  function open() { opened = true; refresh() }
  function close() { opened = false }
  function toggle() { if (opened) close(); else open() }
  function refresh() {
    if (action.running) return
    if (!probe.running) probe.running = true
    if (!settingsProbe.running) settingsProbe.running = true
  }
  function runAction(args) {
    if (busy) return
    message = "Applying…"
    action.command = ["env", "LC_ALL=C", "timeout", "45s", "nordvpn"].concat(args)
    action.running = true
  }

  Process {
    id: settingsProbe
    command: ["env", "LC_ALL=C", "timeout", "5s", "nordvpn", "settings"]
    stdout: StdioCollector { id: settingsOutput; waitForEnd: true }
    stderr: StdioCollector { id: settingsErrors; waitForEnd: true }
    onExited: function(code) {
      var next = {}
      if (code === 0) {
        var lines = settingsOutput.text.split("\n")
        for (var i = 0; i < lines.length; ++i) {
          var match = lines[i].trim().match(/^(.+):\s*(enabled|disabled)$/i)
          if (match) next[match[1]] = match[2].toLowerCase() === "enabled"
        }
      }
      root.options = next
      if (code !== 0) root.message = "Could not read settings. " + settingsErrors.text.trim()
    }
  }

  Process {
    id: action
    stdout: StdioCollector { id: actionOutput; waitForEnd: true }
    stderr: StdioCollector { id: actionErrors; waitForEnd: true }
    onExited: function(code) {
      root.message = code === 0 ? "Updated." : "Action failed: " + (actionErrors.text.trim() || actionOutput.text.trim() || "Command timed out or failed.")
      root.refresh()
    }
  }

  Component.onCompleted: refresh()
  Timer {
    interval: 10000
    running: true
    repeat: true
    onTriggered: root.refresh()
  }

  Process {
    id: probe
    command: ["env", "LC_ALL=C", "timeout", "5s", "nordvpn", "status"]
    stdout: StdioCollector { id: output; waitForEnd: true }
    stderr: StdioCollector { id: errors; waitForEnd: true }
    onExited: function(code) {
      var text = output.text.replace(/\x1b\[[0-9;]*[A-Za-z]/g, "").trim()
      var match = text.match(/(?:^|\n)Status:\s*(Connected|Disconnected|Connecting|Disconnecting)\s*(?:\n|$)/i)
      root.status = code === 0 && match ? match[1] : "Unavailable"
      var cityMatch = text.match(/(?:^|\n)City:[ \t]*([^\r\n]+)/i)
      root.city = root.status.toLowerCase() === "connected" && cityMatch ? cityMatch[1].trim() : ""
      root.details = root.status === "Unavailable"
        ? "NordVPN status unavailable. " + (errors.text.trim() || text || "The status command failed or timed out.")
        : text
    }
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    labelText: "NordVPN: " + root.status
    tooltipText: root.opened ? "" : root.details + "\nClick for connection and settings"
    onPressed: function(b) {
      if (b === Qt.LeftButton) root.toggle()
      else root.refresh()
    }
  }

  PopupCard {
    id: menu
    anchorItem: button
    owner: root
    bar: root.bar
    open: root.opened
    contentWidth: menu.fittedContentWidth(Style.space(360))
    contentHeight: menu.fittedContentHeight(rows.implicitHeight)

    Column {
      id: rows
      width: parent.width
      spacing: Style.space(8)
      Text {
        width: parent.width
        text: "NordVPN · " + root.status
        color: root.bar ? root.bar.foreground : "white"
        font.family: Style.font.family
        font.pixelSize: Style.font.subtitle
        font.bold: true
      }
      Text {
        width: parent.width
        visible: root.status.toLowerCase() === "connected"
        text: "City: " + (root.city || "Unavailable")
        textFormat: Text.PlainText
        wrapMode: Text.WordWrap
        color: root.bar ? root.bar.foreground : "white"
        font.family: Style.font.family
        font.pixelSize: Style.font.body
      }
      PopupMenuRow {
        text: action.running ? "Applying…" : root.status === "Connected" ? "Disconnect" : "Connect"
        enabled: !root.busy && (root.status === "Connected" || root.status === "Disconnected")
        opacity: enabled ? 1 : 0.5
        onTriggered: root.runAction([root.status === "Connected" ? "disconnect" : "connect"])
      }
      Repeater {
        model: root.settingRows
        delegate: Toggle {
          required property var modelData
          width: rows.width
          label: modelData.label
          description: modelData.detail
          checked: root.options[modelData.key] === true
          enabled: !root.busy && root.options[modelData.key] !== undefined
          opacity: enabled ? 1 : 0.5
          onClicked: root.runAction(["set", modelData.command, checked ? "off" : "on"])
        }
      }
      Text {
        width: parent.width
        visible: text !== ""
        text: root.message
        textFormat: Text.PlainText
        wrapMode: Text.Wrap
        color: root.bar ? root.bar.foreground : "white"
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
      }
    }
  }

}
