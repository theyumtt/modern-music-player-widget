import QtQuick
import org.kde.plasma.components as PlasmaComponents3

Item {
    id: root

    property alias text: label.text
    property alias font: label.font
    property alias color: label.color
    property bool scrollingEnabled: false
    property int horizontalAlignment: Text.AlignLeft
    property bool shadowEnabled: false

    readonly property bool needsScroll: scrollingEnabled && label.implicitWidth > width && width > 0
    readonly property real overflowDistance: Math.max(0, label.implicitWidth - width)

    clip: true
    implicitWidth: label.implicitWidth
    implicitHeight: label.implicitHeight

    PlasmaComponents3.Label {
        id: label
        x: 0
        width: root.needsScroll ? implicitWidth : root.width
        height: root.height
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: root.needsScroll ? Text.AlignLeft : root.horizontalAlignment
        elide: root.needsScroll ? Text.ElideNone : Text.ElideRight
        maximumLineCount: 1
        textFormat: Text.PlainText
        style: root.shadowEnabled ? Text.Raised : Text.Normal
        styleColor: Qt.rgba(0, 0, 0, 0.72)
    }

    SequentialAnimation {
        id: scrollAnim
        running: root.needsScroll && root.visible
        loops: Animation.Infinite

        PauseAnimation { duration: 1500 }
        NumberAnimation {
            target: label
            property: "x"
            from: 0
            to: -root.overflowDistance
            duration: Math.max(1200, root.overflowDistance * 28)
            easing.type: Easing.InOutSine
        }
        PauseAnimation { duration: 1500 }
        NumberAnimation {
            target: label
            property: "x"
            from: -root.overflowDistance
            to: 0
            duration: Math.max(1000, root.overflowDistance * 20)
            easing.type: Easing.InOutSine
        }

        onRunningChanged: {
            if (!running) {
                label.x = 0;
            }
        }
    }

    onTextChanged: {
        scrollAnim.stop();
        label.x = 0;
        if (root.needsScroll && root.visible) {
            scrollAnim.start();
        }
    }
}
