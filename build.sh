#!/bin/bash
# Gera o APK do jogo em build/corrida-maluca.apk
set -e
cd "$(dirname "$0")"
export JAVA_HOME=/usr/local/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home
export ANDROID_HOME="$HOME/Library/Android/sdk"
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="$HOME/.android/corrida-maluca-release.keystore"
export GODOT_ANDROID_KEYSTORE_RELEASE_USER="corridamaluca"
export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD="$(cat "$HOME/.android/corrida-maluca.pass")"
mkdir -p build
# vibracao do controle: a pasta android/ e gerada pelo Godot, entao o codigo entra a cada pacote
J=android/build/src/main/java/br/corridamaluca
mkdir -p "$J" && cp nativo/Vibra.java "$J/"
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --export-release "Fire TV" build/corrida-maluca.apk
ls -lh build/corrida-maluca.apk
