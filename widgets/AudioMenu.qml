import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.components
import qs.services
import qs.widgets

RowLayout {
  id: root
  spacing: 4
  readonly property bool musicPlaying: Media.player?.isPlaying ?? false

  BarButton {
    id: mediaBtn
    IconImage {
      visible: Media.player !== null
      source: Media.appIcon
      implicitSize: 16
    }

    Label {
      visible: Media.player !== null
      text: (Media.player?.trackArtist ? Media.player.trackArtist + " – " : "") + (Media.player?.trackTitle ?? "")
      Layout.maximumWidth: 150
      elide: Text.ElideRight
    }

    Bongocat {}
  }

  BarPopup {
    trigger: mediaBtn
    MediaPane{

    }

  }

  IconButton {
    visible: Media.player?.canGoPrevious ?? false
    icon: "\uf048"
    onClicked: Media.player.previous()
  }

  IconButton {
    visible: Media.player !== null
    icon: root.musicPlaying ? "\uf04c" : "\uf04b"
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
