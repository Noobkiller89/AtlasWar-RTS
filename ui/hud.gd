extends CanvasLayer
## HUD de la Fase 1 (parcial): barra superior con pausa táctica, panel de selección,
## botón de formación y líneas de orden (fantasmas mientras está en pausa).

signal pause_toggled(paused: bool)
signal formation_cycled
signal select_army
signal area_mode_toggled(on: bool)
signal engage_toggled(on: bool)

const RadialMenu = preload("res://ui/radial_menu.gd")
const Minimap = preload("res://ui/minimap.gd")

const GOLD := Color("#d9a21b")
const FORMATION_LABELS := ["▭ Línea", "▯ Columna", "◻ Cuadrado", "⁘ Dispersa", "▲ Cuña"]

var info: Label
var pause_button: Button
var selection_label: Label
var formation_button: Button
var area_button: Button
var army_button: Button
var engage_button: Button
var radial: Control
var _hint: Label
var minimap: Control
var overlay: Node2D
var _pause_frame: ReferenceRect
var _pause_tint: ColorRect
## Órdenes que se dibujan: [desde, hasta, tiempo_restante (s) o -1 si esperan al reanudar, es_ataque]
var _orders: Array = []
var _cam: Camera3D


func _ready() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	_pause_tint = ColorRect.new()
	_pause_tint.color = Color(0.15, 0.13, 0.1, 0.35)
	_pause_tint.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause_tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pause_tint.visible = false
	root.add_child(_pause_tint)
	_pause_frame = ReferenceRect.new()
	_pause_frame.border_color = GOLD
	_pause_frame.border_width = 6.0
	_pause_frame.editor_only = false
	_pause_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pause_frame.visible = false
	root.add_child(_pause_frame)

	overlay = Node2D.new()
	add_child(overlay)

	var top := PanelContainer.new()
	top.position = Vector2(16, 12)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(top)
	info = Label.new()
	info.add_theme_font_size_override("font_size", 18)
	top.add_child(info)

	pause_button = _button("⏸  PAUSA", 26)
	pause_button.toggle_mode = true
	pause_button.set_anchors_preset(Control.PRESET_CENTER_TOP)
	pause_button.position = Vector2(-90, 10)
	pause_button.custom_minimum_size = Vector2(180, 64)
	pause_button.toggled.connect(_on_pause)
	root.add_child(pause_button)

	# Minimapa abajo a la izquierda.
	minimap = Minimap.new()
	minimap.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	minimap.size = Vector2(200, 200)
	minimap.position = Vector2(16, -216)
	root.add_child(minimap)

	# Fila de botones de selección y postura, junto al minimapa.
	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	row.position = Vector2(232, -96)
	row.add_theme_constant_override("separation", 10)
	root.add_child(row)
	area_button = _button("▢ Área", 22)
	area_button.toggle_mode = true
	area_button.custom_minimum_size = Vector2(130, 80)
	area_button.toggled.connect(func(on):
		area_button.modulate = GOLD.lightened(0.3) if on else Color.WHITE
		show_hint("Arrastra para seleccionar" if on else "")
		area_mode_toggled.emit(on))
	row.add_child(area_button)
	army_button = _button("👥 Ejército", 22)
	army_button.custom_minimum_size = Vector2(150, 80)
	army_button.pressed.connect(func(): select_army.emit())
	row.add_child(army_button)
	engage_button = _button("⚔ Combatir", 22)
	engage_button.toggle_mode = true
	engage_button.button_pressed = true
	engage_button.custom_minimum_size = Vector2(160, 80)
	engage_button.toggled.connect(func(on):
		engage_button.text = "⚔ Combatir" if on else "➜ Solo mover"
		engage_toggled.emit(on))
	row.add_child(engage_button)

	var bottom := PanelContainer.new()
	bottom.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	bottom.position = Vector2(232, -150)
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bottom)
	selection_label = Label.new()
	selection_label.add_theme_font_size_override("font_size", 20)
	selection_label.text = "Varias: mantén en vacío y arrastra · doble toque en vacío = todas las visibles"
	bottom.add_child(selection_label)

	formation_button = _button(FORMATION_LABELS[0], 24)
	formation_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	formation_button.custom_minimum_size = Vector2(200, 96)
	formation_button.position = Vector2(-216, -112)
	formation_button.pressed.connect(func(): formation_cycled.emit())
	root.add_child(formation_button)

	_hint = Label.new()
	_hint.add_theme_font_size_override("font_size", 30)
	_hint.add_theme_color_override("font_color", GOLD)
	_hint.add_theme_color_override("font_outline_color", Color.BLACK)
	_hint.add_theme_constant_override("outline_size", 8)
	_hint.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_hint.position = Vector2(-200, 90)
	_hint.custom_minimum_size = Vector2(400, 40)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_hint)

	radial = RadialMenu.new()
	radial.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(radial)


func _button(text: String, size: int) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", size)
	b.focus_mode = Control.FOCUS_NONE
	return b


func _on_pause(pressed: bool) -> void:
	pause_button.text = "▶  REANUDAR" if pressed else "⏸  PAUSA"
	_pause_tint.visible = pressed
	_pause_frame.visible = pressed
	if not pressed:
		for o in _orders:
			if o[2] < 0.0:
				o[2] = 1.0
	pause_toggled.emit(pressed)


## Rectángulo de selección de área (en coordenadas de pantalla); Rect2() para ocultarlo.
var area_rect := Rect2()


func show_hint(text: String) -> void:
	_hint.text = text


func is_paused() -> bool:
	return pause_button.button_pressed


func set_formation(f: int) -> void:
	formation_button.text = FORMATION_LABELS[f]


func add_order_line(from: Vector3, to: Vector3, attack := false) -> void:
	_orders.append([from, to, -1.0 if is_paused() else 1.0, attack])


func update_orders(cam: Camera3D, delta: float) -> void:
	_cam = cam
	var keep: Array = []
	for o in _orders:
		if o[2] >= 0.0:
			o[2] -= delta
			if o[2] <= 0.0:
				continue
		keep.append(o)
	_orders = keep
	overlay.queue_redraw()
	if not overlay.draw.is_connected(_draw_orders):
		overlay.draw.connect(_draw_orders)


func _draw_orders() -> void:
	if area_rect.size != Vector2.ZERO:
		overlay.draw_rect(area_rect, Color(0.6, 1.0, 0.6, 0.15))
		overlay.draw_rect(area_rect, Color(0.6, 1.0, 0.6, 0.9), false, 3.0)
	if _cam == null:
		return
	for o in _orders:
		var a := _cam.unproject_position(o[0])
		var b := _cam.unproject_position(o[1])
		var alpha: float = 0.9 if o[2] < 0.0 else clampf(o[2], 0.0, 1.0)
		var base := Color(1.0, 0.3, 0.25) if o[3] else Color.WHITE
		var col := Color(GOLD, alpha) if o[2] < 0.0 else Color(base, alpha)
		overlay.draw_dashed_line(a, b, col, 4.0, 14.0)
		overlay.draw_arc(b, 18.0, 0, TAU, 24, col, 3.0)
		if o[3]:
			overlay.draw_line(b + Vector2(-12, -12), b + Vector2(12, 12), col, 4.0)
			overlay.draw_line(b + Vector2(-12, 12), b + Vector2(12, -12), col, 4.0)
