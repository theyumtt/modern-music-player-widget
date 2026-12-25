import QtQuick

Item {
    id: eqRoot

    property bool playing: false
    property color barColor: "#FFFFFF"
    property int barWidth: 2
    property int barSpacing: 2

    implicitWidth: barWidth * 3 + barSpacing * 2
    implicitHeight: 12

    Row {
        anchors.centerIn: parent
        height: eqRoot.height
        spacing: eqRoot.barSpacing

        Repeater {
            model: [
                { minH: 0.25, maxH: 0.92, dur: 420 },
                { minH: 0.35, maxH: 1.00, dur: 340 },
                { minH: 0.20, maxH: 0.80, dur: 490 }
            ]

            delegate: Item {
                required property var modelData
                width: eqRoot.barWidth
                height: eqRoot.height

                Rectangle {
                    id: barRect
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: Math.max(2, parent.height * (eqRoot.playing ? modelData.minH : 0.22))
                    radius: width / 2
                    color: eqRoot.barColor

                    SequentialAnimation on height {
                        running: eqRoot.playing && eqRoot.visible
                        loops: Animation.Infinite

                        NumberAnimation {
                            from: Math.max(2, eqRoot.height * modelData.minH)
                            to: Math.max(3, eqRoot.height * modelData.maxH)
                            duration: modelData.dur
                            easing.type: Easing.InOutSine
                        }
                        NumberAnimation {
                            from: Math.max(3, eqRoot.height * modelData.maxH)
                            to: Math.max(2, eqRoot.height * modelData.minH)
                            duration: modelData.dur
                            easing.type: Easing.InOutSine
                        }
                    }
                }
            }
        }
    }
}
