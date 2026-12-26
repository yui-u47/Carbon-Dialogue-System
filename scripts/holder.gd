class_name Holder
extends Node2D

var ID:int

func _init(resourceFile:String, id:="000") -> void:
	var SPRITE_LIST:Dictionary = _LoadJson(resourceFile)
	
	var newSprite := Sprite2D.new()
	if SPRITE_LIST[id].begins_with("res://"):
		newSprite.texture = load(SPRITE_LIST[id])
	else:
		newSprite.texture = _load_external_texture(SPRITE_LIST[id])
	self.add_child(newSprite)

func _load_external_texture(path: String) -> ImageTexture:
	if not FileAccess.file_exists(path):
		push_error("Image file does not exist: %s" % path)
		return null

	var image := Image.load_from_file(path)
	if image == null or image.is_empty():
		push_error("Failed to load image from: %s" % path)
		return null

	return ImageTexture.create_from_image(image)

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
