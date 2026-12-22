extends RefCounted
## Passaros (obstaculos voadores). hw/ht = meia-largura e altura da colisao.
## low: precisa pular. high: nao pular (voa alto). vx_extra: velocidade propria extra (px/s).
## bee: usa o desenho da abelha; os demais usam Art.bird() com as cores abaixo.

const DEF := {
	"bee": {"hw": 36.0, "ht": 52.0, "bee": true},
	"sparrow": {"hw": 32.0, "ht": 42.0, "body": Color(0.35, 0.60, 1.0), "belly": Color(0.95, 0.97, 1.0), "wing": Color(0.20, 0.40, 0.85), "scale": 1.0, "low": true},
	"parrot": {"hw": 38.0, "ht": 46.0, "body": Color(0.95, 0.25, 0.30), "belly": Color(1.0, 0.85, 0.40), "wing": Color(0.30, 0.75, 0.40), "scale": 1.0},
	"eagle": {"hw": 46.0, "ht": 50.0, "body": Color(0.55, 0.35, 0.85), "belly": Color(0.92, 0.88, 1.0), "wing": Color(0.40, 0.22, 0.70), "scale": 1.25, "high": true},
	"diver": {"hw": 36.0, "ht": 44.0, "body": Color(1.0, 0.55, 0.15), "belly": Color(1.0, 0.92, 0.62), "wing": Color(0.90, 0.40, 0.10), "scale": 1.0},
	"swift": {"hw": 30.0, "ht": 38.0, "body": Color(0.30, 0.80, 0.40), "belly": Color(0.90, 1.0, 0.85), "wing": Color(0.20, 0.60, 0.30), "scale": 0.85, "vx_extra": 240.0},
}
