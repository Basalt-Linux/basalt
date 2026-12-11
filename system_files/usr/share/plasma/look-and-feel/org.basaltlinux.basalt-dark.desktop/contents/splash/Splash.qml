import QtQuick

Rectangle {
    id: root
    property int stage
    color: "#131109"

    Image {
        anchors.centerIn: parent
        width: 160
        height: 160
        source: "file:///usr/share/pixmaps/basalt-logo.png"
        fillMode: Image.PreserveAspectFit
        smooth: true
    }

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.verticalCenter
        anchors.topMargin: 110
        width: 120
        height: 4
        radius: 2
        color: "#FF5A00"
        opacity: 0.35 + (root.stage / 6) * 0.65
    }
}
