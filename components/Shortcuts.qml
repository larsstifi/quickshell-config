import Quickshell
import Quickshell.Hyprland
import qs.services

Scope {
  GlobalShortcut {
    name: "launcher"
    onPressed: Launcher.toggle()
  }
  GlobalShortcut {
    name: "wallpaper"
    onPressed: WallpaperPicker.toggle()
  }
  GlobalShortcut {
    name: "nightlight"
    onPressed: NightLight.toggle()
  }
}
