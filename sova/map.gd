extends Control
# Карта уровней: листается пальцем
const Kit = preload("res://kit.gd")
const Store = preload("res://store.gd")

func _ready() -> void:
	Store.load_once()
	Kit.background(self)
	var root := VBoxContainer.new()
	root.set_anchors_preset(PRESET_FULL_RECT)
	add_child(root)
	Kit.safe(self, root)
	var back := Kit.button("‹ Меню", 40, Store.col("card"))
	back.size_flags_horizontal = SIZE_SHRINK_BEGIN
	back.pressed.connect(_go.bind("res://main.tscn"))
	root.add_child(back)
	var passed := int(Store.data.passed)
	root.add_child(Kit.label("Пройдено: %d из 30" % passed, 56, Store.col("text")))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.scroll_deadzone = 24
	root.add_child(scroll)
	var path := Control.new()
	path.custom_minimum_size = Vector2(1000, 30 * 230 + 200)
	path.mouse_filter = MOUSE_FILTER_PASS
	scroll.add_child(path)
	for i in 30:
		var color := Color("43ad55") if i < passed else (Color("4a86e8") if i == passed else Color("b9bfce"))
		var b := Kit.button(str(i + 1), 56, color)
		b.size = Vector2(180, 160)
		b.position = Vector2(410 + sin(i * 0.9) * 300, 20 + i * 230)
		b.mouse_filter = MOUSE_FILTER_PASS
		b.disabled = i > passed
		b.add_theme_stylebox_override("disabled", Kit.box(color))
		if i <= passed:
			b.pressed.connect(func():
				Store.data.play = i
				_go("res://game.tscn"))
		path.add_child(b)
	var soon := Kit.label("Уровни 31–100 скоро", 44, Store.col("muted"))
	soon.position = Vector2(0, 30 * 230 + 40)
	soon.size.x = 1000
	path.add_child(soon)
	scroll.set_deferred("scroll_vertical", maxi(passed * 230 - 600, 0))

func _go(scene: String) -> void:
	get_tree().change_scene_to_file(scene)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_go("res://main.tscn")
