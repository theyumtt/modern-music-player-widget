# Minimal Music Player (KDE Plasma 6)

A clean, minimalist MPRIS2 media player widget for **KDE Plasma 6**, designed to stay out of your way while giving you instant media information and playback controls on both your **panel** and **desktop**.

> 🇹🇷 [Türkçe açıklama için aşağı kaydırın](#minimal-müzik-çalar-türkçe)

---

## Features

- **Panel & Desktop Ready**: Works as a compact horizontal/vertical strip in the Plasma panel (click to open the detailed card) and directly as a minimal card on the desktop.
- **Customizable Panel Layout**: Toggle album art, choose text style (*Title & Artist*, *Title only*, or *Hidden*), choose inline controls (*Previous/Play/Next*, *Play/Pause only*, *Show on hover*, or *Popup only*), set max width, and enable smooth scrolling for long track titles.
- **System Theme, Transparent & Blurred Styles**: Matches your active KDE Plasma theme out of the box, supports a transparent desktop background with adjustable opacity (`0%–100%`), and includes an optional blurred album art background with adjustable dim overlay.
- **Balanced Controls & Interactions**:
  - Previous / Play-Pause / Next
  - Thin seekable progress bar with live elapsed & total timestamps
  - Click album cover to bring the media player window to front
  - Middle-click in panel to Play/Pause
  - Mouse wheel to adjust player volume or skip tracks
- **Smart Multi-Player Support**: Automatically follows the active player, shows a minimal player switcher when 2+ players are running, and supports a comma-separated ignored players list (e.g. `firefox, chromium`).
- **Auto-Hide When Idle**: Automatically hides in the panel when no media is playing (configurable), while showing a quiet idle state on the desktop.
- **Bilingual UI**: Built-in **English** and **Turkish (Türkçe)** interface with automatic system locale detection and manual language selection in settings.

## Requirements

- KDE Plasma 6 (`kpackagetool6`, Qt 6, `org.kde.plasma.private.mpris`)
- Any MPRIS2-compatible media player (Spotify, Elisa, Rhythmbox, VLC, Firefox, Chromium, etc. — for `mpv`, install `mpv-mpris`)

## Installation

```bash
git clone https://github.com/<your-username>/musicplayer-widget-kde.git
cd musicplayer-widget-kde
chmod +x install.sh
./install.sh
```

To upgrade after pulling updates, run `./install.sh` again (or `./install.sh --restart` to reload `plasmashell`).

### Uninstall

```bash
./install.sh --uninstall
```

### Usage

1. Right-click your **Panel** or **Desktop** → **Add or Manage Widgets…**
2. Search for **Minimal Music Player** (or **Minimal Müzik Çalar**) and drag it to your panel or desktop.
3. Right-click the widget → **Configure Minimal Music Player…** to customize every detail.

---

## Minimal Müzik Çalar (Türkçe)

**KDE Plasma 6** için geliştirilmiş, sadeliği ön planda tutan bir MPRIS2 medya oynatıcı widget'ı. Hem **panelde** kompakt bir şerit hem de **masaüstünde** sade bir kart olarak çalışır.

### Özellikler

- **Panel ve Masaüstü Desteği**: Panelde kompakt şerit (tıklayınca detay kartı açılır), masaüstünde doğrudan minimal kart.
- **Özelleştirilebilir Panel Görünümü**: Albüm kapağı göster/gizle, metin biçimi (*Şarkı ve Sanatçı*, *Sadece şarkı adı*, *Gizli*), kontrol butonları (*Hepsi*, *Sadece Oynat/Duraklat*, *Fareyle üzerine gelince*, *Gizli*), maksimum genişlik ve uzun metin kaydırma ayarı.
- **Sistem Teması, Saydamlık ve Bulanık Kapak**: Varsayılan olarak KDE Plasma temasına uyum sağlar; masaüstünde saydam arkaplan ve opaklık (`%0–%100`) ayarı ile opsiyonel bulanık albüm kapağı arkaplanı destekler.
- **Dengeli Medya Kontrolleri**: Önceki / Oynat-Duraklat / Sonraki, sarılabilir ince ilerleme çubuğu, albüm kapağına tıklayınca oynatıcıyı öne getirme, panelde orta tıkla oynat/duraklat ve fare tekerleğiyle ses/parça kontrolü.
- **Çoklu Oynatıcı ve Filtreleme**: Aktif oynatıcıyı otomatik takip eder, birden fazla oynatıcı açıksa kartta sade bir değiştirici gösterir ve ayarlardan istenmeyen oynatıcıları (örn. `firefox, chromium`) yoksayabilir.
- **Boş Durumda Otomatik Gizleme**: Medya çalmıyorken panelde yer kaplamaz (ayarlardan değiştirilebilir).
- **Türkçe ve İngilizce Arayüz**: Sistem dilini otomatik algılar veya ayarlardan manuel değiştirilebilir.

### Kurulum

```bash
chmod +x install.sh
./install.sh
```

Kaldırmak için:

```bash
./install.sh --uninstall
```

## License

[MIT](LICENSE)
