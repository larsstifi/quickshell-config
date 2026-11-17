import QtQuick
import qs.services

Item {
  id: root
  implicitWidth: 26
  implicitHeight: 26
  visible: Media.player !== null

  readonly property bool musicPlaying: Media.player?.isPlaying ?? false

  AnimatedImage {
    id: cat
    anchors.fill: parent
    source: Qt.resolvedUrl("../assets/vibecat.gif")
    fillMode: Image.PreserveAspectFit
    smooth: false
    playing: root.musicPlaying
  }

  onMusicPlayingChanged: {
    if (!musicPlaying) {
      cat.currentFrame = 0;
    }
  }

  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    onClicked: Media.player.togglePlaying()
  }
}
