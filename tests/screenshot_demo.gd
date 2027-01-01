extends SceneTree
# Loads the demo scene, waits for it to settle, and saves a screenshot.
# Usage:
#   godot --path . -s res://tests/screenshot_demo.gd -- --shot=C:/tmp/demo.png

func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var path := "user://demo.png"
	var frames := 30
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shot="):
			path = arg.substr(7)
		elif arg.begins_with("--frames="):
			frames = int(arg.substr(9))
	var scene: PackedScene = load("res://demo/main.tscn")
	var inst := scene.instantiate()
	root.add_child(inst)
	for i in frames:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	if img == null:
		print("no viewport image")
		quit(1)
		return
	var err := img.save_png(path)
	print("saved %s (%dx%d, err=%d)" % [path, img.get_width(), img.get_height(), err])
	quit(0 if err == OK else 1)
