# caelestia-alabuga-fx

Утилита и набор QML-модулей для Caelestia Shell: 10-канальная плата питания, детектор дропа с форсажем, случайные молнии при перегрузке логотипа и выдвижная панель настроек `alabuga_fx.json`.

## Установка из Git (локально или с GitHub)
```bash
./bin/alabuga-fx install
```

## Установка пакетом Arch Linux (`makepkg` / `yay`)
1. Замени `YOUR_USERNAME` в `PKGBUILD` на свой ник GitHub и запушь репозиторий.
2. Сгенерируй `.SRCINFO`: `makepkg --printsrcinfo > .SRCINFO`.
3. Собери и поставь пакет: `makepkg -si && alabuga-fx install` (после публикации в AUR — `yay -S caelestia-alabuga-fx-git && alabuga-fx install`).

## Команды `alabuga-fx`
- `alabuga-fx install` — сохранить бэкап и поставить модули в `~/.config/quickshell/caelestia`
- `alabuga-fx toggle` — открыть или закрыть выдвижную панель (`SUPER + ALT + A`)
- `alabuga-fx wallpaper [SCENE_ID] [MONITOR]` — запустить `linux-wallpaperengine` на `--layer background`
- `alabuga-fx status` — проверить наличие файлов и состояние панели
- `alabuga-fx logs` — показать последние строки `log.qslog`
- `alabuga-fx uninstall` — вернуть исходные `Visualiser.qml` и `shell.qml`

## Зависимости и фоновая сцена
- Обязательные: `bash`, `python`, `cava`, установленная оболочка Caelestia Shell (`quickshell`).
- Для живых обоев: `linux-wallpaperengine` и установленный Wallpaper Engine в Steam (нужна папка `steamapps/common/wallpaper_engine/assets`).
- Используемая сцена Steam Workshop: ID `3385306077` (файлы сцены в репозиторий не включены — подпишитесь в Steam, затем выполните `alabuga-fx wallpaper 3385306077`).
