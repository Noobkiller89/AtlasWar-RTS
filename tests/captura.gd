extends SceneTree
## Captura de pantalla de una escena para revisar el aspecto visual sin móvil:
##   xvfb-run godot --path . --rendering-driver opengl3 -s tests/captura.gd -- <escena> <salida.png> [frames]

var _frames_left := 30
var _out := ""


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var scene_path := args[0] if args.size() > 0 else "res://game/main.tscn"
	_out = args[1] if args.size() > 1 else "captura.png"
	if args.size() > 2 and args[2].is_valid_int():
		_frames_left = int(args[2])
	root.add_child((load(scene_path) as PackedScene).instantiate())


func _process(_delta: float) -> bool:
	_frames_left -= 1
	if _frames_left == 0:
		root.get_viewport().get_texture().get_image().save_png(_out)
		print("captura guardada: ", _out)
		quit()
	return false
