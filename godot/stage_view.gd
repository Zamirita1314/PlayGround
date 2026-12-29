extends Control
class_name BakeryStage

signal stage_pressed(point: Vector2)
signal stage_released(point: Vector2)
signal stage_dragged(from_point: Vector2, to_point: Vector2)

var scene_mode := "intro"
var task_progress := 0.0
var egg_taps := 0
var jump_offset := 0.0
var mood := 0.0

const INK := Color("#201722")
const PLUM := Color("#49313d")
const RED := Color("#a83245")
const GOLD := Color("#e9bd7a")
const CREAM := Color("#f1dfca")

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(0, 250)
	queue_redraw()

func set_scene(mode: String, progress: float = 0.0) -> void:
	scene_mode = mode
	task_progress = clampf(progress, 0.0, 1.0)
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			stage_pressed.emit(event.position)
		else:
			stage_released.emit(event.position)
		accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			stage_pressed.emit(event.position)
		else:
			stage_released.emit(event.position)
		accept_event()
	elif event is InputEventScreenDrag:
		stage_dragged.emit(event.position - event.relative, event.position)
		accept_event()
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		stage_dragged.emit(event.position - event.relative, event.position)
		accept_event()

func _draw() -> void:
	var sx := size.x / 360.0
	var sy := size.y / 300.0
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(sx, sy))
	_draw_room()
	match scene_mode:
		"intro", "offer":
			_draw_street()
		"package":
			_draw_baking_table()
			_draw_package()
		"egg":
			_draw_baking_table()
			_draw_egg()
		"pour":
			_draw_baking_table()
			_draw_jug()
		"stir":
			_draw_baking_table()
			_draw_bowl()
		"bake":
			_draw_baking_table()
			_draw_oven()
		"reveal", "betrayal":
			_draw_cellar()
		"escape":
			_draw_hallway()
		"ending":
			_draw_ending()
	_draw_grain()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_room() -> void:
	draw_rect(Rect2(0, 0, 360, 300), Color("#25202e"))
	for x in range(0, 361, 30):
		draw_rect(Rect2(x, 0, 1, 202), Color("#4a3440"))
	for y in range(25, 205, 28):
		draw_rect(Rect2(0, y, 360, 1), Color("#49313b"))
	draw_rect(Rect2(0, 202, 360, 98), Color("#34232d"))
	draw_rect(Rect2(0, 201, 360, 4), Color("#87604f"))
	# Warm lamp, little window and checkerboard flour tiles.
	draw_rect(Rect2(265, 13, 30, 4), Color("#d59b60"))
	draw_rect(Rect2(273, 17, 14, 14), Color("#9f654d"))
	draw_rect(Rect2(25, 24, 64, 55), Color("#738388"))
	draw_rect(Rect2(30, 29, 54, 45), Color("#b9c3aa"))
	draw_rect(Rect2(56, 29, 3, 45), Color("#70454a"))
	draw_rect(Rect2(30, 50, 54, 3), Color("#70454a"))
	for x in range(-10, 371, 42):
		draw_rect(Rect2(x, 244, 22, 1), Color("#563943"))

func _draw_street() -> void:
	draw_rect(Rect2(117, 77, 212, 125), Color("#67453e"))
	draw_rect(Rect2(126, 87, 192, 106), Color("#322630"))
	draw_rect(Rect2(137, 103, 70, 67), Color("#bdc9b5"))
	draw_rect(Rect2(170, 103, 3, 67), Color("#71464a"))
	draw_rect(Rect2(137, 136, 70, 3), Color("#71464a"))
	draw_rect(Rect2(235, 101, 57, 91), Color("#765047"))
	draw_rect(Rect2(247, 113, 32, 79), Color("#2b2029"))
	draw_rect(Rect2(145, 52, 138, 29), Color("#eee0c7"))
	_draw_text("MORA · PASTELERÍA", Vector2(154, 71), 11, INK)
	_draw_girl(Vector2(96, 191), 0.9)
	_draw_text("LLUVIA · 6:10 PM", Vector2(20, 32), 10, CREAM)

func _draw_baking_table() -> void:
	draw_rect(Rect2(15, 174, 330, 19), Color("#a57561"))
	draw_rect(Rect2(22, 193, 316, 44), Color("#60404a"))
	draw_rect(Rect2(28, 198, 304, 31), Color("#382832"))
	for x in range(38, 330, 34):
		draw_rect(Rect2(x, 202, 2, 23), Color("#8b5b54"))
	_draw_girl(Vector2(34, 178), 0.68)
	_draw_text("MESA DE PREPARACIÓN", Vector2(105, 163), 10, CREAM)
	_draw_text("HARINA  ·  AZÚCAR  ·  HUEVO  ·  LECHE", Vector2(48, 278), 9, Color("#c9b5aa"))

func _draw_package() -> void:
	draw_rect(Rect2(119, 89, 128, 88), Color("#b98255"))
	draw_rect(Rect2(126, 96, 114, 73), Color("#d6a86e"))
	draw_rect(Rect2(153, 96, 60, 73), Color("#ecd2a2"))
	draw_rect(Rect2(159, 107, 48, 41), Color("#bb7259"))
	_draw_text("HARINA", Vector2(163, 126), 11, CREAM)
	draw_rect(Rect2(174, 90, 12, 87), Color("#f1d89e"))
	_draw_text("DESLIZA PARA ABRIR", Vector2(113, 220), 12, GOLD)
	_draw_text("←  ARRASTRA  →", Vector2(128, 242), 10, CREAM)
	if task_progress > 0.0:
		draw_rect(Rect2(174, 90, 12, 87 * (1.0 - task_progress)), Color("#f1d89e"))

func _draw_egg() -> void:
	draw_rect(Rect2(106, 158, 148, 29), Color("#817264"))
	draw_rect(Rect2(113, 162, 134, 20), Color("#b9a58b"))
	if task_progress < 0.5:
		draw_circle(Vector2(180, 122), 33, Color("#f2e7d4"))
		draw_arc(Vector2(180, 122), 33, 0.15, 2.95, 16, Color("#d3bda5"), 2.0)
		_draw_text("TOCA DOS VECES PARA CASCAR", Vector2(78, 223), 11, GOLD)
	else:
		draw_polygon(PackedVector2Array([Vector2(146, 132), Vector2(158, 99), Vector2(177, 127)]), PackedColorArray([Color("#f2e7d4")]))
		draw_polygon(PackedVector2Array([Vector2(181, 126), Vector2(202, 98), Vector2(214, 137)]), PackedColorArray([Color("#eee0cc")]))
		draw_circle(Vector2(180, 156), 11, Color("#edb75d"))
		_draw_text("¡HUEVO A LA MEZCLA!", Vector2(104, 223), 11, GOLD)

func _draw_jug() -> void:
	draw_rect(Rect2(128, 92, 103, 81), Color("#9cafaa"))
	draw_rect(Rect2(136, 100, 87, 66), Color("#d8e1d3"))
	draw_rect(Rect2(213, 112, 26, 34), Color("#9cafaa"))
	draw_rect(Rect2(145, 107, 69, 51), Color("#f0ebdd"))
	draw_rect(Rect2(142, 94, 75, 7), Color("#c0c9b9"))
	var fill_h := 45.0 * task_progress
	draw_rect(Rect2(146, 158.0 - fill_h, 67, fill_h), Color("#f3dfb2"))
	_draw_text("MANTÉN PULSADO PARA VERTER", Vector2(69, 220), 11, GOLD)
	draw_rect(Rect2(83, 242, 194, 8), Color("#604452"))
	draw_rect(Rect2(85, 244, 190 * task_progress, 4), GOLD)

func _draw_bowl() -> void:
	draw_rect(Rect2(106, 109, 148, 8), Color("#cfb397"))
	draw_polygon(PackedVector2Array([Vector2(116, 117), Vector2(244, 117), Vector2(222, 181), Vector2(138, 181)]), PackedColorArray([Color("#a9b5ad")]))
	draw_polygon(PackedVector2Array([Vector2(125, 121), Vector2(235, 121), Vector2(218, 164), Vector2(142, 164)]), PackedColorArray([Color("#e3cda9")]))
	draw_arc(Vector2(180, 141), 34, task_progress * TAU, task_progress * TAU + PI * 1.5, 28, Color("#fff0cf"), 3.0)
	_draw_text("HAZ CÍRCULOS CON EL DEDO", Vector2(84, 220), 11, GOLD)
	_draw_text("VUELTAS  %d / 3" % mini(int(task_progress * 3.0), 3), Vector2(144, 241), 10, CREAM)
	draw_rect(Rect2(83, 256, 194, 7), Color("#604452"))
	draw_rect(Rect2(85, 258, 190 * task_progress, 3), GOLD)

func _draw_oven() -> void:
	draw_rect(Rect2(121, 61, 119, 142), Color("#47303a"))
	draw_rect(Rect2(130, 70, 101, 119), Color("#24202a"))
	draw_rect(Rect2(137, 81, 87, 85), Color("#7d4945"))
	draw_rect(Rect2(145, 91, 71, 66), Color("#db8e56"))
	draw_rect(Rect2(152, 108, 57, 39), Color("#f0b267"))
	draw_rect(Rect2(137, 171, 87, 5), Color("#d7ad79"))
	draw_circle(Vector2(180, 185), 7, GOLD)
	_draw_text("HORNO · %d°" % int(140 + task_progress * 80), Vector2(139, 221), 12, CREAM)
	draw_rect(Rect2(105, 247, 150, 7), Color("#604452"))
	draw_rect(Rect2(107, 249, 146 * task_progress, 3), Color("#ee9d67"))

func _draw_cellar() -> void:
	draw_rect(Rect2(0, 0, 360, 300), Color("#19151e"))
	for x in range(20, 360, 32):
		draw_rect(Rect2(x, 12, 2, 183), Color("#302630"))
	draw_rect(Rect2(32, 60, 111, 130), Color("#54343d"))
	draw_rect(Rect2(42, 71, 90, 105), Color("#2e202a"))
	draw_rect(Rect2(58, 84, 56, 78), Color("#392933"))
	draw_rect(Rect2(70, 101, 34, 4), Color("#b16d4f"))
	draw_rect(Rect2(183, 41, 126, 162), Color("#382732"))
	draw_rect(Rect2(194, 53, 103, 138), Color("#6e5140"))
	_draw_text("EL INGREDIENTE SECRETO…", Vector2(192, 220), 11, Color("#e08a75"))
	_draw_girl(Vector2(132, 192), 0.86)
	if scene_mode == "betrayal":
		_draw_owner(Vector2(259, 185), 1.1, true)
		_draw_text("¡CORRE!", Vector2(143, 40), 17, Color("#f27a70"))

func _draw_hallway() -> void:
	draw_rect(Rect2(0, 0, 360, 300), Color("#211722"))
	for x in range(-20, 400, 86):
		draw_rect(Rect2(x, 16, 49, 91), Color("#382833"))
		draw_rect(Rect2(x + 7, 24, 35, 75), Color("#72505a"))
		draw_rect(Rect2(x + 13, 31, 23, 61), Color("#29202a"))
		draw_rect(Rect2(x + 22, 28, 3, 61), GOLD)
	draw_rect(Rect2(0, 185, 360, 115), Color("#35242e"))
	for x in range(-12, 380, 52):
		draw_rect(Rect2(x, 194, 29, 16), Color("#63444a"))
		draw_rect(Rect2(x + 4, 188, 21, 6), Color("#8c5c53"))
	_draw_girl(Vector2(105, 183 - jump_offset), 0.9)
	_draw_owner(Vector2(258, 180), 0.95, true)
	draw_rect(Rect2(302, 70, 39, 114), Color("#dcbf91"))
	draw_rect(Rect2(310, 81, 24, 91), Color("#72806d"))
	_draw_text("SALIDA", Vector2(298, 57), 10, GOLD)
	draw_rect(Rect2(20, 265, 320, 8), Color("#523b49"))
	draw_rect(Rect2(22, 267, 316 * task_progress, 4), GOLD)

func _draw_ending() -> void:
	draw_rect(Rect2(0, 0, 360, 300), Color("#d7a76c"))
	draw_rect(Rect2(0, 171, 360, 129), Color("#4a4140"))
	draw_circle(Vector2(277, 59), 33, Color("#f3d09a"))
	_draw_girl(Vector2(170, 194), 1.45)
	_draw_text("A SALVO · AMANECER", Vector2(95, 36), 14, Color("#362630"))

func _draw_girl(pos: Vector2, scale_factor: float = 1.0) -> void:
	draw_set_transform(pos, 0.0, Vector2(scale_factor, scale_factor))
	draw_rect(Rect2(5, 0, 13, 10), Color("#e7b394"))
	draw_rect(Rect2(2, 0, 19, 8), Color("#17121b"))
	draw_rect(Rect2(0, 4, 5, 17), Color("#211821"))
	draw_rect(Rect2(17, 4, 5, 17), Color("#211821"))
	draw_rect(Rect2(4, 12, 14, 9), Color("#eee0d5"))
	draw_rect(Rect2(1, 21, 20, 22), RED)
	draw_rect(Rect2(4, 20, 14, 3), Color("#d95d62"))
	draw_rect(Rect2(4, 43, 5, 5), Color("#17121b"))
	draw_rect(Rect2(14, 43, 5, 5), Color("#17121b"))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(size.x / 360.0, size.y / 300.0))

func _draw_owner(pos: Vector2, scale_factor: float, menace: bool) -> void:
	draw_set_transform(pos, 0.0, Vector2(scale_factor, scale_factor))
	draw_rect(Rect2(4, 0, 17, 13), Color("#bd8c75"))
	draw_rect(Rect2(1, 0, 23, 7), Color("#4d3031"))
	draw_rect(Rect2(0, 4, 4, 17), Color("#452e32"))
	draw_rect(Rect2(21, 4, 4, 17), Color("#452e32"))
	draw_rect(Rect2(5, 14, 18, 30), Color("#392832"))
	draw_rect(Rect2(8, 11, 3, 3), Color("#21181d"))
	draw_rect(Rect2(17, 11, 3, 3), Color("#e5544c" if menace else "#21181d"))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(size.x / 360.0, size.y / 300.0))

func _draw_grain() -> void:
	# Sparse pixel-like dust keeps the illustration lively without obscuring touch targets.
	for i in range(25):
		var x := float((i * 71 + 19) % 357)
		var y := float((i * 47 + 13) % 290)
		draw_rect(Rect2(x, y, 1, 1), Color(1.0, 0.85, 0.68, 0.2))

func _draw_text(text: String, at: Vector2, font_size: int, color: Color) -> void:
	var font := ThemeDB.fallback_font
	if font:
		draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size, color)
