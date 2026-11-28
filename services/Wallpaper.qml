pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
  id: root

  readonly property string linkPath: Quickshell.env("HOME") + "/.config/hypr/wallpaper.png"
  readonly property string script: Quickshell.env("HOME") + "/.config/hypr/setwallpaper.sh"
  property string currentPath: ""

  function set(path) {
    Quickshell.execDetached(["sh", root.script, path]);
    root.currentPath = path;
  }

  // read the wallpaper that was set before the shell started (once, on creation)
  Process {
    running: true
    command: ["readlink", "-f", root.linkPath]
    stdout: StdioCollector {
      onStreamFinished: root.currentPath = text.trim()
    }
  }
}
