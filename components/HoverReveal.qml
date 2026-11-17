import QtQuick

// `trigger` is always visible; the default children slide out on hover.
// The revealed row keeps its natural width while a clipping Item animates,
// so nothing squashes during the animation.
Item {
  id: root
  default property alias content: revealed.data
  property alias trigger: triggerSlot.data
  property bool keepOpen: false          // e.g. slider.dragging
  property bool revealLeft: true         // grow towards the left
  property int spacing: 2
  property int duration: 200
  readonly property bool expanded: hover.hovered || root.keepOpen

  implicitWidth: row.implicitWidth
  implicitHeight: row.implicitHeight

  // covers the whole widget, so it stays open while the cursor moves onto the content
  HoverHandler {
    id: hover
  }

  Row {
    id: row
    spacing: root.spacing
    layoutDirection: root.revealLeft ? Qt.RightToLeft : Qt.LeftToRight

    Row {
      id: triggerSlot
      spacing: root.spacing
      layoutDirection: row.layoutDirection
    }

    Item {
      id: clipper
      width: root.expanded ? revealed.implicitWidth : 0
      height: revealed.implicitHeight
      clip: true
      visible: width > 0

      Behavior on width {
        NumberAnimation {
          duration: root.duration
          easing.type: Easing.OutCubic
        }
      }

      Row {
        id: revealed
        spacing: root.spacing
        layoutDirection: row.layoutDirection
        // slide out from the trigger's side
        anchors.right: root.revealLeft ? parent.right : undefined
        anchors.left: root.revealLeft ? undefined : parent.left
      }
    }
  }
}
