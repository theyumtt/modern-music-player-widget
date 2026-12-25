import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami
import "Translations.js" as T

Item {
    id: lyricsRoot

    required property var mainRoot
    property color fgColor: Kirigami.Theme.textColor
    property color fgMutedColor: Qt.alpha(Kirigami.Theme.textColor, 0.65)
    property color accentColor: Kirigami.Theme.highlightColor
    property real fontScale: 1.0

    signal closeRequested()

    property string loadedKey: ""
    property string stateMode: "idle" // "loading" | "synced" | "plain" | "empty" | "error"
    property var syncedLines: []      // [{ timeUs: number, text: string }]
    property string plainText: ""
    property int activeLineIndex: -1

    function currentTrackKey() {
        return (mainRoot.trackArtist || "") + "|" + (mainRoot.trackTitle || "");
    }

    function parseLrc(lrcText) {
        var result = [];
        var rawLines = lrcText.split(/\r?\n/);
        var timeRe = /\[(\d{1,2}):(\d{2})(?:\.(\d{1,3}))?\]/g;
        for (var i = 0; i < rawLines.length; i++) {
            var line = rawLines[i];
            var timestamps = [];
            var match;
            timeRe.lastIndex = 0;
            while ((match = timeRe.exec(line)) !== null) {
                var mins = parseInt(match[1], 10);
                var secs = parseInt(match[2], 10);
                var fracStr = match[3] || "0";
                var ms = fracStr.length === 2 ? parseInt(fracStr, 10) * 10
                         : fracStr.length === 1 ? parseInt(fracStr, 10) * 100
                         : parseInt(fracStr, 10);
                timestamps.push((mins * 60 + secs) * 1000000 + ms * 1000);
            }
            var text = line.replace(/\[\d{1,2}:\d{2}(?:\.\d{1,3})?\]/g, "").trim();
            if (timestamps.length > 0 && text.length > 0) {
                for (var t = 0; t < timestamps.length; t++) {
                    result.push({ timeUs: timestamps[t], text: text });
                }
            }
        }
        result.sort(function(a, b) { return a.timeUs - b.timeUs; });
        return result;
    }

    function applyLrclibRecord(record) {
        if (record && record.syncedLyrics && record.syncedLyrics.trim().length > 0) {
            var parsed = parseLrc(record.syncedLyrics);
            if (parsed.length > 0) {
                syncedLines = parsed;
                plainText = "";
                stateMode = "synced";
                updateActiveLine();
                return true;
            }
        }
        if (record && record.plainLyrics && record.plainLyrics.trim().length > 0) {
            syncedLines = [];
            plainText = record.plainLyrics.trim();
            stateMode = "plain";
            return true;
        }
        return false;
    }

    function fetchLyrics(force) {
        if (!visible || !mainRoot.hasPlayer) return;
        var key = currentTrackKey();
        if (!force && key === loadedKey && stateMode !== "idle") return;
        loadedKey = key;

        var title = (mainRoot.trackTitle || "").trim();
        var artist = (mainRoot.trackArtist || "").trim();
        if (title.length === 0) {
            stateMode = "empty";
            return;
        }

        stateMode = "loading";
        syncedLines = [];
        plainText = "";
        activeLineIndex = -1;

        var url = "https://lrclib.net/api/get?track_name=" + encodeURIComponent(title);
        if (artist.length > 0) {
            url += "&artist_name=" + encodeURIComponent(artist);
        }
        if (mainRoot.trackLength > 0) {
            url += "&duration=" + Math.round(mainRoot.trackLength / 1000000);
        }

        var xhr = new XMLHttpRequest();
        xhr.open("GET", url);
        xhr.setRequestHeader("User-Agent", "MinimalMusicPlayerKDE/1.1");
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return;
            if (key !== currentTrackKey()) return;

            if (xhr.status === 200) {
                try {
                    var data = JSON.parse(xhr.responseText);
                    if (applyLrclibRecord(data)) return;
                } catch (e) {}
            }
            // Fallback: search endpoint
            fetchLyricsSearch(title, artist, key);
        };
        xhr.send();
    }

    function fetchLyricsSearch(title, artist, key) {
        var q = artist.length > 0 ? (artist + " " + title) : title;
        var url = "https://lrclib.net/api/search?q=" + encodeURIComponent(q);
        var xhr = new XMLHttpRequest();
        xhr.open("GET", url);
        xhr.setRequestHeader("User-Agent", "MinimalMusicPlayerKDE/1.1");
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return;
            if (key !== currentTrackKey()) return;

            if (xhr.status === 200) {
                try {
                    var arr = JSON.parse(xhr.responseText);
                    if (Array.isArray(arr) && arr.length > 0) {
                        for (var i = 0; i < arr.length; i++) {
                            if (applyLrclibRecord(arr[i])) return;
                        }
                    }
                    stateMode = "empty";
                } catch (e) {
                    stateMode = "error";
                }
            } else if (xhr.status === 0) {
                stateMode = "error";
            } else {
                stateMode = "empty";
            }
        };
        xhr.send();
    }

    function scrollToLineAnimated(idx) {
        if (idx < 0 || idx >= syncedList.count) return;
        var item = syncedList.itemAtIndex(idx);
        var targetY;
        if (item) {
            targetY = item.y + (item.height / 2) - (syncedList.height / 2);
        } else {
            // Fallback if delegate not instantiated yet
            syncedList.positionViewAtIndex(idx, ListView.Center);
            return;
        }
        var maxY = Math.max(0, syncedList.contentHeight - syncedList.height);
        var clampedY = Math.max(0, Math.min(maxY, targetY));
        scrollAnim.stop();
        scrollAnim.from = syncedList.contentY;
        scrollAnim.to = clampedY;
        scrollAnim.start();
    }

    function updateActiveLine() {
        if (stateMode !== "synced" || syncedLines.length === 0) return;
        var pos = mainRoot.displayPosition;
        var idx = -1;
        for (var i = 0; i < syncedLines.length; i++) {
            if (syncedLines[i].timeUs <= pos + 350000) {
                idx = i;
            } else {
                break;
            }
        }
        if (idx !== activeLineIndex) {
            activeLineIndex = idx;
            if (idx >= 0) {
                Qt.callLater(function() { scrollToLineAnimated(idx); });
            }
        }
    }

    NumberAnimation {
        id: scrollAnim
        target: syncedList
        property: "contentY"
        duration: 420
        easing.type: Easing.OutCubic
    }

    onVisibleChanged: {
        if (visible) {
            fetchLyrics(false);
        }
    }

    Connections {
        target: lyricsRoot.mainRoot
        function onTrackTitleChanged() {
            if (lyricsRoot.visible) lyricsRoot.fetchLyrics(false);
        }
        function onTrackArtistChanged() {
            if (lyricsRoot.visible) lyricsRoot.fetchLyrics(false);
        }
        function onDisplayPositionChanged() {
            if (lyricsRoot.visible) lyricsRoot.updateActiveLine();
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: Kirigami.Units.smallSpacing

        // Header bar
        RowLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            PlasmaComponents3.Label {
                Layout.fillWidth: true
                text: mainRoot.trackTitle
                font.pointSize: Kirigami.Theme.defaultFont.pointSize * lyricsRoot.fontScale
                font.weight: Font.DemiBold
                color: lyricsRoot.fgColor
                elide: Text.ElideRight
                maximumLineCount: 1
            }

            Rectangle {
                Layout.preferredWidth: 26
                Layout.preferredHeight: 26
                radius: 13
                color: closeMouse.containsMouse ? Qt.alpha(lyricsRoot.fgColor, 0.16) : "transparent"

                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: 14
                    height: 14
                    source: "dialog-close"
                    color: lyricsRoot.fgColor
                    isMask: true
                }

                MouseArea {
                    id: closeMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: lyricsRoot.closeRequested()
                }

                PlasmaComponents3.ToolTip.text: T.tr("lyrics_close", mainRoot.lang)
                PlasmaComponents3.ToolTip.visible: closeMouse.containsMouse
            }
        }

        // Loading / Empty / Error states
        Item {
            visible: lyricsRoot.stateMode === "loading" || lyricsRoot.stateMode === "empty" || lyricsRoot.stateMode === "error"
            Layout.fillWidth: true
            Layout.fillHeight: true

            PlasmaComponents3.Label {
                anchors.centerIn: parent
                width: parent.width - Kirigami.Units.largeSpacing
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                color: lyricsRoot.fgMutedColor
                font.pointSize: Kirigami.Theme.defaultFont.pointSize * 0.95 * lyricsRoot.fontScale
                text: lyricsRoot.stateMode === "loading" ? T.tr("lyrics_loading", mainRoot.lang)
                      : lyricsRoot.stateMode === "error" ? T.tr("lyrics_error", mainRoot.lang)
                      : T.tr("lyrics_not_found", mainRoot.lang)
            }
        }

        // Synced LRC list
        ListView {
            id: syncedList
            visible: lyricsRoot.stateMode === "synced"
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: Kirigami.Units.smallSpacing + 2
            cacheBuffer: 400
            model: lyricsRoot.syncedLines

            delegate: Item {
                required property int index
                required property var modelData
                readonly property bool isCurrent: index === lyricsRoot.activeLineIndex
                width: syncedList.width
                height: lineLabel.implicitHeight + 6

                PlasmaComponents3.Label {
                    id: lineLabel
                    anchors.centerIn: parent
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    text: parent.modelData.text
                    font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.04 * lyricsRoot.fontScale
                    font.weight: parent.isCurrent ? Font.DemiBold : Font.Normal
                    color: parent.isCurrent ? lyricsRoot.fgColor : lyricsRoot.fgMutedColor
                    opacity: parent.isCurrent ? 1.0 : 0.45
                    scale: parent.isCurrent ? 1.0 : 0.91
                    transformOrigin: Item.Center

                    Behavior on opacity {
                        NumberAnimation { duration: 300; easing.type: Easing.OutCubic }
                    }
                    Behavior on scale {
                        NumberAnimation { duration: 300; easing.type: Easing.OutCubic }
                    }
                    Behavior on color {
                        ColorAnimation { duration: 280 }
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    enabled: mainRoot.canSeek
                    cursorShape: mainRoot.canSeek ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: mainRoot.seekTo(parent.modelData.timeUs)
                }
            }
        }

        // Plain lyrics fallback
        Flickable {
            visible: lyricsRoot.stateMode === "plain"
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: width
            contentHeight: plainLabel.implicitHeight
            clip: true
            flickableDirection: Flickable.VerticalFlick

            PlasmaComponents3.Label {
                id: plainLabel
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                text: lyricsRoot.plainText
                font.pointSize: Kirigami.Theme.defaultFont.pointSize * 0.94 * lyricsRoot.fontScale
                color: lyricsRoot.fgColor
                opacity: 0.9
            }
        }
    }
}
