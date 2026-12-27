import QtQuick
import QtQuick.Shapes

Shape {
  id: ring
  required property color tint
  width: 36
  height: 36

  ShapePath {
    strokeWidth: 3
    strokeColor: Qt.rgba(ring.tint.r, ring.tint.g, ring.tint.b, 0.15)
    fillColor: "transparent"
    PathAngleArc {
      centerX: 18
      centerY: 18
      radiusX: 15
      radiusY: 15
      startAngle: 0
      sweepAngle: 360
    }
  }
  ShapePath {
    strokeWidth: 3
    strokeColor: ring.tint
    fillColor: "transparent"
    capStyle: ShapePath.RoundCap
    PathAngleArc {
      centerX: 18
      centerY: 18
      radiusX: 15
      radiusY: 15
      startAngle: -90
      sweepAngle: 110
    }
  }
  RotationAnimation on rotation {
    running: ring.visible
    from: 0
    to: 360
    duration: 1000
    loops: Animation.Infinite
  }
}
