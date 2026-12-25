import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.plasma.plasmoid
import "Translations.js" as T

KCM.SimpleKCM {
    id: configGeneral

    readonly property string lang: Plasmoid.configuration.language

    property alias cfg_showPanelAlbumArt: showPanelArtCheck.checked
    property int cfg_panelTextMode
    property int cfg_panelControlsMode
    property alias cfg_panelMaxWidth: maxWidthSpin.value
    property alias cfg_scrollLongText: scrollTextCheck.checked
    property alias cfg_showShuffleRepeat: shuffleRepeatCheck.checked
    property alias cfg_showVolumeSlider: volumeSliderCheck.checked
    property alias cfg_enableLyrics: lyricsCheck.checked
    property int cfg_wheelAction
    property alias cfg_hideWhenIdle: hideWhenIdleCheck.checked
    property alias cfg_ignoredPlayers: ignoredPlayersField.text

    Kirigami.FormLayout {
        // Section: Panel View
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: T.tr("sec_panel", configGeneral.lang)
        }

        QQC2.CheckBox {
            id: showPanelArtCheck
            text: T.tr("show_panel_art", configGeneral.lang)
        }

        QQC2.ComboBox {
            id: textModeCombo
            Kirigami.FormData.label: T.tr("panel_text_mode", configGeneral.lang)
            model: [
                T.tr("text_title_artist", configGeneral.lang),
                T.tr("text_title_only", configGeneral.lang),
                T.tr("text_hidden", configGeneral.lang)
            ]
            currentIndex: cfg_panelTextMode
            onActivated: function(idx) {
                cfg_panelTextMode = idx;
            }
        }

        QQC2.ComboBox {
            id: controlsModeCombo
            Kirigami.FormData.label: T.tr("panel_controls_mode", configGeneral.lang)
            model: [
                T.tr("controls_full", configGeneral.lang),
                T.tr("controls_play_only", configGeneral.lang),
                T.tr("controls_hover", configGeneral.lang),
                T.tr("controls_hidden", configGeneral.lang)
            ]
            currentIndex: cfg_panelControlsMode
            onActivated: function(idx) {
                cfg_panelControlsMode = idx;
            }
        }

        QQC2.SpinBox {
            id: maxWidthSpin
            Kirigami.FormData.label: T.tr("panel_max_width", configGeneral.lang)
            from: 80
            to: 500
            stepSize: 10
            editable: true
            textFromValue: function(value) { return value + " px"; }
            valueFromText: function(text) { return parseInt(text, 10) || 220; }
        }

        QQC2.CheckBox {
            id: scrollTextCheck
            text: T.tr("scroll_long_text", configGeneral.lang)
        }

        // Section: Card Controls & Extras
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: T.tr("sec_extra_controls", configGeneral.lang)
        }

        QQC2.CheckBox {
            id: shuffleRepeatCheck
            text: T.tr("show_shuffle_repeat", configGeneral.lang)
        }

        QQC2.CheckBox {
            id: volumeSliderCheck
            text: T.tr("show_volume_slider", configGeneral.lang)
        }

        QQC2.CheckBox {
            id: lyricsCheck
            text: T.tr("enable_lyrics", configGeneral.lang)
        }

        // Section: Interaction & Behavior
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: T.tr("sec_interaction", configGeneral.lang)
        }

        QQC2.ComboBox {
            id: wheelActionCombo
            Kirigami.FormData.label: T.tr("wheel_action", configGeneral.lang)
            model: [
                T.tr("wheel_volume", configGeneral.lang),
                T.tr("wheel_track", configGeneral.lang),
                T.tr("wheel_none", configGeneral.lang)
            ]
            currentIndex: cfg_wheelAction
            onActivated: function(idx) {
                cfg_wheelAction = idx;
            }
        }

        QQC2.CheckBox {
            id: hideWhenIdleCheck
            text: T.tr("hide_when_idle", configGeneral.lang)
        }

        // Section: Media Players
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: T.tr("sec_players", configGeneral.lang)
        }

        ColumnLayout {
            Kirigami.FormData.label: T.tr("ignored_players", configGeneral.lang)
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            QQC2.TextField {
                id: ignoredPlayersField
                Layout.fillWidth: true
                placeholderText: T.tr("ignored_players_placeholder", configGeneral.lang)
            }

            QQC2.Label {
                Layout.fillWidth: true
                text: T.tr("ignored_players_hint", configGeneral.lang)
                font: Kirigami.Theme.smallFont
                opacity: 0.7
                wrapMode: Text.WordWrap
            }
        }
    }
}
