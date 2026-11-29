import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import QtQuick.Window
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami
import "Translations.js" as T

Item {
    id: fullRoot

    required property var mainRoot

    readonly property bool isTransparentMode: Plasmoid.configuration.transparentBackground
    readonly property real bgAlpha: Math.max(0.0, Math.min(1.0, Plasmoid.configuration.backgroundOpacity / 100.0))
    readonly property int cardRadius: Math.max(0, Plasmoid.configuration.cornerRadius)
    readonly property bool useBlurBg: Plasmoid.configuration.useBlurredBackground
                                      && mainRoot.hasPlayer
                                      && bgArtImage.status === Image.Ready
    readonly property color fgColor: useBlurBg ? "#FFFFFF" : Kirigami.Theme.textColor
    readonly property color fgMutedColor: useBlurBg ? Qt.rgba(1, 1, 1, 0.72) : Qt.alpha(Kirigami.Theme.textColor, 0.68)
    readonly property color accentColor: useBlurBg ? "#FFFFFF" : Kirigami.Theme.highlightColor
    readonly property color subtleBgColor: useBlurBg ? Qt.rgba(1, 1, 1, 0.14) : Qt.alpha(Kirigami.Theme.textColor, 0.08)
    readonly property color subtleHoverColor: useBlurBg ? Qt.rgba(1, 1, 1, 0.24) : Qt.alpha(Kirigami.Theme.textColor, 0.14)

    // Constant dimensions independent of song metadata so the box never resizes or clips
    Layout.minimumWidth: Kirigami.Units.gridUnit * 15
    Layout.minimumHeight: Kirigami.Units.gridUnit * 17
    Layout.preferredWidth: Kirigami.Units.gridUnit * 18
    Layout.preferredHeight: Kirigami.Units.gridUnit * 18
    implicitWidth: Layout.preferredWidth
    implicitHeight: Layout.preferredHeight

    // Sync Plasma panel popup window background SVG & KWin blur with Transparent Background setting
    property string savedPopupBgPath: ""
    property bool popupUsesSiblingFade: false
    property real popupLeftPad: 0
    property real popupRightPad: 0
    property real popupTopPad: 0
    property real popupBottomPad: 0

    function isAncestorOfFullRoot(item) {
        var cur = fullRoot;
        while (cur) {
            if (cur === item) return true;
            cur = cur.parent;
        }
        return false;
    }

    function applyPopupTransparency() {
        if (!mainRoot.inPanel) return;
        var win = Window.window;
        if (!win || !win.contentItem) return;

        // Track popup paddings so customBgRect can cover edge-to-edge when needed
        popupLeftPad = win.leftPadding !== undefined ? win.leftPadding : 0;
        popupRightPad = win.rightPadding !== undefined ? win.rightPadding : 0;
        popupTopPad = win.topPadding !== undefined ? win.topPadding : 0;
        popupBottomPad = win.bottomPadding !== undefined ? win.bottomPadding : 0;

        // Ensure StandardBackground so KWin frosted-glass blur behind stays enabled
        if (win.backgroundHints !== undefined && fullRoot.isTransparentMode) {
            win.backgroundHints = PlasmaCore.Types.StandardBackground;
        }

        // 1. Hide/show the 1px separator line inside appletParent (win.mainItem)
        if (win.mainItem && win.mainItem.children) {
            var mainKids = win.mainItem.children;
            for (var s = 0; s < mainKids.length; s++) {
                var sk = mainKids[s];
                if (sk && sk.imagePath !== undefined && sk.imagePath === "widgets/line") {
                    sk.visible = !fullRoot.isTransparentMode;
                }
            }
        }

        // 2. Find PlasmaWindow's FrameSvgItem background (sibling or ancestor of mainItem)
        var candidates = [];
        var cur = fullRoot.parent;
        var depth = 0;
        while (cur && depth < 8) {
            candidates.push(cur);
            cur = cur.parent;
            depth++;
        }
        var winKids = win.contentItem.children;
        for (var i = 0; i < winKids.length; i++) {
            if (candidates.indexOf(winKids[i]) === -1) {
                candidates.push(winKids[i]);
            }
        }

        var usedSibling = false;
        for (var j = 0; j < candidates.length; j++) {
            var item = candidates[j];
            if (!item || item.imagePath === undefined) continue;
            var p = String(item.imagePath);
            var isBg = p.indexOf("background") !== -1 || (p === "" && savedPopupBgPath.length > 0);
            if (!isBg) continue;

            if (p.indexOf("background") !== -1 && savedPopupBgPath.length === 0) {
                savedPopupBgPath = p;
            }

            if (!isAncestorOfFullRoot(item) && item !== win.mainItem) {
                // Sibling FrameSvgItem: keep imagePath so KWin frosted-glass blur stays active,
                // and adjust only the SVG opacity!
                if (p === "" && savedPopupBgPath.length > 0) {
                    item.imagePath = savedPopupBgPath;
                }
                item.opacity = fullRoot.isTransparentMode ? fullRoot.bgAlpha : 1.0;
                usedSibling = true;
            } else {
                // Ancestor FrameSvgItem: cannot lower opacity without fading children,
                // so clear imagePath and let customBgRect draw the translucent card.
                if (fullRoot.isTransparentMode) {
                    item.imagePath = "";
                } else if (savedPopupBgPath.length > 0) {
                    item.imagePath = savedPopupBgPath;
                }
            }
        }
        popupUsesSiblingFade = usedSibling;
    }

    onIsTransparentModeChanged: Qt.callLater(applyPopupTransparency)
    onBgAlphaChanged: Qt.callLater(applyPopupTransparency)
    onVisibleChanged: {
        if (visible) {
            Qt.callLater(applyPopupTransparency);
        }
    }
    Window.onWindowChanged: Qt.callLater(applyPopupTransparency)
    Component.onCompleted: Qt.callLater(applyPopupTransparency)

    // Wheel interaction on entire card
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.NoButton
        onWheel: function(wheel) {
            mainRoot.handleWheel(wheel.angleDelta.y);
            wheel.accepted = true;
        }
    }

    // Custom translucent background (Desktop, or Panel Popup when FrameSvgItem is an ancestor)
    Rectangle {
        id: customBgRect
        anchors.fill: parent
        anchors.leftMargin: mainRoot.inPanel ? -fullRoot.popupLeftPad : 0
        anchors.rightMargin: mainRoot.inPanel ? -fullRoot.popupRightPad : 0
        anchors.topMargin: mainRoot.inPanel ? -fullRoot.popupTopPad : 0
        anchors.bottomMargin: mainRoot.inPanel ? -fullRoot.popupBottomPad : 0
        visible: fullRoot.isTransparentMode && !fullRoot.useBlurBg && !(mainRoot.inPanel && fullRoot.popupUsesSiblingFade)
        radius: fullRoot.cardRadius
        color: Qt.alpha(Kirigami.Theme.backgroundColor, fullRoot.bgAlpha)
        border.width: fullRoot.bgAlpha > 0.02 ? 1 : 0
        border.color: Qt.alpha(Kirigami.Theme.textColor, Math.min(0.16, fullRoot.bgAlpha * 0.30))
    }

    // Optional blurred album art background
    Item {
        id: blurContainer
        anchors.fill: parent
        visible: fullRoot.useBlurBg
        opacity: fullRoot.isTransparentMode ? fullRoot.bgAlpha : 1.0

        Image {
            id: bgArtImage
            anchors.fill: parent
            source: mainRoot.artUrl
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            smooth: true
            visible: false
            sourceSize.width: 256
            sourceSize.height: 256
        }

        Rectangle {
            id: bgMask
            anchors.fill: parent
            radius: fullRoot.cardRadius
            visible: false
            layer.enabled: true
        }

        Item {
            id: blurredLayer
            anchors.fill: parent
            visible: false
            layer.enabled: true

            MultiEffect {
                anchors.fill: parent
                source: bgArtImage
                blurEnabled: true
                blur: 1.0
                blurMax: 64
                saturation: 0.25
            }

            Rectangle {
                anchors.fill: parent
                color: Qt.rgba(0, 0, 0, Math.max(0.2, Math.min(0.85, Plasmoid.configuration.blurDimOpacity / 100.0)))
            }
        }

        MultiEffect {
            anchors.fill: parent
            source: blurredLayer
            maskEnabled: true
            maskSource: bgMask
        }
    }

    // Main centered content
    ColumnLayout {
        id: mainLayout
        anchors.fill: parent
        anchors.margins: Kirigami.Units.largeSpacing
        spacing: Kirigami.Units.mediumSpacing

        // Top vertical centering spacer
        Item { Layout.fillHeight: true }

        // Idle state (no active non-ignored player)
        ColumnLayout {
            visible: !mainRoot.hasPlayer
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignCenter
            spacing: Kirigami.Units.smallSpacing

            Rectangle {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: Kirigami.Units.iconSizes.large + Kirigami.Units.largeSpacing
                Layout.preferredHeight: Layout.preferredWidth
                radius: width / 2
                color: Qt.alpha(Kirigami.Theme.textColor, 0.07)

                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: Kirigami.Units.iconSizes.medium
                    height: width
                    source: "audio-x-generic"
                    opacity: 0.65
                }
            }

            PlasmaComponents3.Label {
                Layout.alignment: Qt.AlignHCenter
                horizontalAlignment: Text.AlignHCenter
                text: T.tr("no_media", mainRoot.lang)
                font.weight: Font.Medium
                font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.05
                opacity: 0.85
            }

            PlasmaComponents3.Label {
                Layout.alignment: Qt.AlignHCenter
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                text: T.tr("no_media_hint", mainRoot.lang)
                font.pointSize: Kirigami.Theme.smallFont.pointSize
                opacity: 0.55
            }
        }

        // Player switcher (centered, only visible when 2+ non-ignored players exist)
        Flickable {
            id: playerSwitcherFlick
            visible: mainRoot.hasPlayer && mainRoot.availablePlayers.length > 1
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: Math.min(parent.width, switcherRow.implicitWidth)
            Layout.preferredHeight: switcherRow.implicitHeight
            contentWidth: switcherRow.implicitWidth
            contentHeight: switcherRow.implicitHeight
            clip: true
            flickableDirection: Flickable.HorizontalFlick
            boundsBehavior: Flickable.StopAtBounds

            RowLayout {
                id: switcherRow
                spacing: Kirigami.Units.smallSpacing

                // Auto pill
                Rectangle {
                    id: autoPill
                    readonly property bool isSelected: mainRoot.selectedPlayerKey === ""
                    implicitWidth: autoPillRow.implicitWidth + Kirigami.Units.mediumSpacing * 2
                    implicitHeight: Math.max(24, autoPillRow.implicitHeight + 6)
                    radius: height / 2
                    color: isSelected
                           ? (fullRoot.useBlurBg ? Qt.rgba(1, 1, 1, 0.28) : Qt.alpha(Kirigami.Theme.highlightColor, 0.22))
                           : (autoMouse.containsMouse ? fullRoot.subtleHoverColor : fullRoot.subtleBgColor)
                    border.width: isSelected ? 1 : 0
                    border.color: fullRoot.useBlurBg ? Qt.rgba(1, 1, 1, 0.5) : Qt.alpha(Kirigami.Theme.highlightColor, 0.6)

                    RowLayout {
                        id: autoPillRow
                        anchors.centerIn: parent
                        spacing: 4

                        PlasmaComponents3.Label {
                            text: T.tr("auto_player", mainRoot.lang)
                            font.pointSize: Kirigami.Theme.smallFont.pointSize
                            font.weight: autoPill.isSelected ? Font.DemiBold : Font.Normal
                            color: fullRoot.fgColor
                        }
                    }

                    MouseArea {
                        id: autoMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            mainRoot.selectedPlayerKey = "";
                            mainRoot.refreshPlayers();
                        }
                    }
                }

                // Individual player pills
                Repeater {
                    model: mainRoot.availablePlayers
                    delegate: Rectangle {
                        id: playerPill
                        required property var modelData
                        readonly property bool isSelected: mainRoot.selectedPlayerKey === modelData.key
                        implicitWidth: pillRow.implicitWidth + Kirigami.Units.mediumSpacing * 2
                        implicitHeight: Math.max(24, pillRow.implicitHeight + 6)
                        radius: height / 2
                        color: isSelected
                               ? (fullRoot.useBlurBg ? Qt.rgba(1, 1, 1, 0.28) : Qt.alpha(Kirigami.Theme.highlightColor, 0.22))
                               : (pillMouse.containsMouse ? fullRoot.subtleHoverColor : fullRoot.subtleBgColor)
                        border.width: isSelected ? 1 : 0
                        border.color: fullRoot.useBlurBg ? Qt.rgba(1, 1, 1, 0.5) : Qt.alpha(Kirigami.Theme.highlightColor, 0.6)

                        RowLayout {
                            id: pillRow
                            anchors.centerIn: parent
                            spacing: 4

                            Kirigami.Icon {
                                Layout.preferredWidth: 14
                                Layout.preferredHeight: 14
                                source: playerPill.modelData.iconName
                                isMask: false
                            }

                            PlasmaComponents3.Label {
                                text: playerPill.modelData.identity
                                font.pointSize: Kirigami.Theme.smallFont.pointSize
                                font.weight: playerPill.isSelected ? Font.DemiBold : Font.Normal
                                color: fullRoot.fgColor
                                maximumLineCount: 1
                                elide: Text.ElideRight
                                Layout.maximumWidth: 110
                            }
                        }

                        MouseArea {
                            id: pillMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                mainRoot.selectedPlayerKey = playerPill.modelData.key;
                                mainRoot.refreshPlayers();
                            }
                        }
                    }
                }
            }
        }

        // Centered Album Art (click to raise player)
        Item {
            id: coverContainer
            visible: mainRoot.hasPlayer
            readonly property real coverSize: Math.max(56, Math.min(76, Math.round(Math.min(fullRoot.width, fullRoot.height) * 0.28)))
            Layout.preferredWidth: coverSize
            Layout.preferredHeight: coverSize
            Layout.alignment: Qt.AlignHCenter

            Image {
                id: coverImage
                anchors.fill: parent
                source: mainRoot.artUrl
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                smooth: true
                mipmap: true
                visible: false
                sourceSize.width: 256
                sourceSize.height: 256
            }

            Rectangle {
                id: coverMask
                anchors.fill: parent
                radius: Math.min(coverContainer.coverSize / 2, fullRoot.cardRadius)
                visible: false
                layer.enabled: true
            }

            MultiEffect {
                anchors.fill: parent
                source: coverImage
                maskEnabled: true
                maskSource: coverMask
                visible: coverImage.status === Image.Ready
            }

            // Fallback icon when no cover art
            Rectangle {
                anchors.fill: parent
                radius: coverMask.radius
                color: fullRoot.subtleBgColor
                visible: coverImage.status !== Image.Ready

                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: parent.width * 0.52
                    height: width
                    source: mainRoot.playerIconName || "audio-x-generic"
                }
            }

            // Subtle hover border when player can be raised
            Rectangle {
                anchors.fill: parent
                radius: coverMask.radius
                color: coverMouse.containsMouse && mainRoot.canRaise ? Qt.rgba(0, 0, 0, 0.18) : "transparent"
                border.width: 1
                border.color: fullRoot.useBlurBg ? Qt.rgba(1, 1, 1, 0.18) : Qt.alpha(Kirigami.Theme.textColor, 0.1)

                Behavior on color {
                    ColorAnimation { duration: 120 }
                }
            }

            MouseArea {
                id: coverMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: mainRoot.canRaise ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: mainRoot.raisePlayer()
            }

            PlasmaComponents3.ToolTip.text: T.tr("open_player", mainRoot.lang)
            PlasmaComponents3.ToolTip.visible: coverMouse.containsMouse && mainRoot.canRaise
        }

        // Centered Track Metadata
        ColumnLayout {
            visible: mainRoot.hasPlayer
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignHCenter
            spacing: 2

            // Player badge (subtle, centered)
            RowLayout {
                visible: mainRoot.playerIdentity.length > 0 && mainRoot.availablePlayers.length <= 1
                Layout.alignment: Qt.AlignHCenter
                spacing: 4

                Kirigami.Icon {
                    Layout.preferredWidth: 12
                    Layout.preferredHeight: 12
                    source: mainRoot.playerIconName
                    opacity: 0.75
                }

                PlasmaComponents3.Label {
                    text: mainRoot.playerIdentity
                    font.pointSize: Kirigami.Theme.smallFont.pointSize * 0.92
                    color: fullRoot.fgMutedColor
                    maximumLineCount: 1
                    elide: Text.ElideRight
                }
            }

            ScrollingLabel {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: mainRoot.trackTitle
                font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.12
                font.weight: Font.DemiBold
                color: fullRoot.fgColor
                scrollingEnabled: Plasmoid.configuration.scrollLongText
            }

            ScrollingLabel {
                visible: mainRoot.trackArtist.length > 0
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: mainRoot.trackArtist
                font.pointSize: Kirigami.Theme.defaultFont.pointSize * 0.94
                color: fullRoot.fgMutedColor
                scrollingEnabled: Plasmoid.configuration.scrollLongText
            }
        }

        // Centered thin seekable progress bar + timestamps
        ColumnLayout {
            visible: mainRoot.hasPlayer && mainRoot.trackLength > 0
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 20
            Layout.alignment: Qt.AlignHCenter
            spacing: 4

            Item {
                id: seekBarArea
                Layout.fillWidth: true
                Layout.preferredHeight: 16

                property real pendingRatio: 0
                readonly property real progressRatio: {
                    if (mainRoot.userSeeking) {
                        return pendingRatio;
                    }
                    return mainRoot.trackLength > 0
                           ? Math.max(0, Math.min(1, mainRoot.displayPosition / mainRoot.trackLength))
                           : 0;
                }

                // Track background
                Rectangle {
                    id: seekTrack
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.right: parent.right
                    height: seekMouse.containsMouse || mainRoot.userSeeking ? 6 : 4
                    radius: height / 2
                    color: fullRoot.useBlurBg ? Qt.rgba(1, 1, 1, 0.22) : Qt.alpha(Kirigami.Theme.textColor, 0.16)

                    Behavior on height {
                        NumberAnimation { duration: 120 }
                    }

                    // Active fill
                    Rectangle {
                        anchors.left: parent.left
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        width: Math.max(0, parent.width * seekBarArea.progressRatio)
                        radius: parent.radius
                        color: fullRoot.accentColor
                    }
                }

                // Minimal thumb on hover or drag
                Rectangle {
                    anchors.verticalCenter: seekTrack.verticalCenter
                    x: Math.max(0, Math.min(seekTrack.width - width, seekTrack.width * seekBarArea.progressRatio - width / 2))
                    width: seekMouse.containsMouse || mainRoot.userSeeking ? 12 : 0
                    height: width
                    radius: width / 2
                    color: fullRoot.accentColor
                    visible: mainRoot.canSeek && width > 0

                    Behavior on width {
                        NumberAnimation { duration: 120 }
                    }
                }

                MouseArea {
                    id: seekMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    enabled: mainRoot.canSeek
                    cursorShape: mainRoot.canSeek ? Qt.PointingHandCursor : Qt.ArrowCursor

                    function updateFromX(mouseX) {
                        var ratio = Math.max(0, Math.min(1, mouseX / width));
                        seekBarArea.pendingRatio = ratio;
                    }

                    onPressed: function(mouse) {
                        mainRoot.userSeeking = true;
                        updateFromX(mouse.x);
                    }
                    onPositionChanged: function(mouse) {
                        if (pressed) {
                            updateFromX(mouse.x);
                        }
                    }
                    onReleased: function(mouse) {
                        updateFromX(mouse.x);
                        mainRoot.userSeeking = false;
                        mainRoot.seekTo(seekBarArea.pendingRatio * mainRoot.trackLength);
                    }
                    onCanceled: {
                        mainRoot.userSeeking = false;
                    }
                }
            }

            // Timestamps
            RowLayout {
                Layout.fillWidth: true

                PlasmaComponents3.Label {
                    text: T.formatTime(mainRoot.userSeeking ? (seekBarArea.pendingRatio * mainRoot.trackLength) : mainRoot.displayPosition)
                    font.pointSize: Kirigami.Theme.smallFont.pointSize * 0.92
                    font.features: ({ "tnum": 1 })
                    color: fullRoot.fgMutedColor
                }

                Item { Layout.fillWidth: true }

                PlasmaComponents3.Label {
                    text: T.formatTime(mainRoot.trackLength)
                    font.pointSize: Kirigami.Theme.smallFont.pointSize * 0.92
                    font.features: ({ "tnum": 1 })
                    color: fullRoot.fgMutedColor
                }
            }
        }

        // Centered Media Controls: Previous / Play-Pause / Next
        RowLayout {
            visible: mainRoot.hasPlayer
            Layout.alignment: Qt.AlignHCenter
            spacing: Kirigami.Units.largeSpacing

            // Previous button
            Rectangle {
                Layout.preferredWidth: 36
                Layout.preferredHeight: 36
                radius: 18
                color: prevMouse.containsMouse && mainRoot.canGoPrevious ? fullRoot.subtleHoverColor : "transparent"
                opacity: mainRoot.canGoPrevious ? 1.0 : 0.35

                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: Kirigami.Units.iconSizes.smallMedium
                    height: width
                    source: "media-skip-backward"
                    color: fullRoot.fgColor
                    isMask: true
                }

                MouseArea {
                    id: prevMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    enabled: mainRoot.canGoPrevious
                    cursorShape: Qt.PointingHandCursor
                    onClicked: mainRoot.previousTrack()
                }

                PlasmaComponents3.ToolTip.text: T.tr("previous", mainRoot.lang)
                PlasmaComponents3.ToolTip.visible: prevMouse.containsMouse
            }

            // Primary Play / Pause button
            Rectangle {
                Layout.preferredWidth: 44
                Layout.preferredHeight: 44
                radius: 22
                readonly property bool canToggle: mainRoot.isPlaying ? mainRoot.canPause : mainRoot.canPlay
                color: playMouse.containsMouse && canToggle
                       ? (fullRoot.useBlurBg ? Qt.rgba(1, 1, 1, 0.32) : Qt.alpha(Kirigami.Theme.highlightColor, 0.28))
                       : (fullRoot.useBlurBg ? Qt.rgba(1, 1, 1, 0.2) : Qt.alpha(Kirigami.Theme.highlightColor, 0.18))
                opacity: canToggle ? 1.0 : 0.35

                Behavior on color {
                    ColorAnimation { duration: 120 }
                }

                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: Kirigami.Units.iconSizes.medium * 0.85
                    height: width
                    source: mainRoot.isPlaying ? "media-playback-pause" : "media-playback-start"
                    color: fullRoot.fgColor
                    isMask: true
                }

                MouseArea {
                    id: playMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    enabled: parent.canToggle
                    cursorShape: Qt.PointingHandCursor
                    onClicked: mainRoot.togglePlayPause()
                }

                PlasmaComponents3.ToolTip.text: mainRoot.isPlaying ? T.tr("pause", mainRoot.lang) : T.tr("play", mainRoot.lang)
                PlasmaComponents3.ToolTip.visible: playMouse.containsMouse
            }

            // Next button
            Rectangle {
                Layout.preferredWidth: 36
                Layout.preferredHeight: 36
                radius: 18
                color: nextMouse.containsMouse && mainRoot.canGoNext ? fullRoot.subtleHoverColor : "transparent"
                opacity: mainRoot.canGoNext ? 1.0 : 0.35

                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: Kirigami.Units.iconSizes.smallMedium
                    height: width
                    source: "media-skip-forward"
                    color: fullRoot.fgColor
                    isMask: true
                }

                MouseArea {
                    id: nextMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    enabled: mainRoot.canGoNext
                    cursorShape: Qt.PointingHandCursor
                    onClicked: mainRoot.nextTrack()
                }

                PlasmaComponents3.ToolTip.text: T.tr("next", mainRoot.lang)
                PlasmaComponents3.ToolTip.visible: nextMouse.containsMouse
            }
        }

        // Bottom vertical centering spacer
        Item { Layout.fillHeight: true }
    }
}
