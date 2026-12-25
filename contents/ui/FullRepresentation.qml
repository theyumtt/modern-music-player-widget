import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import QtQuick.Window
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.private.mpris as Mpris
import org.kde.kirigami as Kirigami
import "Translations.js" as T

Item {
    id: fullRoot

    required property var mainRoot

    property bool showLyrics: false

    readonly property bool isTransparentMode: Plasmoid.configuration.transparentBackground
    readonly property real bgAlpha: Math.max(0.0, Math.min(1.0, Plasmoid.configuration.backgroundOpacity / 100.0))
    readonly property int cardRadius: Math.max(0, Plasmoid.configuration.cornerRadius)
    readonly property bool isHorizontal: Plasmoid.configuration.cardLayout === 1
    readonly property real scaleFactor: Math.max(0.8, Math.min(1.4, Plasmoid.configuration.cardScale / 100.0))
    readonly property bool showShuffleRepeat: Plasmoid.configuration.showShuffleRepeat
    readonly property bool showVolumeSlider: Plasmoid.configuration.showVolumeSlider
    readonly property bool enableLyrics: Plasmoid.configuration.enableLyrics
    readonly property bool showEq: Plasmoid.configuration.showEqualizer

    readonly property bool useBlurBg: Plasmoid.configuration.useBlurredBackground
                                      && mainRoot.hasPlayer
                                      && bgArtImage.status === Image.Ready

    readonly property color fgColor: {
        if (mainRoot.customTextColorEnabled) return mainRoot.customTextColor;
        return useBlurBg ? "#FFFFFF" : Kirigami.Theme.textColor;
    }
    readonly property color fgMutedColor: Qt.alpha(fgColor, 0.70)
    readonly property color accentColor: {
        if (Plasmoid.configuration.adaptiveAccent && mainRoot.hasExtractedAccent) {
            return mainRoot.extractedAccentColor;
        }
        return useBlurBg ? "#FFFFFF" : Kirigami.Theme.highlightColor;
    }
    readonly property color eqBarColor: {
        var mode = Plasmoid.configuration.equalizerColorMode;
        if (mode === 2) return Plasmoid.configuration.customEqualizerColor || "#3DAEE9";
        if (mode === 1 && mainRoot.hasExtractedAccent) return mainRoot.extractedAccentColor;
        return accentColor;
    }
    readonly property color subtleBgColor: useBlurBg ? Qt.rgba(1, 1, 1, 0.14) : Qt.alpha(Kirigami.Theme.textColor, 0.08)
    readonly property color subtleHoverColor: useBlurBg ? Qt.rgba(1, 1, 1, 0.24) : Qt.alpha(Kirigami.Theme.textColor, 0.14)

    readonly property real baseUnitsW: isHorizontal ? 24.0 : 18.0
    readonly property real baseUnitsH: {
        var h = isHorizontal ? 11.5 : 18.5;
        if (showVolumeSlider) h += 1.8;
        return h;
    }

    // Constant scaled dimensions independent of song metadata so the box never resizes or clips
    Layout.minimumWidth: Math.round(Kirigami.Units.gridUnit * (baseUnitsW - 2.5) * scaleFactor)
    Layout.minimumHeight: Math.round(Kirigami.Units.gridUnit * (baseUnitsH - 1.0) * scaleFactor)
    Layout.preferredWidth: Math.round(Kirigami.Units.gridUnit * baseUnitsW * scaleFactor)
    Layout.preferredHeight: Math.round(Kirigami.Units.gridUnit * baseUnitsH * scaleFactor)
    implicitWidth: Layout.preferredWidth
    implicitHeight: Layout.preferredHeight

    Connections {
        target: fullRoot.mainRoot
        function onHasPlayerChanged() {
            if (!fullRoot.mainRoot.hasPlayer) {
                fullRoot.showLyrics = false;
            }
        }
    }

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

        popupLeftPad = win.leftPadding !== undefined ? win.leftPadding : 0;
        popupRightPad = win.rightPadding !== undefined ? win.rightPadding : 0;
        popupTopPad = win.topPadding !== undefined ? win.topPadding : 0;
        popupBottomPad = win.bottomPadding !== undefined ? win.bottomPadding : 0;

        if (win.backgroundHints !== undefined && fullRoot.isTransparentMode) {
            win.backgroundHints = PlasmaCore.Types.StandardBackground;
        }

        if (win.mainItem && win.mainItem.children) {
            var mainKids = win.mainItem.children;
            for (var s = 0; s < mainKids.length; s++) {
                var sk = mainKids[s];
                if (sk && sk.imagePath !== undefined && sk.imagePath === "widgets/line") {
                    sk.visible = !fullRoot.isTransparentMode;
                }
            }
        }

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
                if (p === "" && savedPopupBgPath.length > 0) {
                    item.imagePath = savedPopupBgPath;
                }
                item.opacity = fullRoot.isTransparentMode ? fullRoot.bgAlpha : 1.0;
                usedSibling = true;
            } else {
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

    // Wheel interaction on entire card (disabled while scrolling lyrics)
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.NoButton
        enabled: !fullRoot.showLyrics
        onWheel: function(wheel) {
            mainRoot.handleWheel(wheel.angleDelta.y);
            wheel.accepted = true;
        }
    }

    // Custom translucent background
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

    // Live Lyrics View (inline overlay inside the card)
    LyricsView {
        id: lyricsView
        anchors.fill: parent
        anchors.margins: Kirigami.Units.largeSpacing
        visible: fullRoot.showLyrics && mainRoot.hasPlayer
        mainRoot: fullRoot.mainRoot
        fgColor: fullRoot.fgColor
        fgMutedColor: fullRoot.fgMutedColor
        accentColor: fullRoot.accentColor
        fontScale: mainRoot.fontScale
        onCloseRequested: fullRoot.showLyrics = false
    }

    // Floating Lyrics toggle button (top-right corner when player active)
    Rectangle {
        id: lyricsToggleBtn
        visible: fullRoot.enableLyrics && mainRoot.hasPlayer && !fullRoot.showLyrics
        z: 10
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: Kirigami.Units.smallSpacing + 2
        width: 26
        height: 26
        radius: 13
        color: lyricsBtnMouse.containsMouse ? fullRoot.subtleHoverColor : fullRoot.subtleBgColor

        Kirigami.Icon {
            anchors.centerIn: parent
            width: 14
            height: 14
            source: "view-media-lyrics"
            color: fullRoot.fgColor
            isMask: true
        }

        MouseArea {
            id: lyricsBtnMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: fullRoot.showLyrics = true
        }

        PlasmaComponents3.ToolTip.text: T.tr("lyrics", mainRoot.lang)
        PlasmaComponents3.ToolTip.visible: lyricsBtnMouse.containsMouse
    }

    // Main Player Content
    ColumnLayout {
        id: mainLayout
        visible: !fullRoot.showLyrics
        anchors.fill: parent
        anchors.margins: Kirigami.Units.largeSpacing
        spacing: Math.round(Kirigami.Units.mediumSpacing * fullRoot.scaleFactor)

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
                color: fullRoot.fgColor
                font.weight: Font.Medium
                font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.05 * mainRoot.fontScale
                style: mainRoot.textShadowEnabled ? Text.Raised : Text.Normal
                styleColor: Qt.rgba(0, 0, 0, 0.72)
                opacity: 0.85
            }

            PlasmaComponents3.Label {
                Layout.alignment: Qt.AlignHCenter
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                text: T.tr("no_media_hint", mainRoot.lang)
                color: fullRoot.fgMutedColor
                font.pointSize: Kirigami.Theme.smallFont.pointSize * mainRoot.fontScale
                style: mainRoot.textShadowEnabled ? Text.Raised : Text.Normal
                styleColor: Qt.rgba(0, 0, 0, 0.72)
                opacity: 0.65
            }
        }

        // Player switcher (centered, only visible when 2+ non-ignored players exist)
        Flickable {
            id: playerSwitcherFlick
            visible: mainRoot.hasPlayer && mainRoot.availablePlayers.length > 1
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: Math.min(parent.width - (fullRoot.enableLyrics ? 52 : 0), switcherRow.implicitWidth)
            Layout.preferredHeight: switcherRow.implicitHeight
            contentWidth: switcherRow.implicitWidth
            contentHeight: switcherRow.implicitHeight
            clip: true
            flickableDirection: Flickable.HorizontalFlick
            boundsBehavior: Flickable.StopAtBounds

            RowLayout {
                id: switcherRow
                spacing: Kirigami.Units.smallSpacing

                Rectangle {
                    id: autoPill
                    readonly property bool isSelected: mainRoot.selectedPlayerKey === ""
                    implicitWidth: autoPillRow.implicitWidth + Kirigami.Units.mediumSpacing * 2
                    implicitHeight: Math.max(24, autoPillRow.implicitHeight + 6)
                    radius: height / 2
                    color: isSelected
                           ? Qt.alpha(fullRoot.accentColor, 0.24)
                           : (autoMouse.containsMouse ? fullRoot.subtleHoverColor : fullRoot.subtleBgColor)
                    border.width: isSelected ? 1 : 0
                    border.color: Qt.alpha(fullRoot.accentColor, 0.65)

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
                               ? Qt.alpha(fullRoot.accentColor, 0.24)
                               : (pillMouse.containsMouse ? fullRoot.subtleHoverColor : fullRoot.subtleBgColor)
                        border.width: isSelected ? 1 : 0
                        border.color: Qt.alpha(fullRoot.accentColor, 0.65)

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
                                Layout.maximumWidth: 100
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

        // Responsive GridLayout: 1 column in Vertical mode, 2 columns (Cover | Info+Controls) in Horizontal mode
        GridLayout {
            visible: mainRoot.hasPlayer
            Layout.fillWidth: true
            columns: fullRoot.isHorizontal ? 2 : 1
            rows: fullRoot.isHorizontal ? 1 : 2
            columnSpacing: Math.round(Kirigami.Units.largeSpacing * fullRoot.scaleFactor)
            rowSpacing: Math.round(Kirigami.Units.mediumSpacing * fullRoot.scaleFactor)

            // Album Art (click to raise player)
            Item {
                id: coverContainer
                Layout.row: 0
                Layout.column: 0
                readonly property real coverSize: Math.round((fullRoot.isHorizontal ? 96 : 76) * fullRoot.scaleFactor)
                Layout.preferredWidth: coverSize
                Layout.preferredHeight: coverSize
                Layout.alignment: Qt.AlignCenter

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

                // Minimal Equalizer badge in bottom-right corner when playing
                Rectangle {
                    visible: fullRoot.showEq && mainRoot.isPlaying
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.margins: 5
                    width: 20
                    height: 16
                    radius: 5
                    color: Qt.rgba(0, 0, 0, 0.58)

                    EqualizerBars {
                        anchors.centerIn: parent
                        height: 10
                        barWidth: 2
                        barSpacing: 2
                        playing: mainRoot.isPlaying
                        barColor: fullRoot.eqBarColor
                    }
                }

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

            // Metadata + Seekbar + Controls + Optional Volume
            ColumnLayout {
                Layout.row: fullRoot.isHorizontal ? 0 : 1
                Layout.column: fullRoot.isHorizontal ? 1 : 0
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: Math.round(Kirigami.Units.smallSpacing * 1.4 * fullRoot.scaleFactor)

                // Track Metadata
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.alignment: fullRoot.isHorizontal ? Qt.AlignLeft : Qt.AlignHCenter
                    spacing: 2

                    RowLayout {
                        visible: mainRoot.playerIdentity.length > 0 && mainRoot.availablePlayers.length <= 1
                        Layout.alignment: fullRoot.isHorizontal ? Qt.AlignLeft : Qt.AlignHCenter
                        spacing: 4

                        Kirigami.Icon {
                            Layout.preferredWidth: 12
                            Layout.preferredHeight: 12
                            source: mainRoot.playerIconName
                            opacity: 0.75
                        }

                        PlasmaComponents3.Label {
                            text: mainRoot.playerIdentity
                            font.pointSize: Kirigami.Theme.smallFont.pointSize * 0.92 * mainRoot.fontScale
                            color: fullRoot.fgMutedColor
                            style: mainRoot.textShadowEnabled ? Text.Raised : Text.Normal
                            styleColor: Qt.rgba(0, 0, 0, 0.72)
                            maximumLineCount: 1
                            elide: Text.ElideRight
                        }
                    }

                    ScrollingLabel {
                        Layout.fillWidth: true
                        horizontalAlignment: fullRoot.isHorizontal ? Text.AlignLeft : Text.AlignHCenter
                        text: mainRoot.trackTitle
                        font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.12 * mainRoot.fontScale
                        font.weight: Font.DemiBold
                        color: fullRoot.fgColor
                        shadowEnabled: mainRoot.textShadowEnabled
                        scrollingEnabled: Plasmoid.configuration.scrollLongText
                    }

                    ScrollingLabel {
                        visible: mainRoot.trackArtist.length > 0
                        Layout.fillWidth: true
                        horizontalAlignment: fullRoot.isHorizontal ? Text.AlignLeft : Text.AlignHCenter
                        text: mainRoot.trackArtist
                        font.pointSize: Kirigami.Theme.defaultFont.pointSize * 0.94 * mainRoot.fontScale
                        color: fullRoot.fgMutedColor
                        shadowEnabled: mainRoot.textShadowEnabled
                        scrollingEnabled: Plasmoid.configuration.scrollLongText
                    }
                }

                // Thin seekable progress bar + timestamps
                ColumnLayout {
                    visible: mainRoot.trackLength > 0
                    Layout.fillWidth: true
                    Layout.maximumWidth: Math.round(Kirigami.Units.gridUnit * 20 * fullRoot.scaleFactor)
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 3

                    Item {
                        id: seekBarArea
                        Layout.fillWidth: true
                        Layout.preferredHeight: 14

                        property real pendingRatio: 0
                        readonly property real progressRatio: {
                            if (mainRoot.userSeeking) {
                                return pendingRatio;
                            }
                            return mainRoot.trackLength > 0
                                   ? Math.max(0, Math.min(1, mainRoot.displayPosition / mainRoot.trackLength))
                                   : 0;
                        }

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

                            Rectangle {
                                anchors.left: parent.left
                                anchors.top: parent.top
                                anchors.bottom: parent.bottom
                                width: Math.max(0, parent.width * seekBarArea.progressRatio)
                                radius: parent.radius
                                color: fullRoot.accentColor
                            }
                        }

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
                                seekBarArea.pendingRatio = Math.max(0, Math.min(1, mouseX / width));
                            }

                            onPressed: function(mouse) {
                                mainRoot.userSeeking = true;
                                updateFromX(mouse.x);
                            }
                            onPositionChanged: function(mouse) {
                                if (pressed) updateFromX(mouse.x);
                            }
                            onReleased: function(mouse) {
                                updateFromX(mouse.x);
                                mainRoot.userSeeking = false;
                                mainRoot.seekTo(seekBarArea.pendingRatio * mainRoot.trackLength);
                            }
                            onCanceled: mainRoot.userSeeking = false
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true

                        PlasmaComponents3.Label {
                            text: T.formatTime(mainRoot.userSeeking ? (seekBarArea.pendingRatio * mainRoot.trackLength) : mainRoot.displayPosition)
                            font.pointSize: Kirigami.Theme.smallFont.pointSize * 0.90 * mainRoot.fontScale
                            font.features: ({ "tnum": 1 })
                            color: fullRoot.fgMutedColor
                            style: mainRoot.textShadowEnabled ? Text.Raised : Text.Normal
                            styleColor: Qt.rgba(0, 0, 0, 0.72)
                        }

                        Item { Layout.fillWidth: true }

                        PlasmaComponents3.Label {
                            text: T.formatTime(mainRoot.trackLength)
                            font.pointSize: Kirigami.Theme.smallFont.pointSize * 0.90 * mainRoot.fontScale
                            font.features: ({ "tnum": 1 })
                            color: fullRoot.fgMutedColor
                            style: mainRoot.textShadowEnabled ? Text.Raised : Text.Normal
                            styleColor: Qt.rgba(0, 0, 0, 0.72)
                        }
                    }
                }

                // Centered Media Controls: [Shuffle] Previous / Play-Pause / Next [Repeat]
                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: Math.round((fullRoot.showShuffleRepeat ? Kirigami.Units.smallSpacing + 2 : Kirigami.Units.largeSpacing) * fullRoot.scaleFactor)

                    readonly property real smallBtn: Math.round(30 * fullRoot.scaleFactor)
                    readonly property real medBtn: Math.round(36 * fullRoot.scaleFactor)
                    readonly property real mainBtn: Math.round(44 * fullRoot.scaleFactor)

                    // Optional Shuffle button
                    Rectangle {
                        visible: fullRoot.showShuffleRepeat
                        Layout.preferredWidth: parent.smallBtn
                        Layout.preferredHeight: parent.smallBtn
                        radius: width / 2
                        color: mainRoot.isShuffled
                               ? Qt.alpha(fullRoot.accentColor, 0.22)
                               : (shufMouse.containsMouse && mainRoot.shuffleSupported ? fullRoot.subtleHoverColor : "transparent")
                        opacity: mainRoot.shuffleSupported ? (mainRoot.isShuffled ? 1.0 : 0.7) : 0.28

                        Kirigami.Icon {
                            anchors.centerIn: parent
                            width: Math.round(15 * fullRoot.scaleFactor)
                            height: width
                            source: "media-playlist-shuffle"
                            color: mainRoot.isShuffled ? fullRoot.accentColor : fullRoot.fgColor
                            isMask: true
                        }

                        MouseArea {
                            id: shufMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            enabled: mainRoot.shuffleSupported
                            cursorShape: Qt.PointingHandCursor
                            onClicked: mainRoot.toggleShuffle()
                        }

                        PlasmaComponents3.ToolTip.text: T.tr("shuffle", mainRoot.lang)
                        PlasmaComponents3.ToolTip.visible: shufMouse.containsMouse
                    }

                    // Previous button
                    Rectangle {
                        Layout.preferredWidth: parent.medBtn
                        Layout.preferredHeight: parent.medBtn
                        radius: width / 2
                        color: prevMouse.containsMouse && mainRoot.canGoPrevious ? fullRoot.subtleHoverColor : "transparent"
                        opacity: mainRoot.canGoPrevious ? 1.0 : 0.35

                        Kirigami.Icon {
                            anchors.centerIn: parent
                            width: Math.round(Kirigami.Units.iconSizes.smallMedium * fullRoot.scaleFactor)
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
                        Layout.preferredWidth: parent.mainBtn
                        Layout.preferredHeight: parent.mainBtn
                        radius: width / 2
                        readonly property bool canToggle: mainRoot.isPlaying ? mainRoot.canPause : mainRoot.canPlay
                        color: playMouse.containsMouse && canToggle
                               ? Qt.alpha(fullRoot.accentColor, 0.34)
                               : Qt.alpha(fullRoot.accentColor, 0.22)
                        opacity: canToggle ? 1.0 : 0.35

                        Behavior on color {
                            ColorAnimation { duration: 120 }
                        }

                        Kirigami.Icon {
                            anchors.centerIn: parent
                            width: Math.round(Kirigami.Units.iconSizes.medium * 0.85 * fullRoot.scaleFactor)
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
                        Layout.preferredWidth: parent.medBtn
                        Layout.preferredHeight: parent.medBtn
                        radius: width / 2
                        color: nextMouse.containsMouse && mainRoot.canGoNext ? fullRoot.subtleHoverColor : "transparent"
                        opacity: mainRoot.canGoNext ? 1.0 : 0.35

                        Kirigami.Icon {
                            anchors.centerIn: parent
                            width: Math.round(Kirigami.Units.iconSizes.smallMedium * fullRoot.scaleFactor)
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

                    // Optional Repeat button
                    Rectangle {
                        visible: fullRoot.showShuffleRepeat
                        readonly property bool isRepeating: mainRoot.loopStatus === Mpris.LoopStatus.Playlist || mainRoot.loopStatus === Mpris.LoopStatus.Track
                        Layout.preferredWidth: parent.smallBtn
                        Layout.preferredHeight: parent.smallBtn
                        radius: width / 2
                        color: isRepeating
                               ? Qt.alpha(fullRoot.accentColor, 0.22)
                               : (repMouse.containsMouse && mainRoot.loopSupported ? fullRoot.subtleHoverColor : "transparent")
                        opacity: mainRoot.loopSupported ? (isRepeating ? 1.0 : 0.7) : 0.28

                        Kirigami.Icon {
                            anchors.centerIn: parent
                            width: Math.round(15 * fullRoot.scaleFactor)
                            height: width
                            source: mainRoot.loopStatus === Mpris.LoopStatus.Track ? "media-playlist-repeat-song" : "media-playlist-repeat"
                            color: parent.isRepeating ? fullRoot.accentColor : fullRoot.fgColor
                            isMask: true
                        }

                        MouseArea {
                            id: repMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            enabled: mainRoot.loopSupported
                            cursorShape: Qt.PointingHandCursor
                            onClicked: mainRoot.cycleLoopStatus()
                        }

                        PlasmaComponents3.ToolTip.text: mainRoot.loopStatus === Mpris.LoopStatus.Track
                                                        ? T.tr("repeat_track", mainRoot.lang)
                                                        : (mainRoot.loopStatus === Mpris.LoopStatus.Playlist
                                                           ? T.tr("repeat_playlist", mainRoot.lang)
                                                           : T.tr("repeat_none", mainRoot.lang))
                        PlasmaComponents3.ToolTip.visible: repMouse.containsMouse
                    }
                }

                // Optional thin Volume Slider
                RowLayout {
                    visible: fullRoot.showVolumeSlider
                    Layout.fillWidth: true
                    Layout.maximumWidth: Math.round(Kirigami.Units.gridUnit * 16 * fullRoot.scaleFactor)
                    Layout.alignment: Qt.AlignHCenter
                    spacing: Kirigami.Units.smallSpacing

                    Kirigami.Icon {
                        Layout.preferredWidth: 14
                        Layout.preferredHeight: 14
                        source: mainRoot.playerVolume <= 0.01 ? "audio-volume-muted"
                                : mainRoot.playerVolume < 0.35 ? "audio-volume-low"
                                : mainRoot.playerVolume < 0.70 ? "audio-volume-medium"
                                : "audio-volume-high"
                        color: fullRoot.fgMutedColor
                        isMask: true
                    }

                    Item {
                        id: volBarArea
                        Layout.fillWidth: true
                        Layout.preferredHeight: 14

                        Rectangle {
                            id: volTrack
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.right: parent.right
                            height: volMouse.containsMouse || volMouse.pressed ? 5 : 3
                            radius: height / 2
                            color: fullRoot.useBlurBg ? Qt.rgba(1, 1, 1, 0.22) : Qt.alpha(Kirigami.Theme.textColor, 0.16)

                            Rectangle {
                                anchors.left: parent.left
                                anchors.top: parent.top
                                anchors.bottom: parent.bottom
                                width: Math.max(0, parent.width * mainRoot.playerVolume)
                                radius: parent.radius
                                color: fullRoot.accentColor
                            }
                        }

                        MouseArea {
                            id: volMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            function applyVol(mx) {
                                mainRoot.setPlayerVolume(Math.max(0, Math.min(1, mx / width)));
                            }
                            onPressed: function(mouse) { applyVol(mouse.x); }
                            onPositionChanged: function(mouse) { if (pressed) applyVol(mouse.x); }
                        }
                    }

                    PlasmaComponents3.Label {
                        text: Math.round(mainRoot.playerVolume * 100) + "%"
                        font.pointSize: Kirigami.Theme.smallFont.pointSize * 0.85 * mainRoot.fontScale
                        font.features: ({ "tnum": 1 })
                        color: fullRoot.fgMutedColor
                        Layout.minimumWidth: 28
                        horizontalAlignment: Text.AlignRight
                    }
                }
            }
        }

        // Bottom vertical centering spacer
        Item { Layout.fillHeight: true }
    }
}
