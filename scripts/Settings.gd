extends CanvasLayer
# Меню налаштувань камери та графіки, збереження в user://
const PATH = "user://settings.cfg"
const DEF = {"rot_sens": 1.0, "pan_speed": 1.0, "zoom_speed": 1.0, "min_dist": 8.0, "max_dist": 45.0, "invert": false, "quality": 1, "fps": 60}
const RANGES = {"rot_sens": [0.2, 3.0, "Чутливість обертання"], "pan_speed": [0.2, 3.0, "Швидкість переміщення"], "zoom_speed": [0.3, 2.0, "Швидкість зуму"], "min_dist": [6.0, 18.0, "Мін. відстань"], "max_dist": [20.0, 70.0, "Макс. відстань"]}
var v = DEF.duplicate()
var sun : DirectionalLight3D
var cam : Camera3D
var panel = PanelContainer.new()
var widgets = {}

func _ready():
	layer = 2
	var theme = Theme.new()
	theme.default_font = load("res://fonts/DejaVuSans.ttf")
	theme.default_font_size = 16
	panel.theme = theme
	var file = ConfigFile.new()
	if file.load(PATH) == OK:
		for k in DEF:
			var x = file.get_value("s", k, DEF[k])
			if typeof(x) == typeof(DEF[k]):
				v[k] = clamp(x, RANGES[k][0], RANGES[k][1]) if RANGES.has(k) else x
	var open = button(self, "Налаштування", "toggle")
	open.theme = theme
	open.position = Vector2(12, 12)
	open.custom_minimum_size = Vector2(150, 44)
	add_child(panel)
	panel.position = Vector2(240, 30)
	panel.custom_minimum_size = Vector2(540, 0)
	panel.hide()
	var box = VBoxContainer.new()
	panel.add_child(box)
	for k in RANGES:
		var s = row(box, RANGES[k][2], HSlider.new(), k)
		s.min_value = RANGES[k][0]
		s.max_value = RANGES[k][1]
		s.step = 0.1
		s.value_changed.connect(change.bind(k))
	var inv = row(box, "Інверсія обертання", CheckBox.new(), "invert")
	inv.toggled.connect(change.bind("invert"))
	var q = row(box, "Графіка", OptionButton.new(), "quality")
	for n in ["Low", "Medium", "High", "Ultra"]:
		q.add_item(n)
	q.item_selected.connect(change.bind("quality"))
	var fps = row(box, "Обмеження FPS", OptionButton.new(), "fps")
	for n in [30, 60, 120]:
		fps.add_item(str(n), n)
	fps.item_selected.connect(pick_fps)
	button(box, "Камера в стандартне положення", "home")
	button(box, "Reset to Default", "reset")
	button(box, "Закрити", "toggle")
	refresh()

func button(parent, text, method):
	var b = Button.new()
	b.text = text
	b.custom_minimum_size.y = 36
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(Callable(self, method))
	parent.add_child(b)
	return b

func row(parent, text, w, key):
	var h = HBoxContainer.new()
	var l = Label.new()
	l.text = text
	l.custom_minimum_size.x = 240
	w.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	w.custom_minimum_size.y = 30
	w.focus_mode = Control.FOCUS_NONE
	h.add_child(l)
	h.add_child(w)
	parent.add_child(h)
	widgets[key] = w
	return w

func refresh():
	for k in RANGES:
		widgets[k].value = v[k]
	widgets.invert.button_pressed = v.invert
	v.quality = int(clamp(v.quality, 0, 3))
	widgets.quality.select(v.quality)
	if not v.fps in [30, 60, 120]:
		v.fps = 60
	widgets.fps.select(widgets.fps.get_item_index(v.fps))
	apply()

func change(value, key):
	v[key] = value
	apply()

func pick_fps(i):
	change(widgets.fps.get_item_id(i), "fps")

func apply():
	var q = v.quality
	Engine.max_fps = v.fps
	sun.shadow_enabled = true
	sun.directional_shadow_mode = [DirectionalLight3D.SHADOW_ORTHOGONAL, DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS, DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS, DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS][q]
	sun.directional_shadow_max_distance = [40, 55, 80, 120][q]
	RenderingServer.directional_shadow_atlas_set_size([1024, 2048, 2048, 4096][q], true)
	RenderingServer.directional_soft_shadow_filter_set_quality([2, 2, 3, 4][q])
	var vp = get_viewport()
	vp.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_2X, Viewport.MSAA_4X][q]
	vp.scaling_3d_scale = [0.7, 0.85, 1.0, 1.0][q]
	cam.far = [110, 170, 260, 400][q]

func is_open():
	return panel.visible

func home():
	cam.home()

func reset():
	v = DEF.duplicate()
	cam.home()
	refresh()

func toggle():
	panel.visible = not panel.visible
	if not panel.visible:
		var file = ConfigFile.new()
		for k in v:
			file.set_value("s", k, v[k])
		file.save(PATH)
