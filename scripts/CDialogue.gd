class_name CDialogue

func _init(path:String) -> void:
	pass

func _LoadJson(path: String):
	if not FileAccess.file_exists(path):
		push_error("File does not exist: " + path)
		return null
	
	var file = FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Failed to open file: " + str(FileAccess.get_open_error()))
		return null
	
	var content = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var error = json.parse(content)
	
	if error == OK:
		return json.data
	else:
		push_error("JSON Parse Error: " + json.get_error_message() + " at line " + str(json.get_error_line()))
		return null
