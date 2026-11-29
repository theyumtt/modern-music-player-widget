# Minimal Music Player — Releases

KDE Plasma 6 için sade MPRIS2 medya oynatıcı widget'ı.
A minimal MPRIS2 media player widget for KDE Plasma 6.

## v1.0.0

- `minimal-music-player-v1.0.0.zip`

### Kurulum / Installation

Zip dosyası doğrudan `kpackagetool6` ile kurulabilir:

```bash
kpackagetool6 -t Plasma/Applet --install minimal-music-player-v1.0.0.zip
```

Güncellemek için / To upgrade:

```bash
kpackagetool6 -t Plasma/Applet --upgrade minimal-music-player-v1.0.0.zip
```

Kaldırmak için / To uninstall:

```bash
kpackagetool6 -t Plasma/Applet --remove io.github.minimalmusicplayer
```

### Notlar / Notes

- KDE Plasma 6 gerektirir.
- `mpv` kullanıyorsanız MPRIS2 desteği için `mpv-mpris` paketinin kurulu olması gerekir.
- Kurulumdan sonra panel veya masaüstüne sağ tıklayıp **Widget Ekle** menüsünden **Minimal Müzik Çalar** (veya **Minimal Music Player**) olarak ekleyebilirsiniz.
