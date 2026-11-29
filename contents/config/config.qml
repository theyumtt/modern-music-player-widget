import QtQuick
import org.kde.plasma.configuration
import org.kde.plasma.plasmoid
import "../ui/Translations.js" as T

ConfigModel {
    ConfigCategory {
        name: T.tr("cat_general", Plasmoid.configuration.language)
        icon: "preferences-system"
        source: "configGeneral.qml"
    }
    ConfigCategory {
        name: T.tr("cat_appearance", Plasmoid.configuration.language)
        icon: "preferences-desktop-color"
        source: "configAppearance.qml"
    }
}
