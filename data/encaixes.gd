extends RefCounted
## Onde os acessorios encostam em cada pose, medido a mao nas imagens (px). Chave: prefixo do jogador e pose.
## [vista, topo da cabeca, meio dos olhos, atras do ombro (de frente: pescoco), largura da cabeca, giro da cabeca, giro do tronco]
## vista: 0 de frente, 1 meio virado, 2 de lado. Os quadros montados (m0..m7) usam MOUNT, medido a partir do topo do cabelo.
## Jogador sem medidas aqui usa uma estimativa pelo topo do cabelo (ver Avatars.rig).

const BODY := 62.0         # largura de referencia do tronco a pe
const BODY_MOUNT := 48.0   # montado, o cavaleiro e menor na imagem

const FIT := {
	"g": {
		"stand": [0, Vector2(57, 5), Vector2(57, 50), Vector2(57, 82), 57.0, 0.0, 0.0],
		"run0": [2, Vector2(142, 18), Vector2(166, 59), Vector2(115, 95), 62.0, 0.0, 0.12],
		"run1": [2, Vector2(142, 24), Vector2(166, 64), Vector2(115, 98), 62.0, 0.0, 0.12],
		"run2": [2, Vector2(142, 19), Vector2(167, 59), Vector2(117, 95), 62.0, 0.0, 0.12],
		"run3": [2, Vector2(142, 11), Vector2(166, 50), Vector2(117, 86), 62.0, 0.0, 0.12],
		"jump": [1, Vector2(47, 5), Vector2(62, 42), Vector2(42, 82), 62.0, -0.30, 0.0],
		"cima": [2, Vector2(73, 6), Vector2(99, 46), Vector2(46, 91), 66.0, 0.0, 0.05],
		"duck": [2, Vector2(121, 5), Vector2(145, 56), Vector2(75, 68), 71.0, 0.05, 0.65],
		"slide": [1, Vector2(84, 5), Vector2(91, 54), Vector2(62, 82), 63.0, -0.06, -0.10],
		"baixo": [1, Vector2(73, 6), Vector2(94, 57), Vector2(50, 79), 70.0, 0.0, -0.05],
		"poder": [2, Vector2(96, 6), Vector2(116, 47), Vector2(62, 68), 67.0, 0.0, 0.25],
		"mduck": [2, Vector2(352, 3), Vector2(382, 54), Vector2(300, 58), 73.0, 0.05, 0.95],
		"foguete": [2, Vector2(32, 2), Vector2(56, 33), Vector2(14, 74), 57.0, 0.0, 0.05],
	},
	"a": {
		"stand": [0, Vector2(69, 5), Vector2(68, 44), Vector2(68, 76), 54.0, 0.0, 0.0],
		"run0": [2, Vector2(155, 31), Vector2(175, 67), Vector2(128, 97), 58.0, 0.05, 0.12],
		"run1": [2, Vector2(155, 36), Vector2(176, 72), Vector2(130, 100), 58.0, 0.05, 0.12],
		"run2": [2, Vector2(156, 31), Vector2(177, 67), Vector2(131, 97), 58.0, 0.05, 0.12],
		"run3": [2, Vector2(156, 23), Vector2(177, 60), Vector2(128, 87), 58.0, 0.05, 0.12],
		"jump": [1, Vector2(92, 14), Vector2(103, 48), Vector2(83, 92), 56.0, -0.18, 0.0],
		"cima": [2, Vector2(95, 6), Vector2(118, 45), Vector2(70, 84), 60.0, 0.0, 0.05],
		"duck": [2, Vector2(140, 5), Vector2(156, 56), Vector2(92, 76), 64.0, 0.08, 0.65],
		"slide": [1, Vector2(84, 5), Vector2(92, 50), Vector2(68, 74), 59.0, -0.06, -0.10],
		"baixo": [1, Vector2(93, 5), Vector2(104, 51), Vector2(74, 74), 60.0, -0.05, -0.05],
		"poder": [2, Vector2(123, 5), Vector2(142, 49), Vector2(81, 64), 60.0, 0.05, 0.25],
		"mduck": [2, Vector2(394, 4), Vector2(416, 59), Vector2(338, 62), 66.0, 0.10, 0.95],
		"foguete": [1, Vector2(82, 2), Vector2(94, 36), Vector2(62, 78), 46.0, 0.0, 0.05],
	},
	"t": {
		"frente": [0, Vector2(68, 8), Vector2(73, 33), Vector2(72, 76), 46.0, 0.0, 0.0],
		"frente_pulo": [0, Vector2(65, 8), Vector2(69, 29), Vector2(50, 62), 45.0, -0.10, 0.0],
		"stand": [2, Vector2(86, 5), Vector2(98, 29), Vector2(62, 62), 46.0, 0.0, 0.05],
		"run0": [2, Vector2(140, 12), Vector2(155, 36), Vector2(119, 67), 46.0, 0.0, 0.08],
		"run1": [2, Vector2(142, 14), Vector2(157, 38), Vector2(119, 70), 46.0, 0.0, 0.08],
		"run2": [2, Vector2(141, 12), Vector2(156, 36), Vector2(118, 67), 46.0, 0.0, 0.08],
		"run3": [2, Vector2(142, 11), Vector2(157, 34), Vector2(119, 64), 46.0, 0.0, 0.10],
		"jump": [2, Vector2(84, 5), Vector2(97, 24), Vector2(66, 59), 45.0, -0.10, 0.0],
		"cima": [2, Vector2(88, 6), Vector2(105, 30), Vector2(65, 64), 46.0, -0.05, 0.05],
		"duck": [2, Vector2(100, 5), Vector2(114, 29), Vector2(68, 62), 47.0, 0.0, 0.50],
		"slide": [2, Vector2(120, 5), Vector2(134, 28), Vector2(91, 61), 47.0, 0.0, 0.20],
		"baixo": [2, Vector2(94, 6), Vector2(109, 30), Vector2(66, 60), 47.0, 0.0, -0.05],
		"poder": [2, Vector2(119, 6), Vector2(132, 32), Vector2(91, 60), 47.0, 0.0, 0.10],
		"mduck": [1, Vector2(387, 3), Vector2(402, 43), Vector2(332, 50), 56.0, 0.05, 0.95],
		"foguete": [1, Vector2(92, 2), Vector2(101, 40), Vector2(60, 90), 48.0, 0.0, 0.05],
	},
	"b": {
		"frente": [0, Vector2(68, 6), Vector2(70, 30), Vector2(66, 72), 52.0, 0.0, 0.0],
		"frente_pulo": [0, Vector2(61, 5), Vector2(63, 23), Vector2(42, 56), 46.0, -0.08, 0.0],
		"stand": [2, Vector2(84, 5), Vector2(101, 28), Vector2(65, 56), 46.0, 0.0, 0.05],
		"run0": [2, Vector2(143, 11), Vector2(159, 34), Vector2(120, 60), 47.0, 0.0, 0.08],
		"run1": [2, Vector2(143, 13), Vector2(160, 37), Vector2(120, 63), 47.0, 0.0, 0.08],
		"run2": [2, Vector2(143, 12), Vector2(159, 35), Vector2(118, 60), 47.0, 0.0, 0.08],
		"run3": [2, Vector2(144, 11), Vector2(160, 34), Vector2(120, 61), 47.0, 0.0, 0.10],
		"jump": [2, Vector2(48, 5), Vector2(65, 25), Vector2(28, 56), 46.0, -0.08, 0.0],
		"cima": [2, Vector2(84, 6), Vector2(101, 29), Vector2(55, 61), 47.0, 0.0, 0.05],
		"duck": [2, Vector2(94, 5), Vector2(112, 30), Vector2(67, 50), 47.0, 0.0, 0.55],
		"slide": [2, Vector2(116, 5), Vector2(133, 28), Vector2(87, 53), 47.0, 0.0, 0.20],
		"baixo": [2, Vector2(84, 6), Vector2(100, 35), Vector2(51, 57), 47.0, 0.05, -0.05],
		"poder": [2, Vector2(101, 6), Vector2(117, 29), Vector2(69, 53), 47.0, 0.0, 0.10],
		"mduck": [1, Vector2(387, 3), Vector2(407, 41), Vector2(335, 42), 58.0, 0.05, 0.95],
		"foguete": [1, Vector2(38, 2), Vector2(52, 36), Vector2(8, 86), 56.0, 0.0, 0.05],
	},
}
## [vista, olhos e ombro a partir do topo do cabelo, largura da cabeca]
const MOUNT := {
	"g": [1, Vector2(18, 36), Vector2(-28, 64), 54.0],
	"a": [1, Vector2(20, 42), Vector2(-36, 74), 50.0],
	"t": [1, Vector2(8, 29), Vector2(-32, 60), 42.0],
	"b": [1, Vector2(11, 30), Vector2(-42, 44), 47.0],
}
## Montado no foguete: [assento, maos] na imagem PREFIXO_foguete.png
const RIDE := {
	"g": [Vector2(22, 130), Vector2(80, 92)],
	"a": [Vector2(70, 143), Vector2(126, 104)],
	"t": [Vector2(72, 160), Vector2(136, 118)],
	"b": [Vector2(26, 160), Vector2(86, 118)],
}
