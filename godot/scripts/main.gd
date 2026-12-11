extends Control

const SAVE_PATH := "user://prototype_ch01.json"
const INK := Color("193d3b")
const CREAM := Color("fff0d0")
const GOLD := Color("e8c77c")
const SKY := Color("243c45")
const WATER := Color("4f8c91")
const FLOOR_Y := 944.0

var explorer_x := 285.0
var area := "pematang"
var saw_water_mark := false
var bamboo_step := 0 # 0: bayangan; 1: caping; 2: Luma menyorot; 3: kendi; 4: pesan; 5: batu; 6: pintu terbuka
var target_x := 285.0
var luma_x := 75.0
var luma_target := 75.0
var banyu_x := 175.0
var banyu_target := 175.0
var explorer_facing := 1.0
var luma_facing := 1.0
var banyu_facing := 1.0
var explorer_walk_distance := 0.0
var luma_walk_distance := 0.0
var banyu_walk_distance := 0.0
var luma_walking := false
var banyu_walking := false
var progress := 0 # 0: belum kentongan; 1: kentongan; 2: Banyu siap; 3: papan terbuka; 4: roda dipahami
var pending_action := ""
var inspect_action := ""
var inspect_time := 0.0
var opening := false
var opening_time := 0.0
var walking := false
var elapsed := 0.0
var message := "Air sawah naik. Periksa tanda pada tiang sebelum ke pondok."

var goal_label: Label
var title_label: Label
var message_label: Label
var hint_button: Button
var banyu_button: Button
var luma_button: Button

func _ready() -> void:
	_build_ui()
	_load_state()
	_refresh_ui()
	queue_redraw()

func _make_label(text_value: String, at: Vector2, box: Vector2, size: int, color: Color) -> Label:
	var item := Label.new()
	item.text = text_value
	item.position = at
	item.size = box
	item.add_theme_font_size_override("font_size", size)
	item.add_theme_color_override("font_color", color)
	item.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(item)
	return item

func _make_button(text_value: String, at: Vector2, box: Vector2, callback: Callable) -> Button:
	var item := Button.new()
	item.text = text_value
	item.position = at
	item.size = box
	item.add_theme_font_size_override("font_size", 23)
	item.pressed.connect(callback)
	add_child(item)
	return item

func _build_ui() -> void:
	_make_label("JEJAK PETUALANGAN · PROTOTIPE", Vector2(38, 50), Vector2(645, 34), 21, GOLD)
	title_label = _make_label("", Vector2(38, 92), Vector2(640, 65), 40, CREAM)
	goal_label = _make_label("", Vector2(38, 165), Vector2(640, 65), 22, CREAM)
	message_label = _make_label("", Vector2(42, 1010), Vector2(630, 82), 24, CREAM)
	luma_button = _make_button("Luma", Vector2(35, 1110), Vector2(150, 64), _call_luma)
	banyu_button = _make_button("Banyu", Vector2(200, 1110), Vector2(150, 64), _call_banyu)
	hint_button = _make_button("Petunjuk", Vector2(365, 1110), Vector2(150, 64), _show_hint)
	_make_button("Ulangi", Vector2(530, 1110), Vector2(150, 64), _restart)
	_make_label("Ketuk tanah untuk berjalan · ketuk benda untuk memeriksa", Vector2(42, 1186), Vector2(640, 30), 18, CREAM)
	_make_label("powered by Naltech", Vector2(230, 1235), Vector2(260, 28), 17, CREAM)

func _refresh_ui() -> void:
	title_label.text = {"pematang": "Pematang Sawah", "pondok": "Pondok Sawah Tua", "bambu": "Rumpun Bambu"}.get(area, "Jejak Petualangan")
	if area == "pematang":
		goal_label.text = "Tujuan: periksa tanda air, lalu ikuti bunyi ke pondok."
	elif area == "bambu":
		goal_label.text = "Sawah aman!" if bamboo_step >= 6 else "Tujuan: temukan cara membuka pintu air batu."
	elif progress >= 4:
		goal_label.text = "Roda air ditemukan. Jejak berikutnya menuju rumpun bambu."
	elif progress >= 3:
		goal_label.text = "Tujuan: periksa roda yang tersembunyi di bawah papan."
	else:
		goal_label.text = "Tujuan: temukan sumber kentongan sebelum air naik."
	message_label.text = message
	banyu_button.disabled = not ((area == "pondok" and progress == 1) or (area == "bambu" and bamboo_step == 2)) or opening or absf(banyu_x - banyu_target) > 0.5
	luma_button.disabled = area != "bambu" or bamboo_step != 1 or opening or absf(luma_x - luma_target) > 0.5
	hint_button.disabled = opening

func _process(delta: float) -> void:
	elapsed += delta
	if inspect_time > 0.0:
		inspect_time = maxf(0.0, inspect_time - delta)
		if inspect_time <= 0.0:
			inspect_action = ""
	var old_x := explorer_x
	if not opening:
		explorer_x = move_toward(explorer_x, target_x, 260.0 * delta)
	var explorer_delta := explorer_x - old_x
	walking = absf(explorer_delta) > 0.01
	if walking:
		explorer_facing = signf(explorer_delta)
		explorer_walk_distance += absf(explorer_delta)
	var old_banyu_x := banyu_x
	if absf(banyu_x - banyu_target) > 0.5:
		banyu_x = move_toward(banyu_x, banyu_target, 230.0 * delta)
		if absf(banyu_x - banyu_target) <= 0.5:
			if area == "pondok" and progress == 1:
				progress = 2
				message = "Banyu: Aku tahan papan ini. Coba ketuk papan lantainya!"
			elif area == "bambu" and bamboo_step == 2:
				bamboo_step = 3
				message = "Banyu: Papannya sudah kutahan. Ambil kendi di baliknya!"
			_save_state()
			_refresh_ui()
	var banyu_delta := banyu_x - old_banyu_x
	banyu_walking = absf(banyu_delta) > 0.01
	if banyu_walking:
		banyu_facing = signf(banyu_delta)
		banyu_walk_distance += absf(banyu_delta)
	var old_luma_x := luma_x
	if not (area == "bambu" and opening and opening_time >= 1.2) and absf(luma_x - luma_target) > 0.5:
		luma_x = move_toward(luma_x, luma_target, 260.0 * delta)
	var luma_delta := luma_x - old_luma_x
	luma_walking = absf(luma_delta) > 0.01
	if luma_walking:
		luma_facing = signf(luma_delta)
		luma_walk_distance += absf(luma_delta)
		if area == "bambu" and bamboo_step == 1 and absf(luma_x - luma_target) <= 0.5:
			bamboo_step = 2
			message = "Luma: Cahayanya menyingkap papan kecil di bawah caping. Periksa itu!"
			_save_state()
			_refresh_ui()
	if pending_action != "" and absf(explorer_x - target_x) < 1.0 and not opening:
		_finish_approach()
	if opening:
		opening_time += delta
		if area == "bambu" and opening_time > 1.2:
			var old_push_x := luma_x
			luma_x = 540.0 + 125.0 * clampf((opening_time - 1.2) / 1.25, 0.0, 1.0)
			luma_walking = absf(luma_x - old_push_x) > 0.01
			luma_facing = 1.0
			luma_walk_distance += absf(luma_x - old_push_x)
		if opening_time >= (2.45 if area == "bambu" else 1.25):
			opening = false
			if area == "pondok":
				progress = 3
				message = "Penjelajah: Papannya terbuka! Ada roda air di bawahnya."
			else:
				bamboo_step = 6
				luma_target = 665.0
				message = "Luma: Air beralih ke saluran cadangan. Sawah desa selamat! Dari lorong terdengar tiga ketukan baru..."
			_save_state()
			_refresh_ui()
	queue_redraw()

func _input(event: InputEvent) -> void:
	var point := Vector2.ZERO
	if event is InputEventScreenTouch and event.pressed:
		point = event.position
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		point = event.position
	else:
		return
	if opening or point.y < 230.0 or point.y > 990.0:
		return
	if area == "pematang":
		if Rect2(135, 585, 120, 280).has_point(point):
			_go_to_action(210.0, "water_mark")
		elif Rect2(575, 630, 145, 350).has_point(point):
			if saw_water_mark:
				_enter_area("pondok")
			else:
				message = "Luma: Lihat garis air di tiang itu dulu. Naiknya cepat sekali."
				_refresh_ui()
		else:
			pending_action = ""
			target_x = clampf(point.x, 80.0, 405.0)
		return
	if area == "bambu":
		if Rect2(0, 740, 90, 240).has_point(point):
			_enter_area("pondok")
		elif Rect2(110, 590, 125, 190).has_point(point):
			_go_to_action(180.0, "caping")
		elif bamboo_step >= 3 and Rect2(385, 725, 100, 155).has_point(point):
			_go_to_action(470.0, "jug")
		elif Rect2(300, 750, 135, 165).has_point(point):
			_go_to_action(345.0, "board_bamboo")
		elif Rect2(385, 725, 100, 155).has_point(point):
			_go_to_action(470.0, "jug")
		elif Rect2(560, 610, 160, 340).has_point(point):
			_go_to_action(500.0, "stone")
		else:
			pending_action = ""
			target_x = clampf(point.x, 80.0, 405.0)
		return
	if Rect2(0, 740, 90, 240).has_point(point):
		_enter_area("pematang")
		return
	if Rect2(625, 740, 95, 240).has_point(point):
		if progress >= 4:
			_enter_area("bambu")
		else:
			message = "Luma: Ikuti tali kentongan dulu. Kita perlu tahu arah aliran air."
			_refresh_ui()
		return
	if Rect2(475, 625, 130, 170).has_point(point):
		_go_to_action(440.0, "bell")
	elif Rect2(435, 830, 180, 135).has_point(point):
		if progress == 0:
			message = "Banyu: Dengarkan kentongannya dulu. Talinya menuju lantai."
			_refresh_ui()
		elif progress == 1:
			message = "Banyu: Papan ini berat. Panggil aku untuk menahannya."
			_refresh_ui()
		elif progress == 2:
			_go_to_action(385.0, "plank")
		else:
			_go_to_action(440.0, "wheel")
	else:
		pending_action = ""
		target_x = clampf(point.x, 80.0, 405.0)

func _go_to_action(x_value: float, action_name: String) -> void:
	target_x = x_value
	pending_action = action_name
	inspect_action = ""
	inspect_time = 0.0
	if absf(explorer_x - target_x) < 1.0:
		explorer_facing = -1.0 if action_name in ["water_mark", "caping", "jug"] else 1.0
	if absf(explorer_x - target_x) < 1.0:
		_finish_approach()

func _finish_approach() -> void:
	var action_name := pending_action
	pending_action = ""
	explorer_facing = -1.0 if action_name in ["water_mark", "caping", "jug"] else 1.0
	inspect_action = action_name
	inspect_time = 0.75
	match action_name:
		"water_mark":
			saw_water_mark = true
			message = "Penjelajah: Garis merah sudah terlewati. Kita cari sumber bunyi dari pondok!"
			_save_state()
		"bell":
			if progress == 0:
				progress = 1
				message = "Tiga ketukan! Banyu melihat talinya masuk ke bawah papan."
				_save_state()
			else:
				message = "Kentongan bergerak saat air memutar sesuatu di bawah pondok."
		"plank":
			opening = true
			opening_time = 0.0
			message = "Penjelajah: Banyu, tahan papannya. Aku angkat dari sisi ini!"
		"wheel":
			if progress >= 3:
				progress = 4
				message = "Banyu: Air memutar roda, lalu menarik tali kentongan. Ada tanda bambu ke arah timur!"
				_save_state()
		"caping":
			if bamboo_step == 0:
				bamboo_step = 1
				message = "Bayangan itu caping yang tertiup angin. Luma, sorot bagian bawahnya!"
				_save_state()
			else:
				message = "Di bawah caping ada tanda papan kecil di dekat bambu."
		"board_bamboo":
			if bamboo_step < 2:
				message = "Papan ini tertutup bayangan. Minta Luma menyorot caping dulu."
			elif bamboo_step == 2:
				message = "Papan terlalu berat. Minta Banyu menahannya."
			else:
				message = "Di balik papan tadi tersimpan sebuah kendi tua."
		"jug":
			if bamboo_step < 3:
				message = "Kendinya masih di balik papan. Banyu perlu membantu."
			elif bamboo_step == 3:
				bamboo_step = 4
				message = "Penjelajah: Ada pesan di dalam kendi: 'Tiga bambu menunjuk batu yang menahan air.'"
				_save_state()
			else:
				message = "Tutup kendi cocok dengan lubang pada batu pintu air."
		"stone":
			if bamboo_step < 4:
				message = "Batu ini berlumpur. Cari petunjuk di kendi dulu."
			elif bamboo_step == 4:
				bamboo_step = 5
				message = "Luma: Ini lubang kuncinya! Dekatkan kendi, lalu ketuk batu sekali lagi."
				_save_state()
			elif bamboo_step == 5:
				opening = true
				opening_time = 0.0
				luma_target = 540.0
				message = "Penjelajah memutar tutup kendi. Luma mendorong batu, Banyu menahannya!"
			else:
				message = "Air sudah mengalir ke saluran cadangan. Sawah selamat!"
	_refresh_ui()

func _call_banyu() -> void:
	if area == "bambu" and bamboo_step == 2:
		banyu_target = 365.0
		message = "Banyu bergerak ke papan untuk menahannya."
		_refresh_ui()
	elif area == "pondok" and progress == 1:
		banyu_target = 430.0
		message = "Penjelajah: Banyu, bantu pegang papan lantai itu!"
		_refresh_ui()

func _call_luma() -> void:
	if area == "bambu" and bamboo_step == 1:
		luma_target = 240.0
		message = "Luma berjalan mencari sudut cahaya yang tepat."
		_refresh_ui()

func _show_hint() -> void:
	if area == "pematang":
		message = "Ketuk tiang bergaris merah, lalu panah di sisi kanan untuk masuk pondok."
	elif area == "bambu":
		var hints := ["Periksa caping yang bergoyang di kiri.", "Panggil Luma untuk menyorot bayangan.", "Periksa papan, lalu panggil Banyu.", "Ambil kendi di balik papan.", "Baca tanda pada batu pintu air.", "Ketuk batu lagi untuk membuka saluran.", "Bab selesai. Tiga ketukan dari lorong membuka petualangan berikutnya."]
		message = hints[bamboo_step]
	elif progress == 0:
		message = "Ketuk kentongan yang tergantung di sisi kanan pondok."
	elif progress == 1:
		message = "Panggil Banyu dengan tombol di bawah, lalu periksa papan lantai."
	elif progress == 2:
		message = "Banyu sudah siap. Ketuk papan kayu di bawah kentongan."
	elif progress == 3:
		message = "Ketuk area papan yang terbuka untuk melihat roda air."
	else:
		message = "Ketuk panah kanan untuk mengikuti tanda ke rumpun bambu."
	_refresh_ui()

func _restart() -> void:
	area = "pematang"
	saw_water_mark = false
	bamboo_step = 0
	progress = 0
	explorer_x = 285.0
	target_x = explorer_x
	banyu_x = 175.0
	banyu_target = banyu_x
	luma_x = 75.0
	luma_target = luma_x
	opening = false
	opening_time = 0.0
	pending_action = ""
	inspect_action = ""
	inspect_time = 0.0
	explorer_facing = 1.0
	luma_facing = 1.0
	banyu_facing = 1.0
	explorer_walk_distance = 0.0
	luma_walk_distance = 0.0
	banyu_walk_distance = 0.0
	message = "Air sawah naik. Periksa tanda pada tiang sebelum ke pondok."
	_save_state()
	_refresh_ui()

func _save_state() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("Simpanan prototipe tidak dapat ditulis")
		return
	file.store_string(JSON.stringify({"version": 3, "area": area, "saw_water_mark": saw_water_mark, "progress": progress, "bamboo_step": bamboo_step}))
	file.close()

func _load_state() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var value = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(value) != TYPE_DICTIONARY:
		return
	var save_version := int(value.get("version", 0))
	if save_version == 1:
		area = "pondok"
		saw_water_mark = true
	elif save_version == 2 or save_version == 3:
		area = value.get("area", "pematang")
		if area not in ["pematang", "pondok", "bambu"]:
			area = "pematang"
		saw_water_mark = bool(value.get("saw_water_mark", false))
		bamboo_step = clampi(int(value.get("bamboo_step", 0)), 0, 6)
	else:
		return
	progress = clampi(int(value.get("progress", 0)), 0, 4)
	if progress >= 2 and area == "pondok":
		banyu_x = 430.0
		banyu_target = 430.0
	if progress >= 3:
		message = "Papan terbuka. Ketuk roda air untuk menyelidikinya."
	if progress >= 4:
		message = "Roda air menarik tali kentongan. Jejak berikutnya ke rumpun bambu."
	if area == "pematang":
		message = "Air sawah naik. Periksa tanda pada tiang sebelum ke pondok."
	elif area == "bambu":
		luma_x = 665.0 if bamboo_step >= 6 else (240.0 if bamboo_step >= 2 else 75.0)
		luma_target = luma_x
		banyu_x = 365.0 if bamboo_step >= 3 else 180.0
		banyu_target = banyu_x
		message = "Pintu air terbuka. Sawah desa selamat!" if bamboo_step >= 6 else "Rumpun bambu menyimpan jalan ke pintu air. Periksa bayangannya."

func _enter_area(next_area: String) -> void:
	area = next_area
	pending_action = ""
	inspect_action = ""
	inspect_time = 0.0
	explorer_x = 285.0 if area == "pematang" else (200.0 if area == "pondok" else 300.0)
	target_x = explorer_x
	luma_x = 75.0 if area != "bambu" or bamboo_step < 2 else (665.0 if bamboo_step >= 6 else 240.0)
	luma_target = luma_x
	banyu_x = 175.0 if area == "pematang" else (365.0 if area == "bambu" and bamboo_step >= 3 else (180.0 if area == "bambu" else 305.0))
	if area == "pondok" and progress >= 2:
		banyu_x = 430.0
	banyu_target = banyu_x
	explorer_facing = -1.0 if area == "pematang" else 1.0
	luma_facing = 1.0
	banyu_facing = 1.0
	match area:
		"pondok": message = "Tiga ketukan dari pondok kosong... Coba sentuh kentongannya." if progress == 0 else "Tali kentongan menuju papan lantai."
		"bambu": message = "Ikuti tanda bambu. Periksa bayangan caping di kiri."
		_: message = "Air sawah naik. Jalan ke pondok ada di kanan."
	_save_state()
	_refresh_ui()

func _polygon(points: Array[Vector2], color: Color) -> void:
	draw_colored_polygon(PackedVector2Array(points), color)

func _draw() -> void:
	if area == "pematang":
		_draw_pematang()
	elif area == "bambu":
		_draw_bamboo()
	else:
		_draw_world()
		_draw_bell()
		_draw_board()
	_draw_luma(luma_x, FLOOR_Y)
	_draw_banyu(banyu_x, FLOOR_Y)
	_draw_explorer(explorer_x, FLOOR_Y)
	draw_rect(Rect2(20, 984, 680, 280), Color("193d3b", 0.93))

func _draw_pematang() -> void:
	draw_rect(Rect2(0, 0, 720, 1280), Color("6b9ba2"))
	draw_circle(Vector2(590, 315), 72, Color("f2d18b"))
	_polygon([Vector2(0, 680), Vector2(150, 520), Vector2(320, 700)], Color("5c846f"))
	_polygon([Vector2(220, 700), Vector2(475, 455), Vector2(720, 690)], Color("527b68"))
	draw_rect(Rect2(0, 670, 720, 370), Color("78946e"))
	for row in 3:
		var water_y := 715.0 + row * 72.0
		draw_rect(Rect2(0, water_y, 720, 36), Color("5b9995"))
		for col in 8:
			var grass_x := 30.0 + col * 95.0
			draw_line(Vector2(grass_x, water_y), Vector2(grass_x - 12, water_y - 29), Color("345f48"), 5)
			draw_line(Vector2(grass_x, water_y), Vector2(grass_x + 14, water_y - 24), Color("345f48"), 5)
	_polygon([Vector2(0, 985), Vector2(0, 900), Vector2(720, 860), Vector2(720, 985)], Color("b6a274"))
	draw_rect(Rect2(175, 600, 28, 275), Color("68533d"))
	draw_line(Vector2(171, 747), Vector2(208, 747), Color("c74739"), 11)
	draw_line(Vector2(171, 710), Vector2(208, 710), Color("e0c486"), 7)
	draw_line(Vector2(171, 670), Vector2(208, 670), Color("e0c486"), 7)
	draw_circle(Vector2(192, 748), 46, Color("f6d18b", 0.22))
	draw_rect(Rect2(590, 615, 85, 220), Color("bbaa7c"))
	_polygon([Vector2(568, 615), Vector2(631, 565), Vector2(695, 615)], Color("7b6248"))
	draw_rect(Rect2(621, 730, 30, 105), Color("34554e"))
	_polygon([Vector2(620, 885), Vector2(657, 885), Vector2(657, 863), Vector2(690, 899), Vector2(657, 935), Vector2(657, 913), Vector2(620, 913)], GOLD)
	if not saw_water_mark:
		draw_arc(Vector2(192, 747), 57, 0, TAU, 32, GOLD, 4)

func _draw_world() -> void:
	draw_rect(Rect2(0, 0, 720, 1280), SKY)
	draw_circle(Vector2(565, 275), 68, Color("d8d4ab", 0.65))
	_polygon([Vector2(0, 730), Vector2(145, 535), Vector2(315, 740)], Color("3d625b"))
	_polygon([Vector2(210, 730), Vector2(445, 450), Vector2(720, 735)], Color("42685c"))
	draw_rect(Rect2(0, 730, 720, 315), Color("60846a"))
	for x in [28, 95, 180, 650, 700]:
		draw_line(Vector2(x, 720), Vector2(x, 470), Color("315c49"), 14)
		draw_line(Vector2(x, 600), Vector2(x + 70, 540), Color("6f976c"), 17)
		draw_line(Vector2(x, 650), Vector2(x - 55, 590), Color("6f976c"), 15)
	_polygon([Vector2(330, 605), Vector2(510, 448), Vector2(690, 605)], Color("6e6248"))
	draw_rect(Rect2(357, 600, 309, 335), Color("b9a879"))
	draw_rect(Rect2(455, 676, 118, 259), Color("405c53"))
	draw_line(Vector2(357, 600), Vector2(666, 600), INK, 8)
	draw_rect(Rect2(0, 930, 720, 155), Color("aa9b76"))
	_polygon([Vector2(0, 996), Vector2(215, 955), Vector2(445, 965), Vector2(720, 1010), Vector2(720, 1085), Vector2(0, 1085)], Color("c0b083"))
	draw_rect(Rect2(0, 1070, 720, 210), WATER)
	draw_circle(Vector2(502, 780), 110, Color("f1d58e", 0.12))
	_polygon([Vector2(100, 840), Vector2(58, 840), Vector2(58, 818), Vector2(24, 855), Vector2(58, 892), Vector2(58, 870), Vector2(100, 870)], GOLD)
	_polygon([Vector2(615, 840), Vector2(657, 840), Vector2(657, 818), Vector2(691, 855), Vector2(657, 892), Vector2(657, 870), Vector2(615, 870)], GOLD)

func _draw_bamboo() -> void:
	draw_rect(Rect2(0, 0, 720, 1280), Color("294a4a"))
	draw_circle(Vector2(545, 317), 75, Color("c3d6bf", 0.35))
	_polygon([Vector2(0, 705), Vector2(150, 485), Vector2(315, 710)], Color("355b50"))
	_polygon([Vector2(250, 710), Vector2(455, 480), Vector2(720, 710)], Color("456b56"))
	for x in [35, 92, 245, 302, 450, 510]:
		draw_line(Vector2(x, 925), Vector2(x + 25, 375), Color("72996c"), 23)
		for y in [515, 650, 780]:
			draw_line(Vector2(x + 18, y), Vector2(x + 60, y - 58), Color("557e58"), 13)
	draw_rect(Rect2(0, 900, 720, 145), Color("9a906e"))
	_polygon([Vector2(100, 686), Vector2(167, 620), Vector2(238, 686)], Color("9b8254"))
	draw_line(Vector2(170, 685), Vector2(170, 790), GOLD, 5)
	if bamboo_step >= 2:
		_polygon([Vector2(luma_x + 35, 780), Vector2(270, 675), Vector2(360, 885)], Color("f4dc91", 0.25))
	draw_set_transform(Vector2(308, 850), -0.9 if bamboo_step >= 3 else 0.0, Vector2.ONE)
	draw_rect(Rect2(0, 0, 125, 30), Color("78593b"))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if bamboo_step >= 3:
		draw_rect(Rect2(390, 796, 57, 70), Color("a96d44"))
		draw_arc(Vector2(418, 806), 21, PI, TAU, 16, GOLD, 6)
		draw_circle(Vector2(418, 815), 6, GOLD)
	var gate_shift := _gate_shift()
	draw_rect(Rect2(575, 563, 145, 385), Color("6f6f5c"))
	draw_rect(Rect2(605 + gate_shift, 608, 105, 335), Color("9c9275"))
	draw_circle(Vector2(650 + gate_shift, 765), 20, INK)
	if bamboo_step >= 5:
		draw_circle(Vector2(650 + gate_shift, 765), 12, GOLD)
		var notch_angle := opening_time * TAU * 0.7 if opening else 0.0
		var notch_center := Vector2(650 + gate_shift, 765)
		draw_line(notch_center, notch_center + Vector2(cos(notch_angle), sin(notch_angle)) * 12.0, INK, 4)
	if bamboo_step >= 6:
		draw_rect(Rect2(610, 860, 110, 80), Color("67a8aa"))
		draw_line(Vector2(615, 900), Vector2(710, 900), CREAM, 5)
	_polygon([Vector2(100, 840), Vector2(58, 840), Vector2(58, 818), Vector2(24, 855), Vector2(58, 892), Vector2(58, 870), Vector2(100, 870)], GOLD)

func _gate_shift() -> float:
	if bamboo_step >= 6:
		return 125.0
	if opening and area == "bambu":
		return 125.0 * clampf((opening_time - 1.2) / 1.25, 0.0, 1.0)
	return 0.0

func _draw_bell() -> void:
	draw_line(Vector2(535, 600), Vector2(535, 650), GOLD, 7)
	_polygon([Vector2(495, 660), Vector2(575, 660), Vector2(585, 725), Vector2(487, 725)], Color("b79359"))
	draw_rect(Rect2(505, 668, 61, 44), Color("c6a66e"))
	draw_line(Vector2(537, 726), Vector2(553, 886), Color("e2c98c"), 5)
	if progress == 0:
		draw_circle(Vector2(600, 685), 8, GOLD)

func _draw_board() -> void:
	var amount := 1.0 if progress >= 3 else (minf(opening_time / 1.25, 1.0) if opening else 0.0)
	if amount > 0.25:
		draw_circle(Vector2(528, 892), 40, INK)
		draw_arc(Vector2(528, 892), 28, 0.0, TAU, 26, GOLD, 8)
		draw_line(Vector2(501, 892), Vector2(555, 892), GOLD, 5)
		draw_line(Vector2(528, 865), Vector2(528, 919), GOLD, 5)
	draw_set_transform(Vector2(452, 905), -amount * 0.76, Vector2.ONE)
	draw_rect(Rect2(0, -17, 145, 34), Color("866b48"))
	draw_line(Vector2(18, -8), Vector2(128, -8), Color("bda273"), 5)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if progress >= 3:
		draw_circle(Vector2(528, 892), 8, GOLD)

func _draw_leg_pair(hip_y: float, distance: float, moving: bool, half_stance: float, stride_size: float, leg_color: Color, boot_color: Color, thickness: float) -> void:
	var phase := distance / 26.0
	var swing := sin(phase) * stride_size if moving else 0.0
	var left_lift := maxf(0.0, cos(phase)) * 9.0 if moving else 0.0
	var right_lift := maxf(0.0, -cos(phase)) * 9.0 if moving else 0.0
	var left_foot := Vector2(-half_stance + swing, -left_lift)
	var right_foot := Vector2(half_stance - swing, -right_lift)
	var left_knee := Vector2(-half_stance + swing * 0.4, (hip_y + left_foot.y) * 0.5)
	var right_knee := Vector2(half_stance - swing * 0.4, (hip_y + right_foot.y) * 0.5)
	for limb in [[Vector2(-half_stance, hip_y), left_knee, left_foot], [Vector2(half_stance, hip_y), right_knee, right_foot]]:
		draw_line(limb[0], limb[1], leg_color, thickness)
		draw_line(limb[1], limb[2], leg_color, thickness)
		draw_line(limb[2] + Vector2(-8, 0), limb[2] + Vector2(15, 0), boot_color, thickness * 0.55)

func _draw_explorer(x: float, y: float) -> void:
	draw_set_transform(Vector2(x, y), 0.0, Vector2(explorer_facing, 1.0))
	_draw_leg_pair(-82.0, explorer_walk_distance, walking, 22.0, 10.0, INK, Color("83583e"), 19.0)
	draw_rect(Rect2(-51, -174, 37, 83), Color("df8237"))
	draw_rect(Rect2(-34, -180, 70, 105), Color("eee0b5"))
	draw_circle(Vector2(2, -218), 43, Color("e9a76b"))
	draw_circle(Vector2(20, -222), 10, CREAM)
	draw_circle(Vector2(24, -222), 5, INK)
	_polygon([Vector2(-40, -252), Vector2(-30, -279), Vector2(33, -279), Vector2(44, -252)], Color("7d8c55"))
	draw_line(Vector2(-54, -250), Vector2(55, -250), Color("a0a565"), 14)
	var hand := Vector2(65, -125)
	var grip_world := Vector2.ZERO
	if opening:
		grip_world = Vector2(610, 765) if area == "bambu" else Vector2(465, 887)
	elif inspect_action != "":
		match inspect_action:
			"water_mark": grip_world = Vector2(192, 747)
			"caping": grip_world = Vector2(170, 790)
			"bell": grip_world = Vector2(535, 690)
			"wheel": grip_world = Vector2(528, 892)
			"jug": grip_world = Vector2(420, 820)
			"stone": grip_world = Vector2(610, 765)
	if grip_world != Vector2.ZERO:
		hand = Vector2((grip_world.x - x) * explorer_facing, grip_world.y - y)
	draw_line(Vector2(26, -162), hand, Color("e9a76b"), 17)
	draw_circle(hand, 10, Color("e9a76b"))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_luma(x: float, y: float) -> void:
	draw_set_transform(Vector2(x, y), 0.0, Vector2(luma_facing, 1.0))
	_draw_leg_pair(-67.0, luma_walk_distance, luma_walking, 14.0, 7.0, INK, Color("273f3d"), 14.0)
	draw_rect(Rect2(-30, -166, 62, 105), Color("47aeb1"))
	draw_circle(Vector2(0, -198), 36, Color("e9a76b"))
	draw_line(Vector2(-28, -226), Vector2(30, -226), GOLD, 9)
	draw_circle(Vector2(18, -205), 7, CREAM)
	draw_circle(Vector2(20, -205), 3, INK)
	var hand := Vector2(40, -107)
	if area == "bambu" and (opening or bamboo_step >= 6) and x > 460:
		hand = Vector2((606.0 + _gate_shift() - x) * luma_facing, 760.0 - y)
	draw_line(Vector2(20, -152), hand, Color("e9a76b"), 14)
	draw_circle(hand, 7, Color("e9a76b"))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_banyu(x: float, y: float) -> void:
	draw_set_transform(Vector2(x, y), 0.0, Vector2(banyu_facing, 1.0))
	_draw_leg_pair(-45.0, banyu_walk_distance, banyu_walking, 12.0, 6.0, INK, Color("a77b4e"), 12.0)
	_polygon([Vector2(-24, -98), Vector2(22, -98), Vector2(30, -42), Vector2(-27, -42)], Color("ac7548"))
	draw_circle(Vector2(0, -119), 32, Color("ba8559"))
	draw_circle(Vector2(18, -118), 16, Color("f0d5a4"))
	draw_circle(Vector2(25, -122), 4, INK)
	draw_circle(Vector2(12, -130), 5, CREAM)
	draw_line(Vector2(-22, -92), Vector2(22, -89), Color("d97261"), 13)
	if (area == "pondok" and progress >= 2) or (area == "bambu" and bamboo_step >= 3):
		var grip_world := Vector2(465, 888)
		if area == "bambu":
			grip_world = Vector2(395, 815) if bamboo_step >= 5 else Vector2(325, 850)
		var grip := Vector2((grip_world.x - x) * banyu_facing, grip_world.y - y)
		draw_line(Vector2(20, -86), grip, Color("ba8559"), 13)
		draw_circle(grip, 7, Color("ba8559"))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
