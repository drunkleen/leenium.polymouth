import QtQuick
import QtQuick.Shapes

Shape {
  id: ring
  required property color tint
  width: 42
  height: 42

  ShapePath {
    strokeWidth: 3.5
    strokeColor: Qt.rgba(ring.tint.r, ring.tint.g, ring.tint.b, 0.15)
    fillColor: "transparent"
    PathAngleArc {
      centerX: 21
      centerY: 21
      radiusX: 17.5
      radiusY: 17.5
      startAngle: 0
      sweepAngle: 360
    }
  }
  ShapePath {
    strokeWidth: 3.5
    strokeColor: ring.tint
    fillColor: "transparent"
    capStyle: ShapePath.RoundCap
    PathAngleArc {
      centerX: 21
      centerY: 21
      radiusX: 17.5
      radiusY: 17.5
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
