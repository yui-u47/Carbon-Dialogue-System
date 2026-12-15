class_name Holder
extends Node2D

@onready var staticSprite: Sprite2D = $Sprite2D
@onready var animatedSprite: AnimatedSprite2D = $AnimatedSprite2D

func setup(id:String, resourceFile:String, animated:bool=false) -> Holder:
	if animated:
		staticSprite.visible = false
		animatedSprite.visible = true
		
		var SPRITE_LIST:Dictionary = _LoadJson(resourceFile)
		animatedSprite.sprite_frames = SPRITE_LIST[id]
		
	else:
		animatedSprite.visible = false
		staticSprite.visible = true
		
		var SPRITE_LIST:Dictionary = _LoadJson(resourceFile)
		staticSprite.texture = SPRITE_LIST[id]
		
	return self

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
