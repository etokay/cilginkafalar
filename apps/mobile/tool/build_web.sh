#!/usr/bin/env bash
# Web derlemesi + önbellek kırma + staging/production paketi.
# Kullanım:
#   ./tool/build_web.sh staging      # staging.cilginkafalar.io için
#   ./tool/build_web.sh production   # cilginkafalar.io (canlı) için
#
# Çıktı:
#   dist/web-<ortam>/                 # Hostinger'a yüklenecek klasör
#   dist/cilginkafalar-<ortam>-*.zip  # aynı içeriğin zip'i
set -euo pipefail
cd "$(dirname "$0")/.."

ORTAM="${1:-}"
if [[ "$ORTAM" != "staging" && "$ORTAM" != "production" ]]; then
  echo "Kullanım: $0 staging|production" >&2
  echo "  staging     → staging.cilginkafalar.io (canlıyı bozmaz)" >&2
  echo "  production  → cilginkafalar.io (canlı site)" >&2
  exit 1
fi

SURUM=$(git rev-parse --short HEAD 2>/dev/null || echo yerel)
echo "Derleniyor: ortam=$ORTAM sürüm=$SURUM"

flutter build web --release \
  --no-web-resources-cdn \
  --pwa-strategy=none \
  --no-wasm-dry-run \
  --dart-define=SURUM="$SURUM" \
  --dart-define=ORTAM="$ORTAM"

cd build/web
HASH=$(sha256sum main.dart.js | cut -c1-10)
NEW="main.dart.$HASH.js"
mv main.dart.js "$NEW"
[ -f main.dart.js.map ] && mv main.dart.js.map "$NEW.map"
sed -i "s/\"mainJsPath\":\"main.dart.js\"/\"mainJsPath\":\"$NEW\"/" flutter_bootstrap.js
grep -q "$NEW" flutter_bootstrap.js || { echo "flutter_bootstrap.js güncellenemedi" >&2; exit 1; }
sed -i "s/flutter_bootstrap.js\" async/flutter_bootstrap.js?v=$HASH\" async/" index.html

# Ortama göre meta / robots
if [[ "$ORTAM" == "staging" ]]; then
  # Staging arama motoruna düşmesin; sekme başlığında da belli olsun
  sed -i 's/<title>ÇILGIN KAFALAR!<\/title>/<title>STAGING · ÇILGIN KAFALAR!<\/title>/' index.html
  sed -i 's/content="ÇILGIN KAFALAR! Aile ve arkadaşlarla oynanan mobil parti oyunu. Prototip sürümü."/content="STAGING — ÇILGIN KAFALAR! test ortamı. Canlı site değildir."/' index.html
  printf '%s\n' 'User-agent: *' 'Disallow: /' > robots.txt
else
  # Soft launch: canlı da şimdilik indekslenmesin; açılınca bu satırı kaldırın
  if ! grep -q 'name="robots"' index.html; then
    sed -i 's/<meta name="theme-color"/<meta name="robots" content="noindex">\n  <meta name="theme-color"/' index.html
  fi
  printf '%s\n' 'User-agent: *' 'Disallow: /' > robots.txt
fi

# Paket klasörü + zip (repo kökü: apps/mobile/../..)
cd ../..
APP_ROOT="$PWD"
ROOT="$(cd ../.. && pwd)"
OUT_DIR="$ROOT/dist/web-$ORTAM"
ZIP_NAME="cilginkafalar-$ORTAM-$SURUM-$HASH.zip"
ZIP_PATH="$ROOT/dist/$ZIP_NAME"
rm -rf "$OUT_DIR"
mkdir -p "$ROOT/dist"
cp -a "$APP_ROOT/build/web" "$OUT_DIR"
rm -f "$ZIP_PATH"
( cd "$OUT_DIR" && zip -qr "$ZIP_PATH" . )

echo
echo "Hazır ($ORTAM):"
echo "  klasör: $OUT_DIR"
echo "  zip:    $ZIP_PATH"
echo "  js:     $NEW"
if [[ "$ORTAM" == "staging" ]]; then
  echo "  yükle → Hostinger: staging.cilginkafalar.io public_html"
else
  echo "  yükle → Hostinger: cilginkafalar.io public_html  (CANLI)"
fi
echo "  adımlar: docs/deploy-web.md"
