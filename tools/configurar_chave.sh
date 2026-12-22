#!/bin/zsh
# Guarda a chave do OpenRouter num arquivo so seu (fora do projeto), sem mostrar na tela.
mkdir -p ~/.config/corrida-maluca
read -s "k?Cole a chave do OpenRouter e aperte Enter (nada aparece na tela): "
echo
[ -z "$k" ] && { echo "Nada digitado. Nada foi salvo."; exit 1; }
umask 077
printf 'OPENROUTER_API_KEY=%s\n' "$k" > ~/.config/corrida-maluca/openrouter.env
chmod 600 ~/.config/corrida-maluca/openrouter.env
unset k
echo "Chave guardada em ~/.config/corrida-maluca/openrouter.env (so voce le)."
