"""Membuat semua ukuran ikon aplikasi Android dari assets/icon/app_icon.png.

Cara pakai (dari folder utama proyek):

    python3 tools/generate_app_icons.py

Butuh Python 3 dan pustaka Pillow (`pip3 install pillow`). Ini alat bantu
sekali jalan di luar aplikasi Flutter, bukan bagian dari paket aplikasi.

Yang dibuat:
- Ikon biasa untuk Android lama:   mipmap-*/ic_launcher.png
- Lapisan depan ikon adaptif:      mipmap-*/ic_launcher_foreground.png
- Warna latar ikon adaptif:        values/ic_launcher_background.xml
- Pengaturan ikon adaptif:         mipmap-anydpi-v26/ic_launcher.xml

Ikon adaptif (Android 8 ke atas) dipotong oleh ponsel menjadi lingkaran atau
bentuk lain. Hanya lingkaran di tengah berdiameter 66 dari 108 satuan yang
dijamin terlihat. Karena itu logo diperkecil sampai muat di area itu supaya
tulisan di pinggir logo tidak terpotong.
"""

from pathlib import Path

from PIL import Image, ImageDraw

SOURCE = Path("assets/icon/app_icon.png")
RES = Path("android/app/src/main/res")

# Warna latar logo (diambil dari sudut gambar), dipakai sebagai latar ikon adaptif.
BACKGROUND_COLOR = "#241A18"

# Ukuran ikon biasa (px) dan lapisan ikon adaptif (px) per kepadatan layar.
LEGACY_SIZES = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
ADAPTIVE_SIZES = {"mdpi": 108, "hdpi": 162, "xhdpi": 216, "xxhdpi": 324, "xxxhdpi": 432}

# Bagian logo yang terlihat di semua bentuk potongan: 66 dari 108 satuan.
ADAPTIVE_SAFE_RATIO = 66 / 108

SUPERSAMPLE = 4  # supaya tepi lingkaran halus


def circular_logo(size: int) -> Image.Image:
    """Logo dipotong lingkaran penuh, sisi luarnya transparan."""
    logo = Image.open(SOURCE).convert("RGBA")
    logo = logo.resize((size, size), Image.LANCZOS)

    big = size * SUPERSAMPLE
    mask = Image.new("L", (big, big), 0)
    ImageDraw.Draw(mask).ellipse((0, 0, big - 1, big - 1), fill=255)
    mask = mask.resize((size, size), Image.LANCZOS)

    logo.putalpha(mask)
    return logo


def save_legacy_icons() -> None:
    for density, size in LEGACY_SIZES.items():
        folder = RES / f"mipmap-{density}"
        folder.mkdir(parents=True, exist_ok=True)
        circular_logo(size).save(folder / "ic_launcher.png")


def save_adaptive_foregrounds() -> None:
    for density, canvas_size in ADAPTIVE_SIZES.items():
        logo_size = round(canvas_size * ADAPTIVE_SAFE_RATIO)
        canvas = Image.new("RGBA", (canvas_size, canvas_size), (0, 0, 0, 0))
        offset = (canvas_size - logo_size) // 2
        canvas.alpha_composite(circular_logo(logo_size), (offset, offset))

        folder = RES / f"mipmap-{density}"
        folder.mkdir(parents=True, exist_ok=True)
        canvas.save(folder / "ic_launcher_foreground.png")


def save_adaptive_xml() -> None:
    values = RES / "values"
    values.mkdir(parents=True, exist_ok=True)
    (values / "ic_launcher_background.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        "<resources>\n"
        f'    <color name="ic_launcher_background">{BACKGROUND_COLOR}</color>\n'
        "</resources>\n"
    )

    anydpi = RES / "mipmap-anydpi-v26"
    anydpi.mkdir(parents=True, exist_ok=True)
    (anydpi / "ic_launcher.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@color/ic_launcher_background" />\n'
        '    <foreground android:drawable="@mipmap/ic_launcher_foreground" />\n'
        "</adaptive-icon>\n"
    )


def main() -> None:
    if not SOURCE.exists():
        raise SystemExit(f"File logo tidak ditemukan: {SOURCE}")
    save_legacy_icons()
    save_adaptive_foregrounds()
    save_adaptive_xml()
    print("Ikon aplikasi berhasil dibuat.")


if __name__ == "__main__":
    main()
