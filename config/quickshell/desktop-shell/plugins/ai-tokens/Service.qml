import QtQuick
import Quickshell
import Quickshell.Io

Item {
  id: root

  property var pluginRegistry: null
  property var summary: null
  property string status: "Loading Codex usage…"

  Process {
    id: collector
    command: ["python3", "-B", Quickshell.shellDir + "/plugins/ai-tokens/usage.py"]
    stdout: StdioCollector {
      onStreamFinished: {
        if (!text.trim()) return
        root.summary = JSON.parse(text)
        root.status = root.summary ? "" : "No local Codex session logs"
      }
    }

    onExited: function(exitCode) {
      if (exitCode === 0) return
      root.summary = null
      root.status = "Codex usage unavailable"
    }
  }

  Timer {
    interval: 300000
    running: root.pluginRegistry ? root.pluginRegistry.inBar("dotfiles.ai-tokens") : false
    triggeredOnStart: true
    repeat: true
    onTriggered: collector.running = true
  }
}
