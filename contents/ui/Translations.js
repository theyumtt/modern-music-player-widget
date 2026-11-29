.pragma library

var strings = {
    en: {
        // Categories
        "cat_general": "General",
        "cat_appearance": "Appearance",

        // Playback & UI
        "no_media": "No media playing",
        "no_media_hint": "Start a media player to control playback",
        "unknown_track": "Unknown Track",
        "unknown_artist": "Unknown Artist",
        "auto_player": "Auto",
        "previous": "Previous",
        "play": "Play",
        "pause": "Pause",
        "next": "Next",
        "open_player": "Open player window",
        "switch_player": "Switch player",

        // General settings
        "sec_panel": "Panel View",
        "show_panel_art": "Show album art in panel",
        "panel_text_mode": "Panel text:",
        "text_title_artist": "Title & Artist",
        "text_title_only": "Title only",
        "text_hidden": "Hidden",
        "panel_controls_mode": "Panel controls:",
        "controls_full": "Previous / Play-Pause / Next",
        "controls_play_only": "Play / Pause only",
        "controls_hover": "Show controls on hover",
        "controls_hidden": "Hidden (popup only)",
        "panel_max_width": "Maximum text width:",
        "scroll_long_text": "Scroll long track titles",

        "sec_interaction": "Interaction & Behavior",
        "wheel_action": "Mouse wheel action:",
        "wheel_volume": "Adjust player volume",
        "wheel_track": "Previous / Next track",
        "wheel_none": "Disabled",
        "hide_when_idle": "Auto-hide in panel when no media is playing",

        "sec_players": "Media Players",
        "ignored_players": "Ignored players:",
        "ignored_players_placeholder": "e.g. firefox, chromium, vlc",
        "ignored_players_hint": "Comma-separated player names to exclude (case-insensitive).",

        // Appearance settings
        "sec_visual": "Card Style",
        "transparent_bg": "Transparent background",
        "transparent_bg_hint": "Removes the default Plasma card frame (on desktop and panel popup) and lets you control background opacity.",
        "bg_opacity": "Background opacity:",
        "corner_radius": "Corner radius:",
        "use_blurred_bg": "Blurred album art background",
        "use_blurred_bg_hint": "Uses the current track's album cover as a soft blurred background on the card.",
        "blur_dim_opacity": "Background dim level:",

        "sec_language": "Language",
        "language_label": "Interface language:",
        "lang_auto": "Automatic (System)",
        "lang_en": "English",
        "lang_tr": "Türkçe"
    },
    tr: {
        // Categories
        "cat_general": "Genel",
        "cat_appearance": "Görünüm",

        // Playback & UI
        "no_media": "Medya çalmıyor",
        "no_media_hint": "Kontrol etmek için bir medya oynatıcı başlatın",
        "unknown_track": "Bilinmeyen Parça",
        "unknown_artist": "Bilinmeyen Sanatçı",
        "auto_player": "Otomatik",
        "previous": "Önceki",
        "play": "Oynat",
        "pause": "Duraklat",
        "next": "Sonraki",
        "open_player": "Oynatıcı penceresini aç",
        "switch_player": "Oynatıcı değiştir",

        // General settings
        "sec_panel": "Panel Görünümü",
        "show_panel_art": "Panelde albüm kapağını göster",
        "panel_text_mode": "Panel metni:",
        "text_title_artist": "Şarkı adı ve Sanatçı",
        "text_title_only": "Sadece şarkı adı",
        "text_hidden": "Gizli",
        "panel_controls_mode": "Panel kontrolleri:",
        "controls_full": "Önceki / Oynat-Duraklat / Sonraki",
        "controls_play_only": "Sadece Oynat / Duraklat",
        "controls_hover": "Fareyle üzerine gelince göster",
        "controls_hidden": "Gizli (sadece açılır kartta)",
        "panel_max_width": "Maksimum metin genişliği:",
        "scroll_long_text": "Uzun şarkı adlarını kaydır",

        "sec_interaction": "Etkileşim ve Davranış",
        "wheel_action": "Fare tekerleği:",
        "wheel_volume": "Oynatıcı sesini ayarla",
        "wheel_track": "Önceki / Sonraki parça",
        "wheel_none": "Devre dışı",
        "hide_when_idle": "Medya çalmıyorken panelde gizle",

        "sec_players": "Medya Oynatıcılar",
        "ignored_players": "Yoksayılan oynatıcılar:",
        "ignored_players_placeholder": "örn. firefox, chromium, vlc",
        "ignored_players_hint": "Hariç tutulacak oynatıcı adlarını virgülle ayırın (büyük/küçük harf duyarsız).",

        // Appearance settings
        "sec_visual": "Kart Stili",
        "transparent_bg": "Saydam arkaplan",
        "transparent_bg_hint": "Varsayılan Plasma çerçevesini (masaüstü ve panel açılır kartında) kaldırır ve arkaplan opaklığını ayarlamanızı sağlar.",
        "bg_opacity": "Arkaplan opaklığı:",
        "corner_radius": "Kenar yuvarlatma:",
        "use_blurred_bg": "Bulanık albüm kapağı arkaplanı",
        "use_blurred_bg_hint": "Kart üzerinde çalan parçanın albüm kapağını yumuşak bulanık arkaplan olarak kullanır.",
        "blur_dim_opacity": "Arkaplan karartma düzeyi:",

        "sec_language": "Dil",
        "language_label": "Arayüz dili:",
        "lang_auto": "Otomatik (Sistem)",
        "lang_en": "English",
        "lang_tr": "Türkçe"
    }
};

function resolveLang(langSetting) {
    if (langSetting === "tr" || langSetting === "en") {
        return langSetting;
    }
    var sys = Qt.locale().name.toLowerCase();
    return sys.indexOf("tr") === 0 ? "tr" : "en";
}

function tr(key, langSetting) {
    var lang = resolveLang(langSetting);
    var dict = strings[lang] || strings.en;
    if (dict[key] !== undefined) {
        return dict[key];
    }
    return strings.en[key] || key;
}

function formatTime(microseconds) {
    if (!microseconds || microseconds <= 0 || isNaN(microseconds)) {
        return "0:00";
    }
    var totalSeconds = Math.floor(microseconds / 1000000);
    var hours = Math.floor(totalSeconds / 3600);
    var minutes = Math.floor((totalSeconds % 3600) / 60);
    var seconds = totalSeconds % 60;
    var secStr = seconds < 10 ? "0" + seconds : "" + seconds;
    if (hours > 0) {
        var minStr = minutes < 10 ? "0" + minutes : "" + minutes;
        return hours + ":" + minStr + ":" + secStr;
    }
    return minutes + ":" + secStr;
}
