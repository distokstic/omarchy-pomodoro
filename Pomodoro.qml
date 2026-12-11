import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons
import qs.Ui

Item {
  id: root

  // Settings live in config.json beside this file and apply on save, no restart.
  property var cfg: ({})
  readonly property int workSecs: Math.max(1, Number(cfg.workMinutes) || 25) * 60
  readonly property int breakSecs: Math.max(1, Number(cfg.breakMinutes) || 5) * 60
  readonly property real uiScale: Math.min(4, Math.max(0.3, Number(cfg.scale) || 1))
  readonly property var presets: ["top-left", "top", "top-right", "bottom-right", "bottom", "bottom-left", "center"]
  // config.json sets it on load; the move keybind overrides it until the next save of that file.
  property string position: "bottom-right"
  readonly property int margin: Math.max(0, Number(cfg.margin) || 24)
  readonly property real bgOpacity: Math.min(1, Math.max(0, cfg.opacity === undefined ? 0.45 : Number(cfg.opacity)))

  // A fresh timer follows duration changes; a started one keeps its time.
  property bool fresh: true
  onWorkSecsChanged: if (fresh && isWork) secsLeft = workSecs
  onBreakSecsChanged: if (fresh && !isWork) secsLeft = breakSecs

  property bool isWork: true
  property bool ticking: false
  property bool isHidden: false
  property int secsLeft: workSecs

  readonly property string clock: {
    var m = Math.floor(secsLeft / 60), s = secsLeft % 60
    return (m < 10 ? "0" : "") + m + ":" + (s < 10 ? "0" : "") + s
  }

  function toggle() { fresh = false; ticking = !ticking }
  function reset() { fresh = true; ticking = false; isWork = true; secsLeft = workSecs }
  function move() {
    position = presets[(presets.indexOf(position) + 1) % presets.length]
  }
  function skip() { isWork = !isWork; secsLeft = isWork ? workSecs : breakSecs }

  Timer {
    interval: 1000
    repeat: true
    running: root.ticking
    onTriggered: {
      if (--root.secsLeft > 0) return
      root.skip()
      Quickshell.execDetached(["notify-send", "Pomodoro", root.isWork ? "Back to work" : "Break time"])
    }
  }

  FileView {
    id: configFile
    path: Qt.resolvedUrl("config.json").toString().replace("file://", "")
    watchChanges: true
    onFileChanged: reload()
    onLoaded: {
      try {
        root.cfg = JSON.parse(text())
        root.position = String(root.cfg.position || "bottom-right")
      } catch (e) { console.warn("pomodoro config.json:", e) }
    }
  }

  ShellIpc {
    target: "pomodoro"
    function toggle(): string { root.toggle(); return "ok" }
    function reset(): string { root.reset(); return "ok" }
    function move(): string { root.move(); return "ok" }
    function skip(): string { root.skip(); return "ok" }
    function hide(): string { root.isHidden = !root.isHidden; return "ok" }
    function ping(): string { return "ok" }
  }

  PanelWindow {
    visible: !root.isHidden
    color: "transparent"
    anchors {
      top: root.position.indexOf("top") >= 0
      bottom: root.position.indexOf("bottom") >= 0
      left: root.position.indexOf("left") >= 0
      right: root.position.indexOf("right") >= 0
    }
    margins { top: root.margin; bottom: root.margin; left: root.margin; right: root.margin }
    implicitWidth: card.width
    implicitHeight: card.height
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.namespace: "omarchy-pomodoro"
    mask: Region {}  // click-through

    Rectangle {
      id: card
      width: label.implicitWidth + 40 * root.uiScale
      height: label.implicitHeight + 20 * root.uiScale
      color: Util.alpha(Commons.Color.background, root.bgOpacity)
      border.width: 1
      border.color: Util.alpha(root.isWork ? Commons.Color.accent : Commons.Color.popups.text, 0.5)

      Text {
        id: label
        anchors.centerIn: parent
        textFormat: Text.PlainText
        text: root.clock
        opacity: root.ticking ? 1 : 0.55
        color: root.isWork ? Commons.Color.accent : Commons.Color.popups.text
        font.family: Style.font.family
        font.pixelSize: Style.font.displayLarge * 1.6 * root.uiScale
        font.bold: true
      }
    }
  }
}
