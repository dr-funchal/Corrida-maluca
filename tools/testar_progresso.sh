#!/bin/bash
# Roda tools/test_progress.gd protegendo o save do usuario (faz copia e restaura).
cd "$(dirname "$0")/.."
SAVE="$HOME/Library/Application Support/Godot/app_userdata/Corrida Maluca/save.json"
[ -f "$SAVE" ] && cp "$SAVE" /tmp/save_backup_cm.json
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script tools/test_progress.gd 2>&1 | grep -v "^$" | grep -E "desafio|run:|macas|figurinhas|migracao|loja|SCRIPT|ERROR:"
if [ -f /tmp/save_backup_cm.json ]; then cp /tmp/save_backup_cm.json "$SAVE"; else rm -f "$SAVE"; fi
echo "(save restaurado)"
