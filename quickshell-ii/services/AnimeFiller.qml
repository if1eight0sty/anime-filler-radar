pragma Singleton
pragma ComponentBehavior: Bound

import qs.modules.common
import qs.modules.common.functions
import QtQuick
import Quickshell
import Quickshell.Io

/**
 * Watches ~/.cache/anime-filler-watch/state.json updated by the
 * anime-filler-watch daemon and exposes live anime filler metadata.
 */
Singleton {
    id: root

    readonly property string statePath: FileUtils.trimFileProtocol(`${Directories.genericCache}/anime-filler-watch/state.json`)

    property bool active: false
    property string status: "none"       // filler | mixed | manga_canon | anime_canon | unknown | none
    property string label: ""
    property string show: ""
    property int episode: 0
    property string episodeTitle: ""
    property string arcName: ""
    property string verdict: ""          // must_watch | worth_watching | watch_mixed | optional | skip | ""
    property string verdictLabel: ""
    property string description: ""
    property string episodeSynopsis: ""
    property real rating: 0
    property int nextCanon: 0
    property string nextCanonTitle: ""
    property int fillerArcStart: 0
    property int fillerArcEnd: 0
    property int fillerArcLength: 0
    property string source: ""
    property string sourceUrl: ""
    property string player: ""
    property string playbackStatus: ""

    readonly property bool isFiller: active && status === "filler"
    readonly property bool isMixed: active && status === "mixed"
    readonly property bool isCanon: active && (status === "manga_canon" || status === "anime_canon")
    readonly property bool isAlert: isFiller || isMixed
    readonly property bool isMustWatchFiller: isFiller && verdict === "must_watch"

    function applyState(rawText) {
        if (!rawText || rawText.trim().length === 0) return;
        try {
            const data = JSON.parse(rawText);
            root.active = Boolean(data.active);
            root.status = data.status ?? "none";
            root.label = data.label ?? "";
            root.show = data.show ?? "";
            root.episode = Number(data.episode ?? 0);
            root.episodeTitle = data.episode_title ?? "";
            root.arcName = data.arc_name ?? "";
            root.verdict = data.verdict ?? "";
            root.verdictLabel = data.verdict_label ?? "";
            root.description = data.description ?? "";
            root.episodeSynopsis = data.episode_synopsis ?? "";
            root.rating = Number(data.rating ?? 0);
            root.nextCanon = Number(data.next_canon ?? 0);
            root.nextCanonTitle = data.next_canon_title ?? "";
            root.fillerArcStart = Number(data.filler_arc_start ?? 0);
            root.fillerArcEnd = Number(data.filler_arc_end ?? 0);
            root.fillerArcLength = Number(data.filler_arc_length ?? 0);
            root.source = data.source ?? "";
            root.sourceUrl = data.source_url ?? "";
            root.player = data.player ?? "";
            root.playbackStatus = data.playback_status ?? "";
        } catch (e) {
            // Partial write race — delayedRead will retry cleanly
        }
    }

    function refresh() {
        Quickshell.execDetached([FileUtils.trimFileProtocol(`${Directories.home}/.local/bin/anime-filler-watch`), "--once"]);
    }

    function openSourceUrl() {
        if (root.sourceUrl && root.sourceUrl.length > 0) {
            Quickshell.execDetached(["xdg-open", root.sourceUrl]);
        }
    }

    Timer {
        id: delayedRead
        interval: 60
        repeat: false
        onTriggered: root.applyState(stateFileView.text())
    }

    Timer {
        id: missingFileRetry
        interval: 5000
        repeat: true
        running: false
        onTriggered: {
            stateFileView.path = "";
            stateFileView.path = Qt.resolvedUrl(root.statePath);
        }
    }

    FileView {
        id: stateFileView
        path: Qt.resolvedUrl(root.statePath)
        watchChanges: true
        onFileChanged: {
            this.reload();
            delayedRead.restart();
        }
        onLoaded: {
            missingFileRetry.stop();
            root.applyState(stateFileView.text());
            console.info(`[AnimeFiller] Loaded state: active=${root.active} show=${root.show} ep=${root.episode} status=${root.status} verdict=${root.verdict}`);
        }
        onLoadFailed: {
            root.active = false;
            missingFileRetry.start();
        }
    }
}
