extends SceneTree

func _initialize() -> void:
	call_deferred("capture")

func capture() -> void:
	var scene: Control = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene._restart()
	for location in ["pematang", "pondok", "bambu"]:
		if location != "pematang":
			scene._enter_area(location)
		if location == "bambu":
			scene.bamboo_step = 5
			scene.explorer_x = 500.0
			scene.target_x = 500.0
			scene.luma_x = 240.0
			scene.luma_target = 240.0
			scene.banyu_x = 365.0
			scene.banyu_target = 365.0
			scene.message = "Luma: Lubang kunci ditemukan. Ketuk batu sekali lagi!"
		scene._refresh_ui()
		scene.queue_redraw()
		await _capture_image(location)
	scene._go_to_action(scene.explorer_x, "stone")
	for i in 90:
		scene._process(0.02)
	await _capture_image("gate-contact")
	scene._restart()
	scene.target_x = 400.0
	for i in 10:
		scene._process(0.02)
	await _capture_image("walk-early")
	for i in 10:
		scene._process(0.02)
	await _capture_image("walk-late")
	scene._restart()
	quit(0)

func _capture_image(label: String) -> void:
	await process_frame
	await process_frame
	var path := "res://../qa/screenshot-%s.png" % label
	var image: Image = root.get_texture().get_image()
	var err := image.save_png(path)
	assert(err == OK, "Gagal menyimpan %s" % path)
	print("CAPTURE ", ProjectSettings.globalize_path(path))
