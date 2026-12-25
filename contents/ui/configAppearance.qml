import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Dialogs
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.plasma.plasmoid
import "Translations.js" as T

KCM.SimpleKCM {
    id: configAppearance

    property int cfg_cardLayout
    property int cfg_cardScale
    property alias cfg_showEqualizer: equalizerCheck.checked
    property int cfg_equalizerColorMode
    property string cfg_customEqualizerColor: "#3DAEE9"
    property alias cfg_transparentBackground: transparentBgCheck.checked
    property int cfg_backgroundOpacity
    property int cfg_cornerRadius
    property alias cfg_useBlurredBackground: blurBgCheck.checked
    property int cfg_blurDimOpacity
    property alias cfg_adaptiveAccent: adaptiveAccentCheck.checked
    property int cfg_fontScale
    property alias cfg_customTextColorEnabled: customTextColorCheck.checked
    property string cfg_customTextColor: "#FFFFFF"
    property alias cfg_textShadow: textShadowCheck.checked
    property string cfg_language: Plasmoid.configuration.language

    readonly property string lang: cfg_language
    readonly property var langValues: ["auto", "en", "tr"]

    ColorDialog {
        id: textColorDialog
        selectedColor: configAppearance.cfg_customTextColor
        onAccepted: {
            configAppearance.cfg_customTextColor = selectedColor.toString();
        }
    }

    ColorDialog {
        id: eqColorDialog
        selectedColor: configAppearance.cfg_customEqualizerColor
        onAccepted: {
            configAppearance.cfg_customEqualizerColor = selectedColor.toString();
        }
    }

    Kirigami.FormLayout {
        // Section: Layout & Size
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: T.tr("sec_layout", configAppearance.lang)
        }

        QQC2.ComboBox {
            id: cardLayoutCombo
            Kirigami.FormData.label: T.tr("card_layout", configAppearance.lang)
            model: [
                T.tr("layout_vertical", configAppearance.lang),
                T.tr("layout_horizontal", configAppearance.lang)
            ]
            currentIndex: cfg_cardLayout
            onActivated: function(idx) {
                cfg_cardLayout = idx;
            }
        }

        RowLayout {
            Kirigami.FormData.label: T.tr("card_scale", configAppearance.lang)
            spacing: Kirigami.Units.smallSpacing

            QQC2.Slider {
                id: cardScaleSlider
                from: 80
                to: 140
                stepSize: 10
                value: cfg_cardScale
                onMoved: cfg_cardScale = Math.round(value)
                Layout.preferredWidth: Kirigami.Units.gridUnit * 10
            }

            QQC2.Label {
                text: Math.round(cardScaleSlider.value) + "%"
                Layout.minimumWidth: Kirigami.Units.gridUnit * 2.5
            }
        }

        QQC2.CheckBox {
            id: equalizerCheck
            text: T.tr("show_equalizer", configAppearance.lang)
        }

        QQC2.ComboBox {
            id: eqColorModeCombo
            Kirigami.FormData.label: T.tr("eq_color_mode", configAppearance.lang)
            enabled: equalizerCheck.checked
            model: [
                T.tr("eq_mode_theme", configAppearance.lang),
                T.tr("eq_mode_adaptive", configAppearance.lang),
                T.tr("eq_mode_custom", configAppearance.lang)
            ]
            currentIndex: cfg_equalizerColorMode
            onActivated: function(idx) {
                cfg_equalizerColorMode = idx;
            }
        }

        RowLayout {
            Kirigami.FormData.label: T.tr("eq_color_label", configAppearance.lang)
            visible: cfg_equalizerColorMode === 2
            enabled: equalizerCheck.checked && cfg_equalizerColorMode === 2
            spacing: Kirigami.Units.smallSpacing

            QQC2.Button {
                implicitWidth: 44
                implicitHeight: 26
                onClicked: eqColorDialog.open()

                background: Rectangle {
                    radius: 4
                    color: configAppearance.cfg_customEqualizerColor
                    border.width: 1
                    border.color: Qt.alpha(Kirigami.Theme.textColor, 0.35)
                }
            }

            QQC2.TextField {
                Layout.preferredWidth: 100
                text: configAppearance.cfg_customEqualizerColor
                onEditingFinished: {
                    if (/^#([0-9a-fA-F]{6}|[0-9a-fA-F]{8})$/.test(text.trim())) {
                        configAppearance.cfg_customEqualizerColor = text.trim();
                    }
                }
            }
        }

        // Section: Background & Colors
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: T.tr("sec_visual", configAppearance.lang)
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            QQC2.CheckBox {
                id: transparentBgCheck
                text: T.tr("transparent_bg", configAppearance.lang)
            }

            QQC2.Label {
                Layout.fillWidth: true
                Layout.leftMargin: Kirigami.Units.gridUnit * 1.4
                text: T.tr("transparent_bg_hint", configAppearance.lang)
                font: Kirigami.Theme.smallFont
                opacity: 0.7
                wrapMode: Text.WordWrap
            }
        }

        RowLayout {
            Kirigami.FormData.label: T.tr("bg_opacity", configAppearance.lang)
            enabled: transparentBgCheck.checked
            spacing: Kirigami.Units.smallSpacing

            QQC2.Slider {
                id: bgOpacitySlider
                from: 0
                to: 100
                stepSize: 5
                value: cfg_backgroundOpacity
                onMoved: cfg_backgroundOpacity = Math.round(value)
                Layout.preferredWidth: Kirigami.Units.gridUnit * 10
            }

            QQC2.Label {
                text: Math.round(bgOpacitySlider.value) + "%"
                Layout.minimumWidth: Kirigami.Units.gridUnit * 2.5
            }
        }

        RowLayout {
            Kirigami.FormData.label: T.tr("corner_radius", configAppearance.lang)
            spacing: Kirigami.Units.smallSpacing

            QQC2.Slider {
                id: cornerRadiusSlider
                from: 0
                to: 28
                stepSize: 2
                value: cfg_cornerRadius
                onMoved: cfg_cornerRadius = Math.round(value)
                Layout.preferredWidth: Kirigami.Units.gridUnit * 10
            }

            QQC2.Label {
                text: Math.round(cornerRadiusSlider.value) + " px"
                Layout.minimumWidth: Kirigami.Units.gridUnit * 2.5
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            QQC2.CheckBox {
                id: blurBgCheck
                text: T.tr("use_blurred_bg", configAppearance.lang)
            }

            QQC2.Label {
                Layout.fillWidth: true
                Layout.leftMargin: Kirigami.Units.gridUnit * 1.4
                text: T.tr("use_blurred_bg_hint", configAppearance.lang)
                font: Kirigami.Theme.smallFont
                opacity: 0.7
                wrapMode: Text.WordWrap
            }
        }

        RowLayout {
            Kirigami.FormData.label: T.tr("blur_dim_opacity", configAppearance.lang)
            enabled: blurBgCheck.checked
            spacing: Kirigami.Units.smallSpacing

            QQC2.Slider {
                id: dimSlider
                from: 20
                to: 85
                stepSize: 5
                value: cfg_blurDimOpacity
                onMoved: cfg_blurDimOpacity = Math.round(value)
                Layout.preferredWidth: Kirigami.Units.gridUnit * 10
            }

            QQC2.Label {
                text: Math.round(dimSlider.value) + "%"
                Layout.minimumWidth: Kirigami.Units.gridUnit * 2.5
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            QQC2.CheckBox {
                id: adaptiveAccentCheck
                text: T.tr("adaptive_accent", configAppearance.lang)
            }

            QQC2.Label {
                Layout.fillWidth: true
                Layout.leftMargin: Kirigami.Units.gridUnit * 1.4
                text: T.tr("adaptive_accent_hint", configAppearance.lang)
                font: Kirigami.Theme.smallFont
                opacity: 0.7
                wrapMode: Text.WordWrap
            }
        }

        // Section: Typography
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: T.tr("sec_typography", configAppearance.lang)
        }

        RowLayout {
            Kirigami.FormData.label: T.tr("font_scale", configAppearance.lang)
            spacing: Kirigami.Units.smallSpacing

            QQC2.Slider {
                id: fontScaleSlider
                from: 80
                to: 140
                stepSize: 5
                value: cfg_fontScale
                onMoved: cfg_fontScale = Math.round(value)
                Layout.preferredWidth: Kirigami.Units.gridUnit * 10
            }

            QQC2.Label {
                text: Math.round(fontScaleSlider.value) + "%"
                Layout.minimumWidth: Kirigami.Units.gridUnit * 2.5
            }
        }

        QQC2.CheckBox {
            id: customTextColorCheck
            text: T.tr("custom_text_color", configAppearance.lang)
        }

        RowLayout {
            Kirigami.FormData.label: T.tr("text_color_label", configAppearance.lang)
            enabled: customTextColorCheck.checked
            spacing: Kirigami.Units.smallSpacing

            QQC2.Button {
                implicitWidth: 44
                implicitHeight: 26
                onClicked: textColorDialog.open()

                background: Rectangle {
                    radius: 4
                    color: configAppearance.cfg_customTextColor
                    border.width: 1
                    border.color: Qt.alpha(Kirigami.Theme.textColor, 0.35)
                }
            }

            QQC2.TextField {
                Layout.preferredWidth: 100
                text: configAppearance.cfg_customTextColor
                onEditingFinished: {
                    if (/^#([0-9a-fA-F]{6}|[0-9a-fA-F]{8})$/.test(text.trim())) {
                        configAppearance.cfg_customTextColor = text.trim();
                    }
                }
            }
        }

        QQC2.CheckBox {
            id: textShadowCheck
            text: T.tr("text_shadow", configAppearance.lang)
        }

        // Section: Language
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: T.tr("sec_language", configAppearance.lang)
        }

        QQC2.ComboBox {
            id: langCombo
            Kirigami.FormData.label: T.tr("language_label", configAppearance.lang)
            model: [
                T.tr("lang_auto", configAppearance.lang),
                T.tr("lang_en", configAppearance.lang),
                T.tr("lang_tr", configAppearance.lang)
            ]
            currentIndex: Math.max(0, configAppearance.langValues.indexOf(cfg_language))
            onActivated: function(idx) {
                cfg_language = configAppearance.langValues[idx];
            }
        }
    }
}
