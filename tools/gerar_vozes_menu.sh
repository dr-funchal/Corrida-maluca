#!/bin/bash
# Falas dos menus (para quem ainda nao le), com a voz "Luciana" do macOS: offline e gratuita.
# Grava so as falas que faltam; para refazer uma, apague o arquivo dela.
# Uso: tools/gerar_vozes_menu.sh   (depois rode o Godot com --import)
# As falas com nomes (voz/nome_*) saem de data/players.gd e nao vao para o repositorio.
set -e
cd "$(dirname "$0")/.."
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
fala() {
  [ -f "voz/$1.wav" ] && return 0
  say -v Luciana -r 185 -o "$TMP/$1.aiff" "$2"
  afconvert -f WAVE -d LEI16@22050 -c 1 "$TMP/$1.aiff" "voz/$1.wav"
}
while IFS='|' read -r arq txt; do
  [ -n "$arq" ] && fala "$arq" "$txt"
done <<'FALAS'
op_treino|Treino! Aqui bater não machuca!
op_revezar|Todos juntos! Cada um corre uma vez!
op_infinita|Corrida sem fim!
op_trancada|Está trancada! Vença os quatro chefões para abrir!
op_demo|Assistir! O jogo joga sozinho!
op_roupa|Roupas! Troque suas maçãs por fantasias!
op_album|Figurinhas!
op_placar|Placar! Quem está na frente?
op_som0|Som! Música e voz!
op_som2|Som! Só voz!
op_sair|Sair!
op_quer_sair|Quer mesmo sair?
op_ficar|Continuar!
op_comecar|Começar!
op_dois|Escolha pelo menos dois jogadores!
op_desafio_0|Desafio do dia! Pegue trinta maçãs!
op_desafio_1|Desafio do dia! Chegue à fase três!
op_desafio_2|Desafio do dia! Pegue duas estrelas!
op_desafio_3|Desafio do dia! Pegue muitas maçãs seguidas, até o combo três!
op_desafio_4|Desafio do dia! Quebre quatro obstáculos com o superpoder!
op_desafio_5|Desafio do dia! Pule quarenta vezes!
op_desafio_6|Desafio do dia! Chegue à fase dois sem bater!
op_desafio_7|Desafio do dia! Pegue três corações ou escudos!
op_desafio_8|Desafio do dia! Derrote um chefão!
loja_party|Chapéu de festa!
loja_crown|Coroa!
loja_wizard|Chapéu de mago!
loja_glasses|Óculos escuros!
loja_cape|Capa de super-herói!
loja_toto|Totó, o cachorrinho!
loja_orion|Órion, o leopardo!
loja_cap|Boné!
loja_bow|Laço!
loja_chef|Chapéu de cozinheiro!
loja_catears|Orelhas de gato!
loja_cowboy|Chapéu de vaqueiro!
loja_pirate|Chapéu de pirata!
loja_unicorn|Chifre de unicórnio!
loja_viking|Capacete viking!
loja_clownnose|Nariz de palhaço!
loja_mustache|Bigode!
loja_heartglasses|Óculos de coração!
loja_starglasses|Óculos de estrela!
loja_backpack|Mochila sapinho!
loja_shell|Casco de tartaruga!
loja_butterfly|Asas de borboleta!
loja_angel|Asas de anjo!
loja_jetpack|Mochila foguete!
loja_kitten|Gatinho!
loja_bunny|Coelhinho!
loja_dino|Dinossauro!
loja_comprou|Oba! Agora é seu!
loja_faltam|Ainda faltam maçãs! Corra para juntar mais!
fig_first_star|Pegue uma estrela!
fig_apples_50|Junte cinquenta maçãs!
fig_apples_500|Junte quinhentas maçãs!
fig_phase_2|Chegue ao deserto!
fig_phase_3|Chegue à neve!
fig_phase_4|Chegue aos doces!
fig_phase_5|Chegue ao espaço!
fig_cycle_2|Complete as cinco primeiras fases!
fig_combo_4|Pegue muitas maçãs seguidas, até o combo quatro!
fig_shield_save|Seja salvo pelo escudo!
fig_smash_5|Quebre cinco obstáculos com o superpoder!
fig_runs_10|Corra dez vezes!
fig_boss_1|Derrote um chefão!
fig_boss_5|Derrote cinco chefões!
fig_daily_1|Complete o desafio do dia!
fig_mount_1|Corra montado no Órion!
fig_record_1|Bata o seu recorde!
fig_shop_1|Compre uma fantasia!
fig_world_1|Termine um mundo da aventura!
fig_stars_20|Junte vinte estrelas das missões!
fig_champion|Vença os quatro chefões e termine o jogo!
hist_foguete|Olha um foguete! Vamos voar!
hist_pouso|Chegamos! Vamos correr de novo!
hist_chegou|Chegamos lá embaixo! Bora correr!
hist_acordou|Ih! Acordou! Corre, corre!
hist_escapou|O portão fechou! Ufa, escapamos!
hist_desce_deserto|Um carrinho! Vamos descer as dunas!
hist_desce_neve|Um trenó! Vamos descer a montanha!
hist_desce_rio|Uma boia! Vamos descer o rio!
hist_desce_china|O barco do dragão! Vamos navegar!
hist_desce_ceu|Uma nuvem! Vamos escorregar no arco-íris!
hist_desce_restaurante|Uma bandeja! Vamos descer na calda!
hist_desce_espaco|Um disco voador! Vamos voar para baixo!
hist_dorme_robo|Psiu! O robô gigante está dormindo...
hist_dorme_dragao|Psiu! O dragão está dormindo...
hist_dorme_golem|Psiu! O gigante de pedra está dormindo...
hist_dorme_fera|Psiu! A fera está dormindo...
hist_dorme_bola|Olha! Uma bola de neve gigante...
hist_dorme_mansao|Psiu! O monstro da mansão está dormindo...
hist_dorme_tv|Psiu! O rei da televisão está dormindo...
hist_ladrao_papagaio|Ei! O papagaio pegou as maçãs!
hist_ladrao_peixe|Ei! O peixe pegou as maçãs!
hist_ladrao_filhote|Ei! O dinossaurinho pegou as maçãs!
hist_ladrao_macaco|Ei! O macaco pegou as maçãs!
hist_ladrao_raposa|Ei! A raposa pegou as maçãs!
hist_ladrao_pinguim|Ei! O pinguim pegou as maçãs!
hist_ladrao_pandav|Ei! O panda pegou as maçãs!
hist_canhao_bolas|Um canhão de bolinhas! Acerte os alvos!
hist_canhao_agua|Um canhão de água! Apague as tochas!
hist_desce_pirata|Um barco! Vamos descer a cachoeira!
hist_desce_mar|Uma tartaruga! Vamos nadar com ela!
hist_desce_mina|Um carrinho! Vamos entrar na caverna!
hist_dorme_rex|Psiu! O tiranossauro está dormindo...
hist_pegou|Pegamos o ladrão! As maçãs voltaram!
hist_fugiu|Ah! Ele escapou!
hist_acertou|Muito bem! Que pontaria!
hist_cartoes|O guaxinim levou os cartões-postais! Vamos buscar!
hist_postal|Recuperamos um cartão-postal!
hist_galinha|Olha a galinha maluca!
hist_ovo|Pegue o ovo dourado!
hist_vacas|Surpresa maluca! Chuva de vacas!
hist_cactos|Surpresa maluca! Cactos roqueiros!
hist_bola|Surpresa maluca! Bola de neve gigante!
hist_balao|Surpresa maluca! Você virou um balão!
hist_porcos|Surpresa maluca! O disco dos porquinhos!
hist_sinal|Pare! Segure para baixo!
hist_sinal_verde|Sinal verde! Corre!
hist_desce_metro|O metrô! Vamos entrar na estação!
hist_desce_patinete|Um patinete! Vamos descer a avenida!
hist_desce_rolima|Um carrinho de rolimã! Vamos descer a ladeira!
hist_desce_sena|Um barquinho! Vamos passear no rio Sena!
hist_desce_lambreta|Uma lambreta! Vamos passear por Roma!
hist_ladrao_guaxinim|O guaxinim! Ele está com o cartão-postal!
hist_dorme_transito|Psiu! O robô do trânsito está dormindo...
hist_dorme_gladiador|Psiu! O gladiador de pedra está dormindo...
op_nivel_0|Nível fácil!
op_nivel_1|Nível normal!
op_nivel_2|Nível difícil!
hist_aula_duplo|Aperte o botão de novo, lá no ar, para pular duas vezes!
hist_aula_planar|Segure o botão para abrir o paraquedas!
hist_aula_pisao|Lá no ar, aperte para baixo para dar um pisão!
hist_aula_arranca|Aperte para o lado para disparar e quebrar a parede!
FALAS
sed -n 's/.*"name": "\([^"]*\)", "prefix": "\([^"]*\)".*/\2|\1/p' data/players.gd | while IFS='|' read -r p n; do fala "nome_$p" "$n!"; done
