import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "dotfiles.ai-tokens"

  readonly property var usage: bar?.shell?.firstPartyServiceFor(moduleName)
  readonly property bool tooltipHovered: hover.hovered
  readonly property var summary: usage ? usage.summary : null
  readonly property real total: summary ? summary.input + summary.output + summary.cached : 0
  readonly property string tooltip: {
    if (!summary) return usage ? usage.status : "Loading Codex usage…"
    var details = "Codex tokens today: " + total.toLocaleString(Qt.locale(), "f", 0)
      + "\nInput: " + summary.input.toLocaleString(Qt.locale(), "f", 0)
      + "\nCached: " + summary.cached.toLocaleString(Qt.locale(), "f", 0)
      + "\nOutput: " + summary.output.toLocaleString(Qt.locale(), "f", 0)
    return summary.complete ? details : details + "\nSome session logs could not be fully read"
  }

  implicitWidth: vertical ? barSize : label.implicitWidth + Style.space(12)
  implicitHeight: vertical ? Math.max(barSize, label.implicitHeight) : barSize

  Text {
    id: label
    anchors.centerIn: parent
    horizontalAlignment: Text.AlignHCenter
    text: "AI" + (root.vertical ? "\n" : " ") + (root.summary ? root.compact(root.total) : "—")
    color: root.bar ? root.bar.barForeground : Commons.Color.foreground
    font.family: root.bar ? root.bar.fontFamily : Style.font.family
    font.pixelSize: root.vertical ? Style.font.caption : Style.font.body
  }

  HoverHandler {
    id: hover
    onHoveredChanged: {
      if (!root.bar) return
      if (hovered) root.bar.showTooltip(root, root.tooltip)
      else root.bar.hideTooltip(root)
    }
  }

  onTooltipChanged: {
    if (hover.hovered && bar) bar.showTooltip(root, tooltip)
  }

  function compact(count) {
    if (count < 1000) return String(count)
    if (count < 1000000) return Number((count / 1000).toFixed(1)) + "k"
    if (count < 1000000000) return (count / 1000000).toFixed(1) + "M"
    return (count / 1000000000).toFixed(1) + "B"
  }
}
