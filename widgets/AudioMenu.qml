import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services

RowLayout {
  spacing: 4
  readonly property bool musicPlaying: Media.player?.isPlaying ?? false

  ImageButton {
    visible: Media.player !== null
    source: Media.appIcon
    onClicked: Media.player.raise()    // bring the app's window to front
  }

  Label {
    visible: Media.player !== null
    text: (Media.player?.trackArtist ? Media.player.trackArtist + " – " : "") + (Media.player?.trackTitle ?? "")
    elide: Text.ElideRight
    Layout.maximumWidth: 200
  }

  Bongocat {}

  IconButton {
    visible: Media.player?.canGoPrevious ?? false
    icon: "\uf048"
    onClicked: Media.player.previous()
  }

  IconButton {
    visible: Media.player !== null
    icon: musicPlaying ? "\uf04c" : "\uf04b"
    onClicked: Media.player.togglePlaying()
  }

  IconButton {
    visible: Media.player?.canGoNext ?? false
    icon: "\uf051"
    onClicked: Media.player.next()
  }

  // scroll anywhere on the widget to change volume
  WheelHandler {
    onWheel: event => Audio.setVolume(Audio.volume + (event.angleDelta.y > 0 ? 0.05 : -0.05))
  }
}
