extends CanvasLayer
## Medidor de desempenho (autoload "Perf").
## - A cada 5 s escreve uma linha "PERF ..." no log (adb logcat mostra no Fire TV).
## - Tecla F3 (ou o botao Menu do controle remoto) liga/desliga o texto na tela.

var _label: Label
var _acc := 0.0
var _frames := 0
var _max := 0.0
var _lines := 0
var _menu_times: Array = []

## Cinco toques no botao Menu em 3 s pedem o "modo demonstracao" (piloto automatico sem gravar placar).
signal demo_requested


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_label = Label.new()
	_label.position = Vector2(20, 660)
	_label.add_theme_font_size_override("font_size", 22)
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.add_theme_constant_override("outline_size", 6)
	_label.visible = false
	add_child(_label)


func _process(delta: float) -> void:
	_acc += delta
	_frames += 1
	_max = maxf(_max, delta)
	if _acc >= 5.0:
		var line := "fps=%.1f avg_ms=%.1f max_ms=%.1f nodes=%d objects=%d mem_mb=%.0f draws=%d" % [
			float(_frames) / _acc, 1000.0 * _acc / float(_frames), 1000.0 * _max,
			int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
			int(Performance.get_monitor(Performance.OBJECT_COUNT)),
			Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0,
			int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))]
		print("PERF ", line)
		_label.text = line
		_acc = 0.0
		_frames = 0
		_max = 0.0
		_lines += 1


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F3 or event.keycode == KEY_MENU:
			_label.visible = not _label.visible
		if event.keycode == KEY_MENU or event.keycode == KEY_F4:
			var now := Time.get_ticks_msec()
			_menu_times.append(now)
			while _menu_times.size() > 0 and now - int(_menu_times[0]) > 3000:
				_menu_times.pop_front()
			if _menu_times.size() >= 5:
				_menu_times.clear()
				demo_requested.emit()
