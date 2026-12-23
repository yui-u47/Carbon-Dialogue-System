class_name CDialogue

var CONTEXT:Dictionary

func _init(path:String="") -> void:
	if path == "":
		CONTEXT = _LoadJson("res://resources/templates/eventTemplate.json")
	elif FileAccess.file_exists(path):
		CONTEXT = _LoadJson(path)
	else:
		push_error("File does not exist or not found at: " + path)

func Play(fatherNode:Node) -> void:
	pass


func _LoadJson(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_error("JSON file does not exist: %s" % path)
		return {}
	
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Failed to open JSON file: %s (Error code: %d)" % [path, FileAccess.get_open_error()])
		return {}
	
	var json_text := file.get_as_text()
	file.close()
	
	var json := JSON.new()
	var parse_result := json.parse(json_text)
	if parse_result != OK:
		push_error("JSON parse error in %s at line %d: %s" % [path, json.get_error_line(), json.get_error_message()])
		return {}
	
	if json.data is Dictionary:
		return json.data
	else:
		push_error("JSON root in %s is not a Dictionary (got %s)." % [path, type_string(typeof(json.data))])
		return {}
