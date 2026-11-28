pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.widgets

Singleton {
  id: root
  property bool open: false
  property ShellScreen screen: null

  function toggle() {
    if (!open) {
      const name = Hyprland.focusedMonitor?.name;
      screen = Quickshell.screens.find(s => s.name === name) ?? Quickshell.screens[0];
    }
    open = !open;
  }

  LazyLoader {
    active: root.open

    PanelWindow {
      id: win
      screen: root.screen
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
      anchors {
        top: true
        bottom: true
        left: true
        right: true
      }
      color: "transparent"

      MouseArea {
        anchors.fill: parent
        onClicked: event => {
          const p = mapToItem(view, event.x, event.y);
          if (!view.contains(p)) {
            root.open = false;
          }
        }
      }

      WallpaperPickerView {
        id: view
        anchors.centerIn: parent
        onCloseRequested: root.open = false
      }
    }
  }
}
