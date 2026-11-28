import QtQuick
import QtQuick.Shapes
import Quickshell
import qs.services

PopupWindow {
  id: root

  // --- configuration ---
  required property Item trigger                      // the button this popup belongs to
  property Item bar: trigger.QsWindow.window?.contentItem ?? null
  property int align: Qt.AlignHCenter                 // Qt.AlignLeft, Qt.AlignHCenter, Qt.AlignRight
  property int padding: 10
  property int ear: 10                                // radius of the inverted top corners
  property int cornerRadius: Theme.boxRadius          // radius of the bottom corners
  property int closeDelay: 200
  property int duration: 220                          // roll in/out animation
  default property alias content: inner.data

  // --- hover / open state ---
  readonly property bool hovered: popHover.hovered
  readonly property bool wantOpen: (trigger.hovered ?? false) || popHover.hovered
  property bool open: false

  // 0 = rolled in, 1 = fully rolled out
  property real progress: open ? 1 : 0
  Behavior on progress {
    NumberAnimation {
      duration: root.duration
      easing.type: Easing.OutCubic
    }
  }

  onWantOpenChanged: {
    if (wantOpen) {
      closeTimer.stop();
      open = true;
    } else {
      closeTimer.restart();
    }
  }

  Timer {
    id: closeTimer
    interval: root.closeDelay
    onTriggered: root.open = false
  }

  // --- window: always full size, only the visible part animates ---
  visible: (open || progress > 0) && bar !== null
  color: "transparent"

  readonly property Item contentItem: inner.children.length > 0 ? inner.children[0] : null
  readonly property real contentWidth: contentItem?.implicitWidth ?? 0
  readonly property real contentHeight: contentItem?.implicitHeight ?? 0

  readonly property real fullHeight: Math.max(contentHeight + padding * 2, ear + cornerRadius)
  implicitWidth: contentWidth + padding * 2 + ear * 2
  implicitHeight: fullHeight

  // --- positioning: flush with the bar, aligned to the trigger ---
  anchor.item: bar
  anchor.edges: {
    if (align === Qt.AlignLeft) {
      return Edges.Bottom | Edges.Left;
    }
    if (align === Qt.AlignRight) {
      return Edges.Bottom | Edges.Right;
    }
    return Edges.Bottom;
  }
  anchor.gravity: {
    if (align === Qt.AlignLeft) {
      return Edges.Bottom | Edges.Right;
    }
    if (align === Qt.AlignRight) {
      return Edges.Bottom | Edges.Left;
    }
    return Edges.Bottom;
  }
  anchor.onAnchoring: {
    const p = trigger.mapToItem(bar, 0, 0);
    // widen by the ears so the popup body lines up with the trigger
    anchor.rect = Qt.rect(p.x - ear, 0, trigger.width + ear * 2, bar.height);
  }

  // --- visuals ---
  Item {
    id: body
    anchors.fill: parent
    opacity: Theme.opacity      // match the bar's group opacity
    layer.enabled: true
    visible: root.visible

    HoverHandler {
      id: popHover
    }

    // the part that rolls out from under the bar
    Item {
      id: reveal
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.top: parent.top
      height: root.fullHeight * root.progress
      clip: true

      Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
          id: path
          readonly property real w: reveal.width
          readonly property real h: reveal.height
          // shrink the radii while the shape is still short, so the path never folds over
          readonly property real r: Math.min(root.ear, h)
          readonly property real c: Math.max(0, Math.min(root.cornerRadius, h - r))

          fillColor: Theme.backgroundLight
          strokeWidth: -1
          startX: 0
          startY: 0

          // left ear (concave)
          PathArc {
            x: path.r
            y: path.r
            radiusX: path.r
            radiusY: path.r
          }
          PathLine {
            x: path.r
            y: path.h - path.c
          }
          // bottom-left corner
          PathArc {
            x: path.r + path.c
            y: path.h
            radiusX: path.c
            radiusY: path.c
            direction: PathArc.Counterclockwise
          }
          PathLine {
            x: path.w - path.r - path.c
            y: path.h
          }
          // bottom-right corner
          PathArc {
            x: path.w - path.r
            y: path.h - path.c
            radiusX: path.c
            radiusY: path.c
            direction: PathArc.Counterclockwise
          }
          PathLine {
            x: path.w - path.r
            y: path.r
          }
          // right ear (concave)
          PathArc {
            x: path.w
            y: 0
            radiusX: path.r
            radiusY: path.r
          }
          PathLine {
            x: 0
            y: 0
          }
        }
      }

      // content slides down together with the bottom edge
      Item {
        id: inner
        x: root.ear + root.padding
        y: root.padding - root.fullHeight * (1 - root.progress)
      }
    }
  }
}
