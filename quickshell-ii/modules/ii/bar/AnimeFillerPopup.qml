import qs.modules.common
import qs.modules.common.widgets
import qs.services
import QtQuick
import QtQuick.Layouts

StyledPopup {
    id: root

    readonly property color verdictBg: {
        if (AnimeFiller.verdict === "must_watch" || AnimeFiller.verdict === "worth_watching")
            return Appearance.m3colors.m3successContainer;
        if (AnimeFiller.verdict === "optional" || AnimeFiller.verdict === "watch_mixed")
            return Appearance.m3colors.darkmode ? "#5c3d00" : "#ffe0b2";
        return Appearance.m3colors.m3errorContainer;
    }

    readonly property color verdictFg: {
        if (AnimeFiller.verdict === "must_watch" || AnimeFiller.verdict === "worth_watching")
            return Appearance.m3colors.m3onSuccessContainer;
        if (AnimeFiller.verdict === "optional" || AnimeFiller.verdict === "watch_mixed")
            return Appearance.m3colors.darkmode ? "#ffd180" : "#5c3d00";
        return Appearance.m3colors.m3onErrorContainer;
    }

    readonly property string verdictIcon: {
        if (AnimeFiller.verdict === "must_watch") return "local_fire_department";
        if (AnimeFiller.verdict === "worth_watching") return "star";
        if (AnimeFiller.verdict === "watch_mixed") return "splitscreen";
        if (AnimeFiller.verdict === "optional") return "help";
        return "fast_forward";
    }

    ColumnLayout {
        id: columnLayout
        anchors.centerIn: parent
        spacing: 5

        StyledPopupHeaderRow {
            icon: AnimeFiller.isMustWatchFiller ? "star" : (AnimeFiller.isFiller ? "warning" : (AnimeFiller.isMixed ? "splitscreen" : "verified"))
            label: AnimeFiller.show || Translation.tr("Anime Filler Radar")
        }

        // Watch / Skip verdict pill (shown for filler & mixed)
        Rectangle {
            visible: AnimeFiller.verdictLabel !== ""
            Layout.fillWidth: true
            implicitWidth: Math.min(340, verdictRow.implicitWidth + 16)
            implicitHeight: verdictRow.implicitHeight + 10
            radius: Appearance.rounding.verysmall
            color: root.verdictBg

            RowLayout {
                id: verdictRow
                anchors {
                    fill: parent
                    leftMargin: 8
                    rightMargin: 8
                }
                spacing: 6

                MaterialSymbol {
                    Layout.alignment: Qt.AlignVCenter
                    fill: 1
                    text: root.verdictIcon
                    iconSize: Appearance.font.pixelSize.normal
                    color: root.verdictFg
                }

                StyledText {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                    elide: Text.ElideRight
                    font {
                        pixelSize: Appearance.font.pixelSize.small
                        weight: Font.DemiBold
                    }
                    color: root.verdictFg
                    text: AnimeFiller.arcName
                        ? `${AnimeFiller.verdictLabel} • ${AnimeFiller.arcName}`
                        : AnimeFiller.verdictLabel
                }
            }
        }

        // Short filler range description box
        Rectangle {
            visible: AnimeFiller.description !== ""
            Layout.fillWidth: true
            implicitWidth: 340
            implicitHeight: descText.implicitHeight + 14
            radius: Appearance.rounding.verysmall
            color: Appearance.m3colors.m3surfaceContainerHigh

            StyledText {
                id: descText
                anchors {
                    left: parent.left
                    right: parent.right
                    verticalCenter: parent.verticalCenter
                    margins: 8
                }
                wrapMode: Text.WordWrap
                font.pixelSize: Appearance.font.pixelSize.smaller
                color: Appearance.colors.colOnSurfaceVariant
                text: AnimeFiller.description
            }
        }

        StyledPopupValueRow {
            Layout.fillWidth: true
            icon: "movie"
            label: Translation.tr("Episode:")
            value: AnimeFiller.episodeTitle
                ? `Ep ${AnimeFiller.episode} — ${AnimeFiller.episodeTitle}`
                : `Ep ${AnimeFiller.episode}`
        }

        StyledPopupValueRow {
            Layout.fillWidth: true
            icon: AnimeFiller.isFiller ? "report" : (AnimeFiller.isMixed ? "info" : "check_circle")
            label: Translation.tr("Status:")
            value: AnimeFiller.label || AnimeFiller.status
        }

        StyledPopupValueRow {
            Layout.fillWidth: true
            visible: AnimeFiller.fillerArcLength > 1 && AnimeFiller.fillerArcEnd >= AnimeFiller.episode
            icon: "timeline"
            label: Translation.tr("Filler range:")
            value: `Ep ${AnimeFiller.fillerArcStart || AnimeFiller.episode}–${AnimeFiller.fillerArcEnd} (${AnimeFiller.fillerArcLength} eps)`
        }

        StyledPopupValueRow {
            Layout.fillWidth: true
            visible: AnimeFiller.nextCanon > 0
            icon: "skip_next"
            label: Translation.tr("Next canon:")
            value: AnimeFiller.nextCanonTitle
                ? `Ep ${AnimeFiller.nextCanon} — ${AnimeFiller.nextCanonTitle}`
                : `Ep ${AnimeFiller.nextCanon}`
        }

        StyledPopupValueRow {
            Layout.fillWidth: true
            visible: AnimeFiller.source !== ""
            icon: "database"
            label: Translation.tr("Source:")
            value: AnimeFiller.rating > 0
                ? `${AnimeFiller.source} • ${AnimeFiller.rating.toFixed(1)}/10`
                : AnimeFiller.source
        }

        StyledText {
            Layout.topMargin: 2
            font.pixelSize: Appearance.font.pixelSize.smaller
            color: Appearance.colors.colSubtext
            text: Translation.tr("Click: open filler guide • Right-click: refresh")
        }
    }
}
