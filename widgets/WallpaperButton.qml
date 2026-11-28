import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services
import qs.components

IconButton {
  id: btn
  icon: "\uf03e"
  onClicked: WallpaperPicker.toggle()
}
