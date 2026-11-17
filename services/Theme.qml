// services/Theme.qml
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
  id: root

  // core
  property color background: "#1a1b26"
  property color backgroundLight: Qt.lighter(root.background, 2)
  property color backgroundDark: Qt.darker(root.background, 1.5)
  property color foreground: "#a9b1d6"
  property color muted: "#565f89"      // color8
  property color emphasis: "#c0caf5"   // color15

  // semantic
  property color error: "#f7768e"      // color1
  property color success: "#9ece6a"    // color2
  property color warning: "#e0af68"    // color3
  property color accent: "#7aa2f7"     // color4
  property color secondary: "#bb9af7"  // color5
  property color info: "#7dcfff"       // color6
  property color active: "#bb9af7"     // color5, distinct from accent

  property var colors: ({})
  property string font: "JetBrainsMono Nerd Font Propo"

  property var opacity: 1.0
  property var boxRadius: 12

  FileView {
    id: walFile
    path: Quickshell.env("HOME") + "/.cache/wal/colors.json"
    watchChanges: true
    onFileChanged: reload()
    onLoaded: root.applyColors(text())
  }

  function applyColors(raw) {
    try {
      const data = JSON.parse(raw);
      const c = data.colors;
      root.background = data.special.background;
      root.foreground = data.special.foreground;
      root.muted = c.color8;
      root.emphasis = c.color15;
      root.error = c.color1;
      root.success = c.color2;
      root.warning = c.color3;
      root.accent = c.color4;
      root.secondary = c.color5;
      root.info = c.color6;
      root.active = c.color5;
      root.colors = c;
    } catch (e) {
      console.warn("Theme: failed to parse wal colors:", e);
    }
  }
}
