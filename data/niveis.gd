extends RefCounted
## Os tres niveis, iguais para todas as fases. Cada pessoa escolhe o seu no menu (Mais opcoes > Nivel).

const NAMES := ["Fácil", "Normal", "Difícil"]
const COLORS := [Color(0.24, 0.66, 0.42), Color(0.30, 0.50, 0.90), Color(0.80, 0.28, 0.34)]
const SPEED := [0.80, 0.90, 1.0]
const LIVES := [5, 4, 3]
const EASE := [0.55, 0.85, 1.0]      # ritmo dos desafios; menor que 0.8 liga as ajudas dos pequenos
const CHALLENGE := [1.0, 1.0, 1.15]
const HIT := [0.75, 0.90, 1.0]       # tamanho da colisao do heroi
const INVUL := [2.6, 2.1, 1.7]       # protecao depois de bater (s)
const APPLES := [0.6, 0.8, 1.0]      # parte das macas que vale a estrela
