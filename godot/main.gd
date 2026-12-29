extends Control

const StageViewScript = preload("res://stage_view.gd")
const PANEL := Color("#211820")
const PANEL_LIGHT := Color("#30232d")
const CREAM := Color("#f3e8d9")
const MUTED := Color("#b9a6a2")
const GOLD := Color("#e9bd7a")
const RED := Color("#d65358")

var phase := "intro"
var stage: BakeryStage
var chapter_label: Label
var title_label: Label
var story_label: Label
var instruction_label: Label
var progress_label: Label
var select_button: Button
var left_button: Button
var right_button: Button
var up_button: Button
var down_button: Button
var cooking_task := ""
var running := false
var distance := 0.0
var jump_timer := 0.0
var jump_lock := 0.0
var drag_origin := Vector2.ZERO
var last_stir_angle := 0.0
var has_stir_angle := false
var stir_rotation := 0.0
var egg_taps := 0
var pour_amount := 0.0
var heat := 0.0
var oven_time := 0.0
var oven_started := false
var toast_time := 0.0
var escape_hazards := [27.0, 51.0, 74.0, 90.0]
var hazard_index := 0
var stumble_time := 0.0

func _ready() -> void:
	_build_ui()
	_show_intro()
	set_process(true)

func _build_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background := ColorRect.new()
	background.color = Color("#160f17")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	add_child(margin)

	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 7)
	margin.add_child(stack)

	var header := HBoxContainer.new()
	header.custom_minimum_size = Vector2(0, 30)
	stack.add_child(header)
	var brand := Label.new()
	brand.text = "✦  AZÚCAR  &  CENIZA"
	brand.add_theme_font_size_override("font_size", 13)
	brand.add_theme_color_override("font_color", CREAM)
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(brand)
	chapter_label = Label.new()
	chapter_label.text = "PRÓLOGO"
	chapter_label.add_theme_font_size_override("font_size", 10)
	chapter_label.add_theme_color_override("font_color", GOLD)
	chapter_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	header.add_child(chapter_label)

	var stage_panel := PanelContainer.new()
	stage_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage_panel.size_flags_stretch_ratio = 3.0
	stage_panel.custom_minimum_size = Vector2(0, 246)
	_apply_panel(stage_panel)
	stack.add_child(stage_panel)
	stage = StageViewScript.new()
	stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage.stage_pressed.connect(_on_stage_pressed)
	stage.stage_released.connect(_on_stage_released)
	stage.stage_dragged.connect(_on_stage_dragged)
	stage_panel.add_child(stage)

	var story_panel := PanelContainer.new()
	story_panel.custom_minimum_size = Vector2(0, 103)
	_apply_panel(story_panel)
	stack.add_child(story_panel)
	var story_stack := VBoxContainer.new()
	story_stack.add_theme_constant_override("separation", 3)
	story_panel.add_child(story_stack)
	title_label = Label.new()
	title_label.text = ""
	title_label.add_theme_font_size_override("font_size", 17)
	title_label.add_theme_color_override("font_color", CREAM)
	story_stack.add_child(title_label)
	story_label = Label.new()
	story_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	story_label.add_theme_font_size_override("font_size", 11)
	story_label.add_theme_color_override("font_color", MUTED)
	story_stack.add_child(story_label)

	instruction_label = Label.new()
	instruction_label.text = ""
	instruction_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	instruction_label.custom_minimum_size = Vector2(0, 17)
	instruction_label.add_theme_font_size_override("font_size", 10)
	instruction_label.add_theme_color_override("font_color", GOLD)
	stack.add_child(instruction_label)

	var control_panel := PanelContainer.new()
	control_panel.custom_minimum_size = Vector2(0, 116)
	_apply_panel(control_panel)
	stack.add_child(control_panel)
	var controls := HBoxContainer.new()
	controls.add_theme_constant_override("separation", 8)
	control_panel.add_child(controls)

	var dpad := GridContainer.new()
	dpad.columns = 3
	dpad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dpad.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dpad.add_theme_constant_override("h_separation", 4)
	dpad.add_theme_constant_override("v_separation", 3)
	controls.add_child(dpad)
	_add_spacer(dpad)
	up_button = _make_button("▲", 13, 46, 34)
	up_button.pressed.connect(_press_jump)
	dpad.add_child(up_button)
	_add_spacer(dpad)
	left_button = _make_button("◀", 13, 46, 34)
	left_button.button_down.connect(func(): _set_running(false))
	left_button.button_up.connect(func(): _set_running(false))
	dpad.add_child(left_button)
	down_button = _make_button("▼", 13, 46, 34)
	down_button.pressed.connect(_press_jump)
	dpad.add_child(down_button)
	right_button = _make_button("▶", 13, 46, 34)
	right_button.button_down.connect(func(): _set_running(true))
	right_button.button_up.connect(func(): _set_running(false))
	right_button.mouse_exited.connect(func(): _set_running(false))
	dpad.add_child(right_button)

	var actions := VBoxContainer.new()
	actions.custom_minimum_size = Vector2(112, 0)
	actions.size_flags_vertical = Control.SIZE_EXPAND_FILL
	controls.add_child(actions)
	select_button = _make_button("A\nSELECCIONAR", 12, 108, 70)
	select_button.size_flags_vertical = Control.SIZE_EXPAND_FILL
	select_button.pressed.connect(_on_select)
	actions.add_child(select_button)
	var key_hint := Label.new()
	key_hint.text = "FLECHAS · WASD"
	key_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	key_hint.add_theme_font_size_override("font_size", 8)
	key_hint.add_theme_color_override("font_color", MUTED)
	actions.add_child(key_hint)

func _apply_panel(panel: PanelContainer) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = PANEL
	style.border_color = Color("#4a333c")
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	style.content_margin_left = 9
	style.content_margin_right = 9
	style.content_margin_top = 7
	style.content_margin_bottom = 7
	panel.add_theme_stylebox_override("panel", style)

func _make_button(text: String, font_size: int, min_width: int, min_height: int) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(min_width, min_height)
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", font_size)
	button.add_theme_color_override("font_color", CREAM)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", GOLD)
	var normal := StyleBoxFlat.new()
	normal.bg_color = PANEL_LIGHT
	normal.border_color = Color("#70454b")
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(6)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#49313d")
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color("#70414a")
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("focus", normal)
	return button

func _add_spacer(grid: GridContainer) -> void:
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(46, 34)
	grid.add_child(spacer)

func _set_story(title: String, body: String, instruction: String) -> void:
	title_label.text = title
	story_label.text = body
	instruction_label.text = instruction

func _show_intro() -> void:
	phase = "intro"
	chapter_label.text = "PRÓLOGO · LA OFERTA"
	_set_story("Azúcar y Ceniza", "Un trabajo dulce. Una casa demasiado silenciosa. Una niña de vestido rojo se detiene ante la confitería de la Señora Mora.", "TOCA A · SELECCIONAR PARA COMENZAR")
	stage.set_scene("intro")
	select_button.text = "A\nCOMENZAR"

func _on_select() -> void:
	if phase == "cooking" and cooking_task == "bake":
		heat = clampf(heat + 0.24, 0.0, 1.0)
		stage.set_scene("bake", heat)
		if heat >= 0.62:
			oven_started = true
		return
	match phase:
		"intro":
			phase = "offer"
			chapter_label.text = "PRÓLOGO · LA OFERTA"
			_set_story("Un empleo bajo la lluvia", "La dueña promete cama, comida y un sueldo generoso. Al abrir la puerta, una campanilla suena demasiado fuerte.", "TOCA A · ENTRAR A LA CONFITERÍA")
			stage.set_scene("offer")
			select_button.text = "A\nENTRAR"
		"offer":
			_start_task("package")
		"escape":
			_press_jump()
		"ending":
			_show_intro()
		_:
			say("Haz el gesto indicado directamente sobre la escena.")

func _start_task(task: String) -> void:
	phase = "cooking"
	cooking_task = task
	pour_amount = 0.0
	egg_taps = 0
	stir_rotation = 0.0
	has_stir_angle = false
	heat = 0.0
	oven_time = 0.0
	oven_started = false
	stage.egg_taps = egg_taps
	stage.set_scene(task, 0.0)
	select_button.text = "A\nSELECCIONAR"
	match task:
		"package":
			chapter_label.text = "DÍA 01 · LA RECETA"
			_set_story("1 · Abre el paquete", "La Señora Mora te entrega un paquete de harina. Desliza el dedo sobre la tira para rasgarlo.", "DESLIZA EN HORIZONTAL SOBRE EL PAQUETE")
		"egg":
			_set_story("2 · Casca el huevo", "Toca dos veces el huevo para quebrar la cáscara y dejarlo caer en el tazón.", "TOCA EL HUEVO DOS VECES")
		"pour":
			_set_story("3 · Añade la leche", "Inclina la jarra manteniendo el dedo sobre ella. Suelta cuando hayas servido suficiente.", "MANTÉN PULSADO SOBRE LA JARRA")
		"stir":
			_set_story("4 · Mezcla la masa", "La masa se espesa bajo la cuchara. Dibuja círculos amplios con el dedo dentro del tazón.", "HAZ TRES VUELTAS CIRCULARES")
		"bake":
			_set_story("5 · Al horno", "Gira la perilla tocando A. Detente en la zona verde y deja que se horneen.", "PULSA A PARA SUBIR EL CALOR · ZONA VERDE")

func _complete_task() -> void:
	match cooking_task:
		"package":
			_start_task("egg")
		"egg":
			_start_task("pour")
		"pour":
			_start_task("stir")
		"stir":
			_start_task("bake")
		"bake":
			phase = "reveal"
			chapter_label.text = "DÍA 02 · EL SECRETO"
			_set_story("Un ruido en la bodega", "Un golpe sordo llega desde detrás de la cocina. La Señora Mora ha salido. La llave cuelga de su abrigo.", "TOCA A · SEGUIR EL RUIDO")
			stage.set_scene("reveal")
			select_button.text = "A\nSEGUIR"

func _begin_betrayal() -> void:
	phase = "betrayal"
	_set_story("La receta que no era una receta", "La bodega huele a hierro y rosas marchitas. Junto al libro abierto, una cinta roja idéntica a la tuya. El cerrojo se mueve.", "TOCA A · ¡HUYE!")
	stage.set_scene("betrayal")
	select_button.text = "A\n¡HUIR!"

func _begin_escape() -> void:
	phase = "escape"
	distance = 0.0
	running = false
	jump_timer = 0.0
	jump_lock = 0.0
	hazard_index = 0
	stumble_time = 0.0
	chapter_label.text = "DÍA 03 · LA HUIDA"
	_set_story("¡Corre, pequeña!", "El pasillo parece alargarse. Corre hacia la salida y salta sobre los cajones. No mires atrás.", "MANTÉN ▶ PARA CORRER · ▲ PARA SALTAR")
	stage.set_scene("escape", 0.0)
	select_button.text = "A\nSALTAR"

func _finish_escape() -> void:
	phase = "ending"
	running = false
	chapter_label.text = "EPÍLOGO · AMANECER"
	_set_story("A salvo", "Sales a la calle al amanecer. Todavía sostienes la receta y tu cinta roja. Esta vez, sigues caminando.", "FIN · TOCA A PARA VOLVER A EMPEZAR")
	stage.set_scene("ending")
	select_button.text = "A\nREINICIAR"

func _on_stage_pressed(point: Vector2) -> void:
	drag_origin = _design_point(point)
	if phase == "cooking" and cooking_task == "pour" and _inside(drag_origin, Rect2(115, 80, 135, 120)):
		pour_amount = minf(1.0, pour_amount + 0.035)
		_update_stage_progress(pour_amount)
	if phase == "cooking" and cooking_task == "egg" and _inside(drag_origin, Rect2(130, 75, 100, 92)):
		egg_taps += 1
		stage.egg_taps = egg_taps
		var egg_progress := minf(1.0, float(egg_taps) / 2.0)
		_update_stage_progress(egg_progress)
		if egg_taps >= 2:
			_complete_task()
	elif phase == "reveal":
		_begin_betrayal()
	elif phase == "betrayal":
		_begin_escape()
	elif phase == "escape":
		_press_jump()

func _on_stage_released(_point: Vector2) -> void:
	if phase == "cooking" and cooking_task == "pour" and pour_amount >= 1.0:
		_complete_task()

func _on_stage_dragged(from_point: Vector2, to_point: Vector2) -> void:
	var start := _design_point(from_point)
	var finish := _design_point(to_point)
	if phase != "cooking":
		return
	match cooking_task:
		"package":
			if _inside(start, Rect2(115, 80, 135, 105)) and absf(finish.x - start.x) > 90.0:
				_update_stage_progress(1.0)
				_complete_task()
		"stir":
			_track_stir(finish)

func _track_stir(point: Vector2) -> void:
	var offset := point - Vector2(180, 145)
	var radius := offset.length()
	if radius < 34.0 or radius > 115.0:
		has_stir_angle = false
		return
	var angle := atan2(offset.y, offset.x)
	if has_stir_angle:
		var delta_angle := wrapf(angle - last_stir_angle, -PI, PI)
		stir_rotation += absf(delta_angle)
	last_stir_angle = angle
	has_stir_angle = true
	var stir_progress := clampf(stir_rotation / (TAU * 3.0), 0.0, 1.0)
	_update_stage_progress(stir_progress)
	if stir_progress >= 1.0:
		_complete_task()

func _design_point(point: Vector2) -> Vector2:
	return Vector2(point.x * 360.0 / maxf(stage.size.x, 1.0), point.y * 300.0 / maxf(stage.size.y, 1.0))

func _inside(point: Vector2, area: Rect2) -> bool:
	return area.has_point(point)

func _update_stage_progress(value: float) -> void:
	stage.set_scene(cooking_task, value)
	if cooking_task == "egg":
		progress_label_update("HUEVOS  %d / 2" % mini(egg_taps, 2))

func progress_label_update(_text: String) -> void:
	# Kept as a hook for optional in-scene progress text; task instructions stay uncluttered.
	pass

func _set_running(value: bool) -> void:
	if phase == "escape":
		running = value

func _press_jump() -> void:
	if phase != "escape":
		return
	jump_timer = 0.62
	jump_lock = 0.28
	stage.jump_offset = 28.0
	stage.queue_redraw()

func _on_key_down(event: InputEvent) -> void:
	if event.is_action_pressed("move_right"):
		_set_running(true)
	elif event.is_action_pressed("move_left"):
		_set_running(false)
	elif event.is_action_pressed("jump"):
		_press_jump()
	elif event.is_action_pressed("select"):
		_on_select()

func _unhandled_input(event: InputEvent) -> void:
	_on_key_down(event)
	if event.is_action_released("move_right"):
		_set_running(false)

func _process(delta: float) -> void:
	if toast_time > 0.0:
		toast_time -= delta
	if phase == "cooking" and cooking_task == "pour" and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		pour_amount = minf(1.0, pour_amount + delta * 0.42)
		_update_stage_progress(pour_amount)
	if phase == "cooking" and cooking_task == "bake":
		_process_oven(delta)
	if phase == "escape":
		_process_escape(delta)
	if jump_timer > 0.0:
		jump_timer = maxf(0.0, jump_timer - delta)
		stage.jump_offset = 28.0 * sin((jump_timer / 0.62) * PI)
		stage.queue_redraw()

func _process_oven(delta: float) -> void:
	if oven_started:
		oven_time += delta
		stage.set_scene("bake", clampf(oven_time / 2.6, 0.0, 1.0))
		if oven_time >= 2.6:
			_complete_task()

func _process_escape(delta: float) -> void:
	if running:
		distance = minf(100.0, distance + delta * 17.0)
		if hazard_index < escape_hazards.size():
			var hazard: float = escape_hazards[hazard_index]
			if distance >= hazard - 1.0:
				if jump_timer > 0.0:
					hazard_index += 1
					stumble_time = 0.0
				else:
					distance = maxf(0.0, distance - 4.0)
					hazard_index += 1
					stumble_time = 0.0
		else:
			stumble_time = 0.0
	stage.set_scene("escape", distance / 100.0)
	if distance >= 100.0:
		_finish_escape()

func say(_message: String) -> void:
	# Kept deliberately quiet: the action hint remains readable and touch-first.
	pass
