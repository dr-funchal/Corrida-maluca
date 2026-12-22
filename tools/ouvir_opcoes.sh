#!/bin/bash
# Toca as amostras de voz anunciando o numero de cada opcao.
cd "$(dirname "$0")/.."
n=0
for v in desenho_puck desenho_fenrir desenho_eleven; do
  n=$((n+1))
  say -v Luciana "Opção $n"
  sleep 0.5
  afplay voz-amostras/${v}_1.wav
  afplay voz-amostras/${v}_2.wav
  sleep 1.5
done
say -v Luciana "Fim. Escolha o número da opção."
