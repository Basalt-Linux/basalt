import QtQuick

Rectangle {
    id: root
    property int stage
    color: "#131109"

    Image {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -30
        width: 180
        height: 180
        source: "file:///usr/share/pixmaps/basalt-logo.png"
        fillMode: Image.PreserveAspectFit
        smooth: true
    }

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.verticalCenter
        anchors.topMargin: 90
        width: 220
        height: 6
        radius: 3
        color: "#3A332A"

        Rectangle {
            width: parent.width * Math.min(1, Math.max(0.08, root.stage / 6))
            height: parent.height
            radius: 3
            color: "#FF5A00"
            Behavior on width { NumberAnimation { duration: 300 } }
        }
    }
}
