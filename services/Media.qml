pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Singleton {
  // prefer whatever is playing, otherwise the first player
  readonly property var player: {
    const ps = Mpris.players.values;
    return ps.find(p => p.isPlaying) ?? ps[0] ?? null;
  }
  readonly property string appIcon: {
    if (!player) {
      return "";
    }
    const entry = DesktopEntries.byId(player.desktopEntry) ?? DesktopEntries.byId(player.identity.toLowerCase());
    return Quickshell.iconPath(entry?.icon ?? player.desktopEntry, "audio-x-generic");
  }
}
