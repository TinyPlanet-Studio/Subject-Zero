extends CanvasLayer

var distance_label: Label
var progression_label: Label
var money_label: Label
var timer_label: Label
var best_label: Label
var deaths_label: Label
var summary_panel: PanelContainer
var summary_label: Label
var shop_button: Button
var player_ref: CharacterBody2D


func _ready() -> void:
	_build_hud()
	var player := get_tree().get_first_node_in_group("player")
	if player:
		player_ref = player


func _process(_delta: float) -> void:
	if not is_instance_valid(player_ref):
		player_ref = get_tree().get_first_node_in_group("player")
	if not is_instance_valid(player_ref):
		return
	distance_label.text = "Distance: %d" % roundi(player_ref.distance_from_spawn)
	progression_label.text = "Progression: %d" % player_ref.progression
	money_label.text = "Money: $%s" % str(snapped(RobotManager.money, 0.01))
	timer_label.text = "Time: %s" % _format_time(player_ref.run_time)
	best_label.text = "Best: %d" % roundi(player_ref.best_distance)
	deaths_label.text = "Deaths: %d" % player_ref.death_count


func _build_hud() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var stats := VBoxContainer.new()
	stats.position = Vector2(16, 16)
	stats.add_theme_constant_override("separation", 4)
	root.add_child(stats)

	distance_label = _make_label(stats, "Distance: 0")
	progression_label = _make_label(stats, "Progression: 1")
	money_label = _make_label(stats, "Money: $0")
	timer_label = _make_label(stats, "Time: 00:00.00")
	best_label = _make_label(stats, "Best: 0")
	deaths_label = _make_label(stats, "Deaths: 0")

	shop_button = Button.new()
	shop_button.text = "Shop"
	shop_button.position = Vector2(16, 190)
	shop_button.mouse_filter = Control.MOUSE_FILTER_STOP
	shop_button.pressed.connect(_toggle_shop)
	root.add_child(shop_button)

	_build_touch_controls(root)

	summary_panel = PanelContainer.new()
	summary_panel.set_anchors_preset(Control.PRESET_CENTER)
	summary_panel.position = Vector2(-190, -130)
	summary_panel.custom_minimum_size = Vector2(380, 260)
	summary_panel.visible = false
	root.add_child(summary_panel)

	var summary_box := VBoxContainer.new()
	summary_panel.add_child(summary_box)
	var heading := Label.new()
	heading.text = "RUN COMPLETE"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	summary_box.add_child(heading)
	summary_label = Label.new()
	summary_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	summary_box.add_child(summary_label)
	var restart := Button.new()
	restart.text = "Run Again"
	restart.pressed.connect(_restart_run)
	summary_box.add_child(restart)


func _make_label(parent: Node, value: String) -> Label:
	var label := Label.new()
	label.text = value
	parent.add_child(label)
	return label


func _toggle_shop() -> void:
	var shop := get_tree().current_scene.find_child("Shop", true, false)
	if shop:
		shop.visible = not shop.visible


func show_summary(player: Node) -> void:
	summary_label.text = "Distance: %d\nProgression: %d\nTime: %s\nEarned: $%s\nBest distance: %d\nDeaths: %d" % [
		roundi(player.distance_from_spawn),
		player.progression,
		_format_time(player.run_time),
		str(snapped(player.run_earnings, 0.01)),
		roundi(player.best_distance),
		player.death_count
	]
	summary_panel.visible = true


func _restart_run() -> void:
	if is_instance_valid(player_ref):
		player_ref.respawn()
	summary_panel.visible = false


func _format_time(seconds: float) -> String:
	var minutes := floori(seconds / 60.0)
	var remaining := fmod(seconds, 60.0)
	return "%02d:%05.2f" % [minutes, remaining]



func _build_touch_controls(root: Control) -> void:
	if not DisplayServer.is_touchscreen_available():
		return

	_create_touch_button(root, "◀", "left", Vector2(28, -132), Vector2(104, -52), false)
	_create_touch_button(root, "▶", "right", Vector2(116, -132), Vector2(192, -52), false)
	_create_touch_button(root, "JUMP", "jump", Vector2(-132, -150), Vector2(-28, -58), true)


func _create_touch_button(root: Control, caption: String, action: String, top_left: Vector2, bottom_right: Vector2, right_anchored: bool) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = bottom_right - top_left
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	if right_anchored:
		button.anchor_left = 1.0
		button.anchor_right = 1.0
	else:
		button.anchor_left = 0.0
		button.anchor_right = 0.0
	button.offset_left = top_left.x
	button.offset_top = top_left.y
	button.offset_right = bottom_right.x
	button.offset_bottom = bottom_right.y
	button.button_down.connect(_press_touch_action.bind(action))
	button.button_up.connect(_release_touch_action.bind(action))
	root.add_child(button)


func _press_touch_action(action: String) -> void:
	Input.action_press(action)


func _release_touch_action(action: String) -> void:
	Input.action_release(action)
