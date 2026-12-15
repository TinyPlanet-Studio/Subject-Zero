extends Node

const SAVE_PATH := "user://savegame.json"
const BACKUP_PATH := "user://savegame.backup.json"


func save_game(data: Dictionary) -> void:
	# Keep the last known save as a recovery copy before replacing it.
	if FileAccess.file_exists(SAVE_PATH) and not _read_save_file(SAVE_PATH).is_empty():
		var source_path := ProjectSettings.globalize_path(SAVE_PATH)
		var backup_path := ProjectSettings.globalize_path(BACKUP_PATH)
		var backup_error := DirAccess.copy_absolute(source_path, backup_path)
		if backup_error != OK:
			push_warning("Could not refresh save backup: " + str(backup_error))

	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Could not open save file for writing.")
		return
	file.store_string(JSON.stringify(data, "\t"))
	file.close()


func load_game() -> Dictionary:
	var primary := _read_save_file(SAVE_PATH)
	if not primary.is_empty():
		return primary

	var backup := _read_save_file(BACKUP_PATH)
	if not backup.is_empty():
		push_warning("Main save was unavailable; loaded the backup save.")
		return backup
	return {}


func _read_save_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Could not open save file: " + path)
		return {}
	var content := file.get_as_text()
	file.close()
	var json := JSON.new()
	var error := json.parse(content)
	if error != OK:
		push_error("Invalid save JSON at %s: %s" % [path, json.get_error_message()])
		return {}
	if json.data is Dictionary:
		return json.data
	push_error("Save file does not contain a Dictionary: " + path)
	return {}
