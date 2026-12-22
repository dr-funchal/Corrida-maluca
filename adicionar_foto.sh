#!/bin/bash
# Uso: ./adicionar_foto.sh 1 /caminho/da/foto.jpg   (1 = primeira crianca, 2 = segunda)
# Recorta a foto em quadrado, reduz para 512x512 e salva em fotos/N.png
set -e
cd "$(dirname "$0")"
N="${1:?Informe 1 ou 2}"; SRC="${2:?Informe o caminho da foto}"
[ "$N" = "1" ] || [ "$N" = "2" ] || { echo "O primeiro argumento deve ser 1 ou 2"; exit 1; }
mkdir -p fotos
TMP="$(mktemp -d)/foto.png"
sips -s format png "$SRC" --out "$TMP" >/dev/null
W=$(sips -g pixelWidth "$TMP" | awk '/pixelWidth/{print $2}')
H=$(sips -g pixelHeight "$TMP" | awk '/pixelHeight/{print $2}')
S=$(( W < H ? W : H ))
sips -c "$S" "$S" "$TMP" >/dev/null
sips -Z 512 "$TMP" --out "fotos/$N.png" >/dev/null
echo "Foto $N salva em fotos/$N.png (recorte central quadrado)."
