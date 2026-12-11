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
			scene.message = "Luma: Lubang kunci ditemukan. Ketuk batu sekali lagi!"
		scene._refresh_ui()
		scene.queue_redraw()
		await process_frame
		await process_frame
		var path := "res://../qa/screenshot-%s.png" % location
		var image: Image = root.get_texture().get_image()
		var err := image.save_png(path)
		assert(err == OK, "Gagal menyimpan %s" % path)
		print("CAPTURE ", ProjectSettings.globalize_path(path))
	quit(0)
