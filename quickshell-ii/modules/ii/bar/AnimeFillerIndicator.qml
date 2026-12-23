pragma ComponentBehavior: Bound

import qs.modules.common
import qs.modules.common.widgets
import qs.services
import QtQuick
import QtQuick.Layouts

MouseArea {
    id: root

    visible: AnimeFiller.active
    implicitWidth: visible ? pill.implicitWidth : 0
    implicitHeight: Appearance.sizes.barHeight

    acceptedButtons: Qt.LeftButton | Qt.RightButton
    hoverEnabled: !Config.options.bar.tooltips.clickToShow
    cursorShape: Qt.PointingHandCursor

    onPressed: (mouse) => {
        if (mouse.button === Qt.LeftButton) {
            AnimeFiller.openSourceUrl();
        } else if (mouse.button === Qt.RightButton) {
            AnimeFiller.refresh();
        }
    }

    readonly property color pillBg: {
        if (AnimeFiller.isFiller) return Appearance.m3colors.m3errorContainer;
        if (AnimeFiller.isMixed) return Appearance.m3colors.darkmode ? "#5c3d00" : "#ffe0b2";
        if (AnimeFiller.status === "anime_canon") return Appearance.m3colors.m3secondaryContainer;
        return Appearance.m3colors.m3successContainer;
    }

    readonly property color pillFg: {
        if (AnimeFiller.isFiller) return Appearance.m3colors.m3onErrorContainer;
        if (AnimeFiller.isMixed) return Appearance.m3colors.darkmode ? "#ffd180" : "#5c3d00";
        if (AnimeFiller.status === "anime_canon") return Appearance.m3colors.m3onSecondaryContainer;
        return Appearance.m3colors.m3onSuccessContainer;
    }

    readonly property string pillIcon: {
        if (AnimeFiller.isMustWatchFiller) return "star";
        if (AnimeFiller.isFiller) return "warning";
        if (AnimeFiller.isMixed) return "splitscreen";
        if (AnimeFiller.status === "anime_canon") return "auto_awesome";
        return "verified";
    }

    readonly property string pillText: {
        if (AnimeFiller.isFiller) {
            const tag = AnimeFiller.isMustWatchFiller ? "FILLER ★" : "FILLER";
            return AnimeFiller.nextCanon > 0
                ? `${tag} • Ep ${AnimeFiller.episode} → ${AnimeFiller.nextCanon}`
                : `${tag} • Ep ${AnimeFiller.episode}`;
        }
        if (AnimeFiller.isMixed) {
            return `MIXED • Ep ${AnimeFiller.episode}`;
        }
        if (AnimeFiller.status === "anime_canon") {
            return `ANIME CANON • Ep ${AnimeFiller.episode}`;
        }
        return `CANON • Ep ${AnimeFiller.episode}`;
    }

    Rectangle {
        id: pill
        anchors.centerIn: parent
        implicitWidth: contentRow.implicitWidth + 16
        implicitHeight: Math.min(26, Appearance.sizes.baseBarHeight - 10)
        radius: Appearance.rounding.full
        color: root.pillBg

        Behavior on color {
            animation: Appearance.animation.elementMoveFast.colorAnimation.createObject(this)
        }

        RowLayout {
            id: contentRow
            anchors.centerIn: parent
            spacing: 5

            MaterialSymbol {
                Layout.alignment: Qt.AlignVCenter
                fill: 1
                text: root.pillIcon
                iconSize: Appearance.font.pixelSize.normal
                color: root.pillFg
            }

            StyledText {
                Layout.alignment: Qt.AlignVCenter
                font {
                    pixelSize: Appearance.font.pixelSize.smaller
                    weight: AnimeFiller.isAlert ? Font.Bold : Font.Medium
                }
                color: root.pillFg
                text: root.pillText
            }
        }
    }

    AnimeFillerPopup {
        id: fillerPopup
        hoverTarget: root
    }
}
