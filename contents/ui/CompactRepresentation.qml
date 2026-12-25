import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami
import "Translations.js" as T

Item {
    id: compactRoot

    required property var mainRoot

    readonly property bool isVerticalPanel: Plasmoid.formFactor === PlasmaCore.Types.Vertical
    readonly property bool isSlimPanel: height < 36
    readonly property bool hovered: hoverHandler.hovered

    readonly property bool showArt: Plasmoid.configuration.showPanelAlbumArt
    readonly property int textMode: Plasmoid.configuration.panelTextMode
    readonly property int controlsMode: Plasmoid.configuration.panelControlsMode
    readonly property int fixedTextWidth: Math.max(60, Plasmoid.configuration.panelMaxWidth)
    readonly property bool scrollText: Plasmoid.configuration.scrollLongText
    readonly property bool isTransparentMode: Plasmoid.configuration.transparentBackground
    readonly property real bgAlpha: Math.max(0.0, Math.min(1.0, Plasmoid.configuration.backgroundOpacity / 100.0))
    readonly property int cardRadius: Math.max(0, Plasmoid.configuration.cornerRadius)
    readonly property bool showEq: Plasmoid.configuration.showEqualizer
    readonly property color panelTextColor: mainRoot.customTextColorEnabled ? mainRoot.customTextColor : Kirigami.Theme.textColor
    readonly property color panelAccentColor: (Plasmoid.configuration.adaptiveAccent && mainRoot.hasExtractedAccent)
                                              ? mainRoot.extractedAccentColor
                                              : Kirigami.Theme.highlightColor
    readonly property color eqBarColor: {
        var mode = Plasmoid.configuration.equalizerColorMode;
        if (mode === 2) return Plasmoid.configuration.customEqualizerColor || "#3DAEE9";
        if (mode === 1 && mainRoot.hasExtractedAccent) return mainRoot.extractedAccentColor;
        return panelAccentColor;
    }

    readonly property bool hasControlsSlot: !isVerticalPanel && controlsMode !== 3
    readonly property bool showControlsNow: {
        if (!mainRoot.hasPlayer || isVerticalPanel) return false;
        if (controlsMode === 0) return true;
        if (controlsMode === 1) return true;
        if (controlsMode === 2) return hovered;
        return false;
    }
    readonly property bool showPrevNext: controlsMode !== 1

    readonly property real artSize: Math.max(18, Math.min(compactRoot.height - 6, 32))
    readonly property real btnSize: Math.max(20, Math.min(compactRoot.height - 4, 28))
    readonly property int rowSpacing: Kirigami.Units.smallSpacing + 2

    // Fixed width independent of song title length so the widget never resizes or shifts
    readonly property real fixedPanelWidth: {
        if (isVerticalPanel) {
            return Kirigami.Units.iconSizes.smallMedium;
        }
        var w = Kirigami.Units.smallSpacing * 2;
        var items = 0;

        var artVisible = showArt || (textMode === 2 && !hasControlsSlot);
        if (artVisible) {
            w += artSize;
            items++;
        }
        if (textMode !== 2) {
            w += fixedTextWidth;
            items++;
        }
        if (hasControlsSlot) {
            const btnCount = showPrevNext ? 3 : 1;
            w += (btnCount * btnSize) + ((btnCount - 1) * 1);
            items++;
        }
        if (items > 1) {
            w += (items - 1) * rowSpacing;
        }
        return Math.max(Kirigami.Units.iconSizes.medium, w);
    }

    Layout.minimumWidth: fixedPanelWidth
    Layout.preferredWidth: fixedPanelWidth
    Layout.maximumWidth: isVerticalPanel ? -1 : fixedPanelWidth
    Layout.minimumHeight: isVerticalPanel ? Kirigami.Units.iconSizes.smallMedium : -1
    Layout.preferredHeight: isVerticalPanel ? width : -1
    Layout.fillHeight: !isVerticalPanel
    Layout.fillWidth: isVerticalPanel

    HoverHandler {
        id: hoverHandler
    }

    // Hide KDE Plasma's default blue active-tab bar when the panel popup is expanded
    function hideExpandedFeedback() {
        var cur = compactRoot.parent;
        var depth = 0;
        while (cur && depth < 6) {
            if (cur.expandedFeedback !== undefined && cur.expandedFeedback !== null) {
                cur.expandedFeedback.visible = false;
                cur.expandedFeedback.opacity = 0;
                break;
            }
            cur = cur.parent;
            depth++;
        }
    }

    Component.onCompleted: Qt.callLater(hideExpandedFeedback)
    onParentChanged: Qt.callLater(hideExpandedFeedback)

    Connections {
        target: compactRoot.mainRoot
        function onExpandedChanged() {
            Qt.callLater(compactRoot.hideExpandedFeedback);
        }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        onClicked: function(mouse) {
            if (mouse.button === Qt.MiddleButton) {
                mainRoot.togglePlayPause();
            } else {
                mainRoot.expanded = !mainRoot.expanded;
            }
        }
        onWheel: function(wheel) {
            mainRoot.handleWheel(wheel.angleDelta.y);
            wheel.accepted = true;
        }
    }

    // Vertical panel: clean single square cover or music icon
    Item {
        visible: compactRoot.isVerticalPanel
        anchors.centerIn: parent
        width: Math.min(parent.width, parent.height) - Kirigami.Units.smallSpacing
        height: width

        Kirigami.Icon {
            anchors.fill: parent
            source: mainRoot.hasPlayer && mainRoot.artUrl.length > 0 ? mainRoot.artUrl : "audio-x-generic"
            smooth: true
            active: compactRoot.hovered
        }
    }

    // Translucent glass pill background for the panel bar
    Rectangle {
        id: panelBgPill
        visible: !compactRoot.isVerticalPanel && compactRoot.isTransparentMode && compactRoot.bgAlpha > 0.005
        anchors.centerIn: parent
        width: Math.min(parent.width, compactRoot.fixedPanelWidth + Kirigami.Units.smallSpacing * 2)
        height: Math.max(26, Math.min(parent.height - 4, 40))
        radius: Math.min(height / 2, compactRoot.cardRadius)
        color: Qt.alpha(Kirigami.Theme.backgroundColor, compactRoot.bgAlpha)
        border.width: 1
        border.color: Qt.alpha(Kirigami.Theme.textColor, Math.min(0.18, compactRoot.bgAlpha * 0.35 + 0.05))
    }

    // Horizontal panel: fixed-width, centered minimalist strip
    RowLayout {
        id: contentRow
        visible: !compactRoot.isVerticalPanel
        anchors.centerIn: parent
        spacing: compactRoot.rowSpacing

        // Idle fallback when auto-hide is disabled (centered inside the same fixed box)
        RowLayout {
            visible: !mainRoot.hasPlayer
            Layout.alignment: Qt.AlignCenter
            spacing: Kirigami.Units.smallSpacing

            Kirigami.Icon {
                Layout.preferredWidth: Math.min(compactRoot.height - 6, Kirigami.Units.iconSizes.smallMedium)
                Layout.preferredHeight: Layout.preferredWidth
                source: "media-playback-start"
                opacity: 0.7
            }

            PlasmaComponents3.Label {
                visible: compactRoot.textMode !== 2
                text: T.tr("no_media", mainRoot.lang)
                font.pointSize: Kirigami.Theme.smallFont.pointSize
                opacity: 0.7
                maximumLineCount: 1
            }
        }

        // Album Art thumbnail (or music note icon if no art)
        Item {
            id: artWrapper
            visible: mainRoot.hasPlayer && (compactRoot.showArt || (compactRoot.textMode === 2 && !compactRoot.hasControlsSlot))
            Layout.preferredWidth: compactRoot.artSize
            Layout.preferredHeight: compactRoot.artSize
            Layout.alignment: Qt.AlignVCenter

            Image {
                id: artImage
                anchors.fill: parent
                source: mainRoot.artUrl
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                smooth: true
                mipmap: true
                visible: false
                sourceSize.width: 64
                sourceSize.height: 64
            }

            Rectangle {
                id: artMask
                anchors.fill: parent
                radius: Math.min(compactRoot.artSize / 2, Math.round(compactRoot.cardRadius * 0.5))
                visible: false
                layer.enabled: true
            }

            MultiEffect {
                anchors.fill: parent
                source: artImage
                maskEnabled: true
                maskSource: artMask
                visible: artImage.status === Image.Ready
            }

            Rectangle {
                anchors.fill: parent
                radius: artMask.radius
                color: Qt.alpha(Kirigami.Theme.textColor, 0.08)
                visible: artImage.status !== Image.Ready

                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: parent.width * 0.65
                    height: width
                    source: mainRoot.playerIconName || "audio-x-generic"
                }
            }

            // Minimal equalizer overlay badge on album art when playing
            Rectangle {
                visible: compactRoot.showEq && mainRoot.isPlaying
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: 2
                width: 14
                height: 12
                radius: 3
                color: Qt.rgba(0, 0, 0, 0.58)

                EqualizerBars {
                    anchors.centerIn: parent
                    height: 8
                    barWidth: 2
                    barSpacing: 1
                    playing: mainRoot.isPlaying
                    barColor: compactRoot.eqBarColor
                }
            }
        }

        // Fixed-width centered Track Title & Artist
        ColumnLayout {
            id: textColumn
            visible: mainRoot.hasPlayer && compactRoot.textMode !== 2
            spacing: 0
            Layout.alignment: Qt.AlignVCenter
            Layout.minimumWidth: compactRoot.fixedTextWidth
            Layout.preferredWidth: compactRoot.fixedTextWidth
            Layout.maximumWidth: compactRoot.fixedTextWidth

            ScrollingLabel {
                id: titleLabel
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: {
                    if (compactRoot.isSlimPanel && compactRoot.textMode === 0 && mainRoot.trackArtist.length > 0) {
                        return mainRoot.trackTitle + " — " + mainRoot.trackArtist;
                    }
                    return mainRoot.trackTitle;
                }
                font.pointSize: (compactRoot.isSlimPanel ? Kirigami.Theme.smallFont.pointSize : Kirigami.Theme.defaultFont.pointSize * 0.92) * mainRoot.fontScale
                font.weight: Font.Medium
                color: compactRoot.panelTextColor
                shadowEnabled: mainRoot.textShadowEnabled
                scrollingEnabled: compactRoot.scrollText
            }

            ScrollingLabel {
                id: artistLabel
                visible: !compactRoot.isSlimPanel && compactRoot.textMode === 0 && mainRoot.trackArtist.length > 0
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: mainRoot.trackArtist
                font.pointSize: Kirigami.Theme.smallFont.pointSize * 0.92 * mainRoot.fontScale
                color: compactRoot.panelTextColor
                opacity: 0.72
                shadowEnabled: mainRoot.textShadowEnabled
                scrollingEnabled: compactRoot.scrollText
            }
        }

        // Inline Media Controls (keeps reserved space in hover mode so box never resizes)
        RowLayout {
            id: controlsRow
            visible: mainRoot.hasPlayer && compactRoot.hasControlsSlot
            opacity: compactRoot.showControlsNow ? 1.0 : 0.0
            enabled: compactRoot.showControlsNow
            spacing: 1
            Layout.alignment: Qt.AlignVCenter

            Behavior on opacity {
                NumberAnimation { duration: 140 }
            }

            PlasmaComponents3.ToolButton {
                visible: compactRoot.showPrevNext
                implicitWidth: compactRoot.btnSize
                implicitHeight: compactRoot.btnSize
                icon.name: "media-skip-backward"
                icon.width: Kirigami.Units.iconSizes.small
                icon.height: Kirigami.Units.iconSizes.small
                enabled: mainRoot.canGoPrevious
                display: PlasmaComponents3.AbstractButton.IconOnly
                PlasmaComponents3.ToolTip.text: T.tr("previous", mainRoot.lang)
                PlasmaComponents3.ToolTip.visible: hovered
                onClicked: mainRoot.previousTrack()
            }

            PlasmaComponents3.ToolButton {
                implicitWidth: compactRoot.btnSize
                implicitHeight: compactRoot.btnSize
                icon.name: mainRoot.isPlaying ? "media-playback-pause" : "media-playback-start"
                icon.width: Kirigami.Units.iconSizes.small
                icon.height: Kirigami.Units.iconSizes.small
                enabled: mainRoot.isPlaying ? mainRoot.canPause : mainRoot.canPlay
                display: PlasmaComponents3.AbstractButton.IconOnly
                PlasmaComponents3.ToolTip.text: mainRoot.isPlaying ? T.tr("pause", mainRoot.lang) : T.tr("play", mainRoot.lang)
                PlasmaComponents3.ToolTip.visible: hovered
                onClicked: mainRoot.togglePlayPause()
            }

            PlasmaComponents3.ToolButton {
                visible: compactRoot.showPrevNext
                implicitWidth: compactRoot.btnSize
                implicitHeight: compactRoot.btnSize
                icon.name: "media-skip-forward"
                icon.width: Kirigami.Units.iconSizes.small
                icon.height: Kirigami.Units.iconSizes.small
                enabled: mainRoot.canGoNext
                display: PlasmaComponents3.AbstractButton.IconOnly
                PlasmaComponents3.ToolTip.text: T.tr("next", mainRoot.lang)
                PlasmaComponents3.ToolTip.visible: hovered
                onClicked: mainRoot.nextTrack()
            }
        }
    }
}
