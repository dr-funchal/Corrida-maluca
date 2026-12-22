#!/bin/bash
# Uso: ./instalar.sh 192.168.0.50     (IP do Fire TV Stick)
# Instala (ou atualiza) o jogo no Fire TV Stick por Wi-Fi e abre o jogo.
set -e
cd "$(dirname "$0")"
IP="${1:?Informe o IP do Fire TV. Ex: ./instalar.sh 192.168.0.50}"
ADB="$HOME/Library/Android/sdk/platform-tools/adb"
[ -x "$ADB" ] || ADB=adb
APK="build/corrida-maluca.apk"
[ -f "$APK" ] || { echo "APK nao encontrado. Rode ./build.sh primeiro."; exit 1; }
echo ">> Conectando em $IP:5555 (aceite o pedido de depuracao na TV, se aparecer)"
"$ADB" connect "$IP:5555"
echo ">> Instalando..."
"$ADB" -s "$IP:5555" install -r "$APK"
echo ">> Abrindo o jogo..."
"$ADB" -s "$IP:5555" shell monkey -p br.corridamaluca.jogo -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1 || true
echo "Pronto! Procure 'Corrida Maluca' em Seus apps e canais."
