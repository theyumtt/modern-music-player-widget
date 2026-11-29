import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.plasma.plasmoid
import "Translations.js" as T

KCM.SimpleKCM {
    id: configAppearance

    property alias cfg_transparentBackground: transparentBgCheck.checked
    property int cfg_backgroundOpacity
    property int cfg_cornerRadius
    property alias cfg_useBlurredBackground: blurBgCheck.checked
    property int cfg_blurDimOpacity
    property string cfg_language: Plasmoid.configuration.language

    readonly property string lang: cfg_language
    readonly property var langValues: ["auto", "en", "tr"]

    Kirigami.FormLayout {
        // Section: Card Style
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
