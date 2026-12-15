extends Node

const SAVE_PATH := "user://savegame.json"


func save_game(data: Dictionary) -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)

	if file == null:
		push_error("Could not open save file for writing.")
		return

	file.store_string(JSON.stringify(data, "\t"))
	file.close()


func load_game() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}

	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_error("Could not open save file for reading.")
		return {}

	var content := file.get_as_text()
	file.close()

	var json := JSON.new()
	var error := json.parse(content)

	if error != OK:
		push_error("Save file is invalid JSON: " + json.get_error_message())
		return {}

	if json.data is Dictionary:
		return json.data

	push_error("Save file does not contain a Dictionary.")
	return {}
