extends RefCounted
## Vibracao do controle do Xbox. Na Fire TV passa por nativo/Vibra.java; nos outros aparelhos, pelo Godot.

## efeito sonoro -> [motor forte, motor fraco (0 a 100), milissegundos]
const FEEL := {
	"hit": [90, 60, 260], "smash": [60, 70, 180], "powerdown": [60, 20, 300],
	"screech": [70, 40, 500], "trovao": [80, 30, 450], "grito": [100, 100, 600], "porta": [50, 20, 200],
	"portal": [40, 60, 500], "star": [50, 50, 180], "record": [40, 60, 400],
	"heart": [0, 45, 150], "shield": [0, 40, 130], "beat": [35, 0, 110],
}

static var _java: Object
static var _until := 0
static var _power := 0


static func setup() -> void:
	if not Engine.has_singleton("AndroidRuntime"):
		return
	var cls: Object = Engine.get_singleton("JavaClassWrapper").wrap("br.corridamaluca.Vibra")
	if cls != null and cls.start(Engine.get_singleton("AndroidRuntime").getApplicationContext()):
		_java = cls


static func sound(n: String) -> void:
	if FEEL.has(n):
		buzz(FEEL[n][0], FEEL[n][1], FEEL[n][2])


## Um tremor fraco nunca corta um forte que ainda esta acontecendo.
static func buzz(strong: int, weak: int, ms: int) -> void:
	var now := Time.get_ticks_msec()
	if now < _until and strong + weak <= _power:
		return
	_until = now + ms
	_power = strong + weak
	if _java != null:
		_java.buzz(strong, weak, ms)
	else:
		for j in Input.get_connected_joypads():
			Input.start_joy_vibration(j, weak / 100.0, strong / 100.0, ms / 1000.0)
