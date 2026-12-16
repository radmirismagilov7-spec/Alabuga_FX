pkgname=caelestia-alabuga-fx-git
pkgver=r1.14c4c00
pkgrel=1
pkgdesc="Кастомный визуализатор ОЭЗ Алабуга и выдвижная панель FX для Caelestia Shell"
arch=("any")
url="https://github.com/radmirismagilov7-spec/Alabuga_FX"
license=("MIT")
depends=("bash" "python" "cava" "quickshell" "linux-wallpaperengine")
optdepends=(
    "quickshell: оболочка Caelestia Shell"
    "linux-wallpaperengine: фоновые живые обои на слое background"
)
makedepends=("git")
source=("caelestia-alabuga-fx::git+${url}.git")
sha256sums=("SKIP")

pkgver() {
    cd "$srcdir/caelestia-alabuga-fx"
    printf "r%s.%s" "$(git rev-list --count HEAD)" "$(git rev-parse --short HEAD)"
}

package() {
    cd "$srcdir/caelestia-alabuga-fx"
    install -Dm755 bin/alabuga-fx "$pkgdir/usr/bin/alabuga-fx"
    install -d "$pkgdir/usr/share/caelestia-alabuga-fx/assets"
    install -Dm644 share/Visualiser.qml "$pkgdir/usr/share/caelestia-alabuga-fx/Visualiser.qml"
    install -Dm644 share/AlabugaFx.qml "$pkgdir/usr/share/caelestia-alabuga-fx/AlabugaFx.qml"
    install -Dm644 share/AlabugaFxPanel.qml "$pkgdir/usr/share/caelestia-alabuga-fx/AlabugaFxPanel.qml"
    [ -f share/alabuga_fx.json ] && install -Dm644 share/alabuga_fx.json "$pkgdir/usr/share/caelestia-alabuga-fx/alabuga_fx.json"
    cp -r share/assets/* "$pkgdir/usr/share/caelestia-alabuga-fx/assets/" 2>/dev/null || true
    if [ -d share/wallpaper/3385306077 ]; then
        install -d "$pkgdir/usr/share/caelestia-alabuga-fx/wallpaper/3385306077"
        cp -r share/wallpaper/3385306077/* "$pkgdir/usr/share/caelestia-alabuga-fx/wallpaper/3385306077/"
    fi
}
