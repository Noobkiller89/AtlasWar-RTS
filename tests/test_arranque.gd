extends "res://tests/test_case.gd"


func test_datos_json_se_cargan() -> void:
	for path in ["res://data/reglas/combate.json", "res://data/reglas/economia.json",
			"res://data/medieval/facciones.json", "res://data/medieval/unidades.json"]:
		var text := FileAccess.get_file_as_string(path)
		check(text != "", "no se pudo leer " + path)
		check(JSON.parse_string(text) != null, "JSON inválido: " + path)
