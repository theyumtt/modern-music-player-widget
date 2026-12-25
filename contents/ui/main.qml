import QtQuick
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.private.mpris as Mpris
import org.kde.kirigami as Kirigami
import "Translations.js" as T

PlasmoidItem {
    id: root

    readonly property string lang: Plasmoid.configuration.language
    readonly property bool inPanel: Plasmoid.formFactor === PlasmaCore.Types.Horizontal
                                    || Plasmoid.formFactor === PlasmaCore.Types.Vertical

    // Manual player selection key ("" = Auto)
    property string selectedPlayerKey: ""
    property var availablePlayers: []
    property var activePlayer: null

    readonly property bool hasPlayer: activePlayer !== null
    readonly property bool isPlaying: hasPlayer && activePlayer.playbackStatus === Mpris.PlaybackStatus.Playing
    readonly property string trackTitle: hasPlayer && activePlayer.track && activePlayer.track.length > 0
                                         ? activePlayer.track
                                         : (hasPlayer ? T.tr("unknown_track", lang) : T.tr("no_media", lang))
    readonly property string trackArtist: hasPlayer && activePlayer.artist ? activePlayer.artist : ""
    readonly property string trackAlbum: hasPlayer && activePlayer.album ? activePlayer.album : ""
    readonly property string artUrl: hasPlayer && activePlayer.artUrl ? activePlayer.artUrl : ""
    readonly property string playerIdentity: hasPlayer && activePlayer.identity ? activePlayer.identity : ""
    readonly property string playerIconName: hasPlayer && activePlayer.iconName ? activePlayer.iconName : "audio-x-generic"

    readonly property bool canPlay: hasPlayer && activePlayer.canPlay
    readonly property bool canPause: hasPlayer && activePlayer.canPause
    readonly property bool canGoPrevious: hasPlayer && activePlayer.canGoPrevious
    readonly property bool canGoNext: hasPlayer && activePlayer.canGoNext
    readonly property bool canSeek: hasPlayer && activePlayer.canSeek
    readonly property bool canRaise: hasPlayer && activePlayer.canRaise
    readonly property bool canControl: hasPlayer && activePlayer.canControl

    readonly property int shuffleStatus: hasPlayer ? activePlayer.shuffle : Mpris.ShuffleStatus.Unknown
    readonly property bool shuffleSupported: shuffleStatus !== Mpris.ShuffleStatus.Unknown
    readonly property bool isShuffled: shuffleStatus === Mpris.ShuffleStatus.On

    readonly property int loopStatus: hasPlayer ? activePlayer.loopStatus : Mpris.LoopStatus.Unknown
    readonly property bool loopSupported: loopStatus !== Mpris.LoopStatus.Unknown

    readonly property real playerVolume: hasPlayer && activePlayer.volume >= 0 ? Math.max(0, Math.min(1, activePlayer.volume)) : 1.0

    readonly property real fontScale: Math.max(0.8, Math.min(1.4, Plasmoid.configuration.fontScale / 100.0))
    readonly property bool textShadowEnabled: Plasmoid.configuration.textShadow
    readonly property bool customTextColorEnabled: Plasmoid.configuration.customTextColorEnabled
    readonly property color customTextColor: Plasmoid.configuration.customTextColor || "#FFFFFF"

    property color extractedAccentColor: Kirigami.Theme.highlightColor
    property bool hasExtractedAccent: false

    readonly property real trackLength: hasPlayer && activePlayer.length > 0 ? activePlayer.length : 0
    property real displayPosition: 0
    property bool userSeeking: false

    // Auto-hide in panel when idle (if enabled)
    Plasmoid.status: (inPanel && Plasmoid.configuration.hideWhenIdle && !hasPlayer)
                     ? PlasmaCore.Types.HiddenStatus
                     : PlasmaCore.Types.ActiveStatus

    Plasmoid.backgroundHints: Plasmoid.configuration.transparentBackground
                              ? PlasmaCore.Types.NoBackground
                              : PlasmaCore.Types.DefaultBackground

    switchWidth: Kirigami.Units.gridUnit * 12
    switchHeight: Kirigami.Units.gridUnit * 10

    toolTipMainText: hasPlayer ? trackTitle : T.tr("no_media", lang)
    toolTipSubText: {
        if (!hasPlayer) {
            return T.tr("no_media_hint", lang);
        }
        var parts = [];
        if (trackArtist.length > 0) parts.push(trackArtist);
        if (playerIdentity.length > 0) parts.push(playerIdentity);
        return parts.join(" • ");
    }

    Mpris.Mpris2Model {
        id: mprisModel
        onCurrentPlayerChanged: root.refreshPlayers()
        onRowsInserted: root.refreshPlayers()
        onRowsRemoved: root.refreshPlayers()
        onModelReset: root.refreshPlayers()
    }

    Instantiator {
        id: playerInstantiator
        model: mprisModel
        delegate: QtObject {
            required property int index
            required property string identity
            required property string iconName
            required property string desktopEntry
            required property var container
            required property int playbackStatus

            onContainerChanged: root.refreshPlayers()
            onPlaybackStatusChanged: root.refreshPlayers()
            onIdentityChanged: root.refreshPlayers()
            onDesktopEntryChanged: root.refreshPlayers()
        }
        onObjectAdded: Qt.callLater(root.refreshPlayers)
        onObjectRemoved: Qt.callLater(root.refreshPlayers)
    }

    function parseIgnoredList() {
        var raw = Plasmoid.configuration.ignoredPlayers || "";
        if (raw.trim().length === 0) {
            return [];
        }
        return raw.split(",")
                  .map(function(s) { return s.trim().toLowerCase(); })
                  .filter(function(s) { return s.length > 0; });
    }

    function isPlayerIgnored(identity, desktopEntry) {
        var ignored = parseIgnoredList();
        if (ignored.length === 0) {
            return false;
        }
        var idLower = (identity || "").toLowerCase();
        var deLower = (desktopEntry || "").toLowerCase();
        for (var i = 0; i < ignored.length; i++) {
            var token = ignored[i];
            if ((idLower.length > 0 && idLower.indexOf(token) !== -1)
                || (deLower.length > 0 && deLower.indexOf(token) !== -1)) {
                return true;
            }
        }
        return false;
    }

    function playerKey(identity, desktopEntry) {
        return (desktopEntry || "") + "|" + (identity || "");
    }

    function refreshPlayers() {
        var list = [];
        var count = playerInstantiator.count;
        var seenContainers = [];

        // In Plasma 6 Mpris2Model, row 0 is the Multiplexer when count > 1.
        var startIdx = count > 1 ? 1 : 0;
        for (var i = startIdx; i < count; i++) {
            var item = playerInstantiator.objectAt(i);
            if (!item || !item.container) {
                continue;
            }
            if (isPlayerIgnored(item.identity, item.desktopEntry)) {
                continue;
            }
            if (seenContainers.indexOf(item.container) !== -1) {
                continue;
            }
            seenContainers.push(item.container);
            list.push({
                key: playerKey(item.identity, item.desktopEntry),
                identity: item.identity || item.desktopEntry || "Player",
                iconName: item.iconName || "audio-x-generic",
                desktopEntry: item.desktopEntry || "",
                playbackStatus: item.playbackStatus,
                container: item.container
            });
        }

        availablePlayers = list;

        // Resolve activePlayer
        var chosen = null;

        if (selectedPlayerKey.length > 0) {
            for (var j = 0; j < list.length; j++) {
                if (list[j].key === selectedPlayerKey) {
                    chosen = list[j].container;
                    break;
                }
            }
            if (!chosen) {
                // Selected player disappeared; fall back to Auto
                selectedPlayerKey = "";
            }
        }

        if (!chosen) {
            // Auto mode: prefer Multiplexer's currentPlayer if not ignored
            var current = mprisModel.currentPlayer;
            if (current && !isPlayerIgnored(current.identity, current.desktopEntry)) {
                // Ensure it is a real player (exists in our non-ignored list or list is empty)
                if (list.length === 0) {
                    chosen = current;
                } else {
                    for (var k = 0; k < list.length; k++) {
                        if (list[k].container === current
                            || (list[k].identity === current.identity && list[k].desktopEntry === current.desktopEntry)) {
                            chosen = list[k].container;
                            break;
                        }
                    }
                }
            }
            // Fallback: pick first playing non-ignored player, else first available
            if (!chosen && list.length > 0) {
                for (var m = 0; m < list.length; m++) {
                    if (list[m].playbackStatus === Mpris.PlaybackStatus.Playing) {
                        chosen = list[m].container;
                        break;
                    }
                }
                if (!chosen) {
                    chosen = list[0].container;
                }
            }
        }

        if (activePlayer !== chosen) {
            activePlayer = chosen;
            syncPosition();
        }
    }

    function syncPosition() {
        if (activePlayer && !userSeeking) {
            activePlayer.updatePosition();
            displayPosition = Math.max(0, activePlayer.position || 0);
        } else if (!activePlayer) {
            displayPosition = 0;
        }
    }

    // Playback actions
    function togglePlayPause() {
        if (!activePlayer) return;
        if (isPlaying && canPause) {
            activePlayer.Pause();
        } else if (!isPlaying && canPlay) {
            activePlayer.Play();
        } else {
            activePlayer.PlayPause();
        }
    }

    function previousTrack() {
        if (activePlayer && canGoPrevious) {
            activePlayer.Previous();
        }
    }

    function nextTrack() {
        if (activePlayer && canGoNext) {
            activePlayer.Next();
        }
    }

    function seekTo(microseconds) {
        if (activePlayer && canSeek) {
            var clamped = Math.max(0, Math.min(trackLength, microseconds));
            activePlayer.position = clamped;
            displayPosition = clamped;
        }
    }

    function raisePlayer() {
        if (activePlayer && canRaise) {
            activePlayer.Raise();
        }
    }

    function toggleShuffle() {
        if (activePlayer && shuffleSupported) {
            activePlayer.shuffle = isShuffled ? Mpris.ShuffleStatus.Off : Mpris.ShuffleStatus.On;
        }
    }

    function cycleLoopStatus() {
        if (!activePlayer || !loopSupported) return;
        if (loopStatus === Mpris.LoopStatus.None) {
            activePlayer.loopStatus = Mpris.LoopStatus.Playlist;
        } else if (loopStatus === Mpris.LoopStatus.Playlist) {
            activePlayer.loopStatus = Mpris.LoopStatus.Track;
        } else {
            activePlayer.loopStatus = Mpris.LoopStatus.None;
        }
    }

    function setPlayerVolume(vol) {
        if (activePlayer) {
            activePlayer.volume = Math.max(0.0, Math.min(1.0, vol));
        }
    }

    // Extract dominant vibrant accent color from album art when Adaptive Accent or Adaptive Equalizer is enabled
    readonly property bool needsAccentSampling: Plasmoid.configuration.adaptiveAccent
                                                || Plasmoid.configuration.equalizerColorMode === 1
    onNeedsAccentSamplingChanged: updateAccentSampler()
    onArtUrlChanged: updateAccentSampler()
    onActivePlayerChanged: Qt.callLater(updateAccentSampler)

    function updateAccentSampler() {
        if (!needsAccentSampling || !artUrl || artUrl.length === 0) {
            hasExtractedAccent = false;
            return;
        }
        if (accentSamplerCanvas.isImageLoaded(artUrl)) {
            accentSamplerCanvas.extractColor(artUrl);
        } else {
            hasExtractedAccent = false;
            accentSamplerCanvas.loadImage(artUrl);
        }
    }

    Canvas {
        id: accentSamplerCanvas
        width: 24
        height: 24
        visible: false

        function extractColor(targetUrl) {
            if (!root.needsAccentSampling || !targetUrl || targetUrl !== root.artUrl) {
                if (!root.needsAccentSampling || !root.artUrl) {
                    root.hasExtractedAccent = false;
                }
                return;
            }
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);
            ctx.drawImage(targetUrl, 0, 0, width, height);
            var imgData;
            try {
                imgData = ctx.getImageData(0, 0, width, height).data;
            } catch (e) {
                root.hasExtractedAccent = false;
                return;
            }
            var bestScore = -1;
            var bestR = 0, bestG = 0, bestB = 0;
            var sumR = 0, sumG = 0, sumB = 0, count = 0;

            for (var i = 0; i < imgData.length; i += 16) {
                var r = imgData[i] / 255.0;
                var g = imgData[i + 1] / 255.0;
                var b = imgData[i + 2] / 255.0;
                var a = imgData[i + 3] / 255.0;
                if (a < 0.5) continue;

                var maxC = Math.max(r, g, b);
                var minC = Math.min(r, g, b);
                var l = (maxC + minC) / 2.0;
                var d = maxC - minC;
                var s = d === 0 ? 0 : d / (1 - Math.abs(2 * l - 1));

                sumR += r; sumG += g; sumB += b; count++;

                // Favor vivid, mid-lightness pixels
                if (l > 0.18 && l < 0.85 && s > 0.22) {
                    var score = s * (1.0 - Math.abs(l - 0.55));
                    if (score > bestScore) {
                        bestScore = score;
                        bestR = r; bestG = g; bestB = b;
                    }
                }
            }

            if (bestScore > 0) {
                // Gently lift dark accents so they stay readable
                var col = Qt.rgba(bestR, bestG, bestB, 1.0);
                root.extractedAccentColor = Qt.lighter(col, 1.15);
                root.hasExtractedAccent = true;
            } else if (count > 0) {
                root.extractedAccentColor = Qt.lighter(Qt.rgba(sumR / count, sumG / count, sumB / count, 1.0), 1.25);
                root.hasExtractedAccent = true;
            } else {
                root.hasExtractedAccent = false;
            }
        }

        onImageLoaded: {
            extractColor(root.artUrl);
        }
    }

    function handleWheel(angleDeltaY) {
        if (!activePlayer || angleDeltaY === 0) return;
        var mode = Plasmoid.configuration.wheelAction;
        if (mode === 0) {
            // Volume adjustment
            var step = angleDeltaY > 0 ? 0.05 : -0.05;
            activePlayer.changeVolume(step, true);
        } else if (mode === 1) {
            // Skip track
            if (angleDeltaY > 0) {
                previousTrack();
            } else {
                nextTrack();
            }
        }
    }

    // React to ignoredPlayers config changes
    readonly property string ignoredPlayersConfig: Plasmoid.configuration.ignoredPlayers
    onIgnoredPlayersConfigChanged: root.refreshPlayers()

    // Sync position from activePlayer signals
    Connections {
        target: root.activePlayer
        ignoreUnknownSignals: true
        function onPositionChanged() {
            if (!root.userSeeking && root.activePlayer) {
                root.displayPosition = Math.max(0, root.activePlayer.position || 0);
            }
        }
        function onTrackChanged() {
            root.syncPosition();
        }
        function onPlaybackStatusChanged() {
            root.syncPosition();
        }
    }

    // Smooth live progress ticker (only runs when playing and card is visible)
    Timer {
        id: positionTimer
        interval: 500
        repeat: true
        running: root.isPlaying && !root.userSeeking && (!root.inPanel || root.expanded)
        onTriggered: {
            if (!root.activePlayer) return;
            var rate = root.activePlayer.rate > 0 ? root.activePlayer.rate : 1.0;
            var nextPos = root.displayPosition + (500000 * rate);
            root.displayPosition = root.trackLength > 0 ? Math.min(root.trackLength, nextPos) : nextPos;
        }
    }

    // Periodic exact sync with player D-Bus position while card is open
    Timer {
        id: resyncTimer
        interval: 5000
        repeat: true
        running: positionTimer.running
        onTriggered: root.syncPosition()
    }

    onExpandedChanged: {
        if (expanded) {
            syncPosition();
        }
    }

    Component.onCompleted: {
        refreshPlayers();
    }

    compactRepresentation: CompactRepresentation {
        mainRoot: root
    }

    fullRepresentation: FullRepresentation {
        mainRoot: root
    }
}
