extends SceneTree

func _initialize() -> void:
	call_deferred("run_test")

func run_test() -> void:
	var scene: Control = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene._restart()
	assert(scene.area == "pematang")
	var mark := InputEventScreenTouch.new()
	mark.pressed = true
	mark.position = Vector2(192, 747)
	scene._input(mark)
	for i in 20:
		scene._process(0.02)
	assert(scene.saw_water_mark, "Tanda air tidak tercatat")
	assert(scene.explorer_facing == -1.0, "Penjelajah tidak menghadap tanda air")
	var walking_distance: float = scene.explorer_walk_distance
	for i in 20:
		scene._process(0.02)
	assert(is_equal_approx(scene.explorer_walk_distance, walking_distance), "Siklus kaki bergerak saat karakter diam")
	var exit_tap := InputEventScreenTouch.new()
	exit_tap.pressed = true
	exit_tap.position = Vector2(650, 900)
	scene._input(exit_tap)
	assert(scene.area == "pondok", "Perpindahan ke pondok gagal")
	assert(scene.progress == 0)
	var tap := InputEventScreenTouch.new()
	tap.pressed = true
	tap.position = Vector2(535, 690)
	scene._input(tap)
	for i in 50:
		scene._process(0.02)
	assert(scene.progress == 1)
	scene._call_banyu()
	for i in 100:
		scene._process(0.02)
	assert(scene.progress == 2, "Banyu tidak tiba di papan")
	scene._go_to_action(scene.explorer_x, "plank")
	assert(scene.opening)
	for i in 70:
		scene._process(0.02)
	assert(scene.progress == 3, "Papan tidak terbuka")
	scene._go_to_action(scene.explorer_x, "wheel")
	assert(scene.progress == 4, "Roda tidak dapat diperiksa")
	var bamboo_tap := InputEventScreenTouch.new()
	bamboo_tap.pressed = true
	bamboo_tap.position = Vector2(675, 840)
	scene._input(bamboo_tap)
	assert(scene.area == "bambu", "Perpindahan ke rumpun bambu gagal")
	scene._go_to_action(scene.explorer_x, "caping")
	assert(scene.bamboo_step == 1)
	scene._call_luma()
	assert(scene.bamboo_step == 1, "Cahaya muncul sebelum Luma tiba")
	for i in 50:
		scene._process(0.02)
	assert(scene.bamboo_step == 2)
	assert(scene.luma_walk_distance > 0.0)
	scene._go_to_action(scene.explorer_x, "board_bamboo")
	assert(scene.bamboo_step == 2, "Papan terbuka tanpa Banyu")
	scene._call_banyu()
	assert(scene.bamboo_step == 2, "Papan terbuka sebelum Banyu tiba")
	for i in 50:
		scene._process(0.02)
	assert(scene.bamboo_step == 3)
	assert(scene.banyu_walk_distance > 0.0)
	scene._go_to_action(scene.explorer_x, "jug")
	assert(scene.bamboo_step == 4)
	assert(scene.explorer_facing == -1.0, "Penjelajah tidak menghadap kendi")
	scene._go_to_action(scene.explorer_x, "stone")
	assert(scene.bamboo_step == 5)
	scene._go_to_action(scene.explorer_x, "stone")
	for i in 90:
		scene._process(0.02)
	assert(scene._gate_shift() > 0.0 and scene._gate_shift() < 125.0)
	assert(scene.luma_x > 540.0 and scene.luma_facing == 1.0, "Luma tidak mengikuti gerbang")
	assert(is_equal_approx(scene.banyu_x, 365.0), "Banyu meninggalkan kendi")
	for i in 40:
		scene._process(0.02)
	assert(scene.bamboo_step == 6, "Pintu air tidak terbuka")
	assert(is_equal_approx(scene.luma_x, 665.0), "Luma tidak berhenti di posisi akhir")
	var resumed: Control = load("res://scenes/main.tscn").instantiate()
	root.add_child(resumed)
	await process_frame
	assert(resumed.area == "bambu" and resumed.bamboo_step == 6, "Simpanan bab tidak pulih")
	resumed.queue_free()
	scene._restart()
	assert(scene.bamboo_step == 0)
	print("SMOKE PASS: pematang > pondok > bambu > pintu air > reset")
	quit(0)
